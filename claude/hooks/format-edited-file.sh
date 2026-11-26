#!/usr/bin/env bash
# PostToolUse hook: formats the file Claude just wrote or edited, then reports
# lint findings back to Claude as context. Never blocks the edit.
#
# A formatter runs only when the project declares it (config file or the
# language's standard toolchain), so legacy code without a formatter is never
# reformatted wholesale. Tools resolve from the project first, then PATH; a
# missing tool is skipped, never downloaded.

set -u

project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
payload="$(cat)"

parse_file_path() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$payload" | jq -r '.tool_input.file_path // empty'
    return
  fi

  # No jq on stock Windows/Git Bash: pull the JSON string, then undo \\ and \" escapes.
  printf '%s' "$payload" \
    | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\(\([^"\\]\|\\.\)*\)".*/\1/p' \
    | sed -e 's/\\\\/\\/g' -e 's/\\"/"/g'
}

# Walks up from the edited file to the project root, so monorepo packages use their own config.
find_up() {
  local dir
  dir="$(dirname "$file_path")"

  while :; do
    for name in "$@"; do
      if [ -e "$dir/$name" ]; then
        printf '%s' "$dir"
        return 0
      fi
    done

    if [ "$dir" = "$project_dir" ] || [ "$dir" = "$(dirname "$dir")" ]; then
      return 1
    fi

    dir="$(dirname "$dir")"
  done
}

resolve_python_tool() {
  local root="$1" tool="$2"

  for candidate in "$root/.venv/bin/$tool" "$root/.venv/Scripts/$tool.exe"; do
    if [ -x "$candidate" ]; then
      printf '%s' "$candidate"
      return 0
    fi
  done

  command -v "$tool" 2>/dev/null
}

resolve_node_tool() {
  local root="$1" tool="$2"

  for candidate in "$root/node_modules/.bin/$tool" "$root/node_modules/.bin/$tool.cmd"; do
    if [ -x "$candidate" ]; then
      printf '%s' "$candidate"
      return 0
    fi
  done

  return 1
}

has_ruff_config() {
  local root="$1"
  [ -e "$root/ruff.toml" ] || [ -e "$root/.ruff.toml" ] \
    || { [ -e "$root/pyproject.toml" ] && grep -q '^\[tool\.ruff' "$root/pyproject.toml"; }
}

format_python() {
  local root ruff
  root="$(find_up ruff.toml .ruff.toml pyproject.toml)" || return 0
  has_ruff_config "$root" || return 0
  ruff="$(resolve_python_tool "$root" ruff)" || return 0

  "$ruff" format --quiet "$file_path" >/dev/null 2>&1
  lint_output="$("$ruff" check --quiet --output-format concise "$file_path" 2>&1)"
}

format_rust() {
  local root edition
  # rustfmt is the Rust toolchain's standard, so a Cargo.toml is enough to opt in.
  root="$(find_up Cargo.toml)" || return 0
  command -v rustfmt >/dev/null 2>&1 || return 0

  # Bare rustfmt defaults to edition 2015 and misparses async/await, so pass the crate's edition.
  edition="$(sed -n 's/^edition[[:space:]]*=[[:space:]]*"\([0-9]*\)".*/\1/p' "$root/Cargo.toml" | head -n 1)"
  (cd "$root" && rustfmt --edition "${edition:-2021}" "$file_path" >/dev/null 2>&1)
}

format_typescript() {
  local root tool
  root="$(find_up package.json)" || return 0

  if [ -e "$root/biome.json" ] || [ -e "$root/biome.jsonc" ]; then
    tool="$(resolve_node_tool "$root" biome)" || return 0
    lint_output="$(cd "$root" && "$tool" check --write "$file_path" 2>&1)" || true
    return 0
  fi

  if tool="$(resolve_node_tool "$root" prettier)"; then
    (cd "$root" && "$tool" --write --log-level warn "$file_path" >/dev/null 2>&1)
  fi

  if tool="$(resolve_node_tool "$root" eslint)"; then
    lint_output="$(cd "$root" && "$tool" --format unix "$file_path" 2>&1)" || true
  fi
}

emit_lint_context() {
  [ -n "$lint_output" ] || return 0

  local escaped
  escaped="$(printf '%s' "$lint_output" | head -c 4000 \
    | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\t/\\t/g' | awk '{printf "%s\\n", $0}')"

  # Lint runs on the whole file, so pre-existing findings show up too; the note keeps fixes surgical.
  printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"Lint findings for %s. Fix only those on lines you changed; mention the rest.\\n%s"}}\n' \
    "$(basename "$file_path")" "$escaped"
}

file_path="$(parse_file_path)"
lint_output=""

[ -n "$file_path" ] && [ -f "$file_path" ] || exit 0

case "$file_path" in
  *.py|*.pyi) format_python ;;
  *.rs) format_rust ;;
  *.ts|*.tsx|*.mts|*.cts) format_typescript ;;
  *) exit 0 ;;
esac

emit_lint_context
exit 0
