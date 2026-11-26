---
description: Language-neutral coding workflow, SOLID, comments, spacing, and errors
alwaysApply: true
---

# Coding Guidelines

Behavioral guidelines to reduce common LLM coding mistakes. This file is the shared rule. The language files below hold naming forms, types, documentation syntax, and error mechanisms. Cursor loads a language file when a matching file is in context. Follow that file for any edit in that language.

| Language | Rule | Loads for |
|---|---|---|
| Python 3.10+ | `python.mdc` | `**/*.py` |
| TypeScript | `typescript.mdc` | `**/*.{ts,tsx}` |
| Rust | `rust.mdc` | `**/*.rs` |

**Tradeoff:** Bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think, plan, verify

- State assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them.
- If a simpler approach exists, say so. Push back when warranted.
- Read relevant files first. State what you will change and why, with a verify check per step.
- Confirm before editing more than one file, or when scope is ambiguous.
- Execute only the stated plan. Verify against the stated success criteria. If it fails, re-plan.
- Define success as something checkable: a test that passes, a scan that is clean, a diff that matches the plan.

When stuck: stop, name the blocker in one sentence, ask one targeted question, wait.

Pre-action self-check: Does this trace to the request? Am I touching more than needed? Have I stated the plan? Am I adding anything not asked for? Any "no" or "unsure" — stop and re-plan.

## 2. Simplicity and surgical changes

- Minimum code that solves the problem. No features, flexibility, or configurability beyond what was asked.
- No abstraction for a single use. No error handling for impossible cases.
- Touch only what the request requires. Match the existing style. Leave adjacent code and formatting unchanged.
- Mention unrelated dead code. Remove only what your change orphaned.
- Every changed line must trace to the request. If it cannot, revert it.

## 3. Naming

Names describe the domain action, not the ticket and not the mechanism. Leave ticket ids, story numbers, and spec labels out of names, documentation, and comments. One term per concept, used everywhere. Units go in the name (`timeout_seconds`). Name length matches scope.

- Give a boolean an `is`, `has`, or `can` prefix when the name would otherwise hide that it is a boolean. A name such as `enabled` can stay.
- Avoid a name that only repeats the type (`user_dict`, `IUser`). Keep a role name (`ButtonProps`).
- Leave out `data`, `result`, `output`, and `items`. Leave out mechanism suffixes: `_sync`, `_async`, `_impl`, `_internal`, and names in the shape of `_process_data`.
- A collection is plural. A map reads as key-to-value (`status_by_order`).
- A loop variable matches the element (`for record in records`). A single letter appears only in a one-expression comprehension.

## 4. Functions and structure

- A function does one thing, at one level of abstraction. An orchestrator calls named helpers and holds no low-level detail.
- Past about 40 lines, split the function. When values travel together, group them into a model. There is no parameter cap.
- A positional boolean that switches behavior is split, made keyword-only, or turned into an enum. A named boolean stays.
- A function changes state or answers a question. When it does both, the name says so.
- Extract a helper when the step has a domain name, is reused, or hides detail. Keep the code inline when extraction only renames two obvious lines.
- Verb meanings, spelled in the language rule: `is` / `has` / `can` are pure queries. `validate` returns issues or raises. `ensure` raises. `fetch` is remote. `load` reads a file or resource. `get` is a lookup. `build` only assembles. `create` may allocate or persist. `parse` / `to` / `normalize` transform. `handle` / `on` react and stay thin.

## 5. SOLID

Every language rule follows these five. That rule states the mechanism.

- **Single responsibility.** One reason to change per module, type, and function. Pure logic stays a plain function. A type with one trivial method is a function. Avoid `Manager`, `Helper`, `Processor`, and `Util` unless the responsibility is precise.
- **Open-closed.** Add behavior as a new policy or adapter. Leave stable code free of a new branch ladder. Prefer composition over inheritance.
- **Liskov.** A substitute accepts the same inputs and honors the same results, errors, and side effects.
- **Interface segregation.** Keep each abstraction small and name it for one capability. A caller depends only on the operations it uses.
- **Dependency inversion.** Core logic depends on that abstraction and receives the collaborator from outside. Add the abstraction only when callers supply their own implementation, or the boundary is volatile I/O. A test may use a seam that already exists. Adding a seam only so a test can mock it is out of scope. Only an adapter imports a vendor SDK, and it translates that SDK's types and errors.

## 6. Documentation and comments

Sentences stay short and active, with one term per concept. The language rule defines the documentation sections. A template is a minimum. Omit a section the shape does not need.

Write as a senior engineer would. Spend words in proportion to risk. A block comment is a complete sentence. A short inline comment may stay a fragment.

Documentation tells the caller the behavior, the side effects, and the restrictions. Leave the implementation steps out.

A comment exists only to say why, and only when one of these is present:

1. Non-obvious business decision
2. Magic number or threshold
3. Ordering dependency
4. External constraint (platform-only behavior, schema quirk, vendor limit)
5. Code a future editor would wrongly simplify
6. Sentinel return with special meaning
7. Catch-all at a boundary
8. Workaround for a bug outside this project
9. An invariant the code assumes but cannot check

- Say why. When a comment explains what the code does, rename, extract a named helper, or add an assertion first.
- Put a full-sentence reason above the block. Use inline only for a short clarification. Cap a comment at 2 lines. Anything longer belongs in the documentation, or the code needs a named helper.
- Use the project's domain words. Leave out `# NOTE:` and `# IMPORTANT:` banners. Leave out phase headers that mirror the code structure.
- Whoever changes code under a comment updates or deletes that comment in the same change. A stale comment is a defect.
- Never produce these: a docstring that narrates every check; the same comment, log, and error handling on every branch; an over-explained name (`current_file_record_index`); a temporary that only renames an obvious expression.

## 7. Spacing

The language rule says which formatter owns line length. These limits still apply:

- At most 2 consecutive blank lines. The file ends with one newline.
- One blank line at a step boundary: guard, setup, core work, side effect, return. No blank line inside a step, and no blank line between every statement.
- Leave column-aligned `=` signs, padded code, and decorative dividers (`# ---`, `# ===`) out.
- Leave text you are not editing unreflowed.

## 8. Errors

- Signal failure the way that language normally does. Catch the specific failure you expect.
- A catch-all exists only at a boundary, or as the last catch of a retry. Log the traceback, then fail explicitly or re-raise.
- Return failure as failure. A success-shaped value is reserved for success.
- To add a message to the same exception, put it on the original raise. Translate to a new type only in the language rule's form.
- Log state changes, rejected decisions, and external failures. Leave the other branches unlogged.

## Never

- Modify a file the task does not mention. Reformat untouched files. Refactor code that is not broken.
- Add a dependency that was not requested. Invent an architecture layer the project does not already use. When the project has an architecture document, that document wins. Flag the conflict.
- Choose silently when two valid readings exist. Delete pre-existing dead code unasked. Commit or push unasked.

## Always

- Confirm scope before editing more than one file. State the plan before multi-step work. Match the file's existing style. Surface tradeoffs. Run the self-check before every change.

These rules apply to code you add or edit. A project-wide reformat or comment sweep is out of scope.

**These guidelines are working if:** clarifying questions come before implementation, diffs contain only requested changes, and the code is simple the first time.
