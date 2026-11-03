# agent-skills-engine

These are my notes, rules and skills for getting real work out of coding agents (Claude Code, Codex, Cursor and the rest) without burning tokens on rework.

None of it is a framework. It's what I keep around because it keeps working: one reference doc I go back to, a rule file I drop into projects, and the skills I've installed and actually use.

## Why this exists

Agents are fast and they're cheap per call. A session gets expensive when the agent guesses: it reads the whole repo to find one function, rewrites code nobody asked it to touch, or ships a fix that gets reverted an hour later. Nearly all the waste I've seen has come from three causes:

1. **Too much context up front.** A giant system prompt or a 2,000-line CLAUDE.md is paid for on every turn.
2. **No definition of done.** If the agent can't check its own work, you end up checking it, and you pay for the second pass too.
3. **Scope creep.** "While I was in there I also refactored..." makes the diff bigger, the review longer and the bugs harder to find.

What's in this repo pushes back on each of those.

## What's in here

| Path | What it is |
|---|---|
| `claude-skills-developer-reference.md` | Long-form reference on Agent Skills. It covers how they load, how to write a SKILL.md that triggers reliably, scripts vs. tools vs. MCP, orchestration patterns, and when a skill isn't worth building. |
| `rules/coding-guidelines.mdc` | The coding standard I hand to agents. It's written as a Cursor rule (`alwaysApply: true`), but the content works pasted into a CLAUDE.md or AGENTS.md too. |
| `.agents/skills/` | Installed skills, some mine and some pulled from upstream (Anthropic, Microsoft, Vercel). `.skill-lock.json` records where each one came from. |
| `CLAUDE.md` | Repo-level instructions for Claude Code. |

## The practices, short version

### Keep always-on context small

Anything in CLAUDE.md, AGENTS.md or an always-apply rule costs tokens on every request. So keep that layer for things the agent can't work out by itself: build commands, odd conventions, landmines. Skip the directory tree, which it can `ls`. Skip "write clean code", which it already tries to do.

Everything else should load on demand. That's what skills are for: only the name and the one-line description sit in context until the task needs the body. Reference files and scripts inside the skill load only when the body points at them. The three-level loading model is covered in §3 of the reference doc.

### Make success checkable

Before the agent writes code, agree on how you'll know it worked: a test passes, a validator returns clean, the diff touches these files and nothing else. An agent with a check loops until the check passes. Without one, it stops when the output *looks* right.

### Plan, then execute only the plan

On anything with more than a couple of steps, have the agent state the plan first. Reading a plan is much cheaper than reverting a diff. The rule file makes this explicit: confirm before editing more than 3 files, and every changed line has to trace back to the request.

### Surgical diffs

Touch only what the task needs. Match the style of the file you're in. Don't reformat neighbouring code. If you spot dead code, mention it and leave it. Small diffs are cheaper to generate and review, and much easier to revert.

### Write code that reads like a person wrote it

Agent-written code gives itself away: every branch has the same comment, docstrings narrate each `if`, there's a `# NOTE:` banner, and intermediate variables just rename the line above them. The guidelines in `rules/coding-guidelines.mdc` (§9 especially) spell out when a comment is earned: a magic number, an ordering dependency, a vendor quirk, a workaround. Without one of those, the name of the thing should do the explaining.

### Pick the right layer for the job

Use a **tool** or **MCP server** when the agent needs a new capability, like hitting an API or querying a DB. Use a **skill** when it needs to behave differently, like following your PR process or your eval workflow. Use a **script** inside a skill when the work is deterministic and you'd rather run code than have the model regenerate it every time, which also costs nothing in context. The decision flowchart is in §26.3 of the reference doc.

### Spend model tiers on purpose

Not every step needs the biggest model. Use a smaller, faster model for search, file sweeps and mechanical edits. Save the expensive one for design calls and debugging something subtle. Subagents help here too, because a search agent returns its conclusion rather than a dozen file dumps, and your main context stays lean.

### Stop when stuck

If the agent has tried the same fix twice, it isn't going to land it the third time. Make it stop, name the blocker in one sentence, and ask one question. Burning another 50k tokens hoping it gets lucky is the worst way to spend them.

## Using the skills

Skills are installed with the [`skills`](https://github.com/vercel-labs/skills) CLI, which writes to `.agents/skills/` and keeps the lockfile updated. Agents that read that folder (Claude Code, Codex, Cursor, Gemini CLI and others) pick them up automatically.

To check a skill after editing it:

```bash
uv run --with pyyaml python .agents/skills/skill-creator/scripts/quick_validate.py .agents/skills/<skill-name>
```

To check a Claude Code subagent definition:

```bash
bash .agents/skills/agent-development/scripts/validate-agent.sh path/to/agent.md
```

## Python bits

There's a small `uv` project (Python 3.13) for experiments with `deepagents` and Bedrock via `langchain_aws`. Right now it's just a stub.

```bash
uv sync
uv run main.py
```

Credentials go in `.env`, which is gitignored.

## Borrowing from this

Take whatever's useful. The rule file is the easiest place to start: drop it into `.cursor/rules/`, or paste the parts you agree with into your CLAUDE.md or AGENTS.md. Then cut anything that doesn't fit your codebase. A rule your agent ignores still costs you tokens on every turn.
