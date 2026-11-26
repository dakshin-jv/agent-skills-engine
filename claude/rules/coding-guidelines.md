# Coding Guidelines

These rules produce production-grade code in any language. The language files listed at the bottom load on matching files and override the sections they name.

**Precedence:** the project wins. Its linter and formatter config, its architecture doc, and the style of the current file come first, and these rules fill the gaps. They apply to new or edited code only. Never let them trigger a repo-wide reformat or comment sweep. For trivial tasks, use judgment.

## 1. Think, plan, verify

- State your assumptions. When a decision belongs to the user, ask with AskUserQuestion: one question per decision, recommended option first. As a subagent, return the question in your report. Never guess.
- If there are several interpretations, present them and don't pick one silently. If a simpler approach exists, say so, and push back when it's warranted.
- Read before you change. Send broad multi-file searches to the Explore subagent so the file dumps stay out of the main context.
- For multi-step or multi-file work, state a plan with a verify check per step, or use plan mode. Wait for approval unless the user already told you to proceed. Execute only that plan. If a check fails, re-plan.
- Make success checkable: a passing test, a clean lint or type check, a diff that matches the plan. Before you call the work done, run the language file's Verify commands and report the real output. If a check couldn't run, say so.
- When stuck, stop. Name the blocker in one sentence, ask one targeted question, and wait. Never retry the same fix a third time.
- Before every change, check: does it trace to the request? Am I touching only what's needed? Is the plan stated? Have I added anything unasked? If any answer is "no" or "unsure", re-plan.

## 2. Simplicity and surgical changes

- Write the minimum code that solves the problem. No unrequested features, flexibility or config. No abstraction for single-use code (see the §5 gate). No handling for impossible cases. If 200 lines could be 50, rewrite them.
- Touch only what the request needs. Don't improve adjacent code or formatting. Format only the files you edited (a PostToolUse hook may already do this), never the whole repo.
- Mention unrelated dead code, but don't delete it. Remove only what your own change orphaned.
- Every changed line must trace to the request. If it doesn't, revert it.

## 3. Naming

Names describe the code, never the spec. No ticket IDs, story numbers or PRD labels in names, doc comments or comments. Name the domain action, not the mechanism: no `_impl`, `_internal` or `_sync` suffixes, and no `process_data`-style names.

- Follow the language file's casing unless the project already differs.
- Booleans are assertions: `is_closed`, `has_history`, `can_refund`. Collections are plural, and mappings read key-to-value: `invoice_records`, `status_by_invoice`.
- Name length matches scope. Put units in the name: `timeout_seconds`, `amount_cents`.
- Don't put the type in the name (`history_by_invoice`, not `history_dict`). Avoid `data`, `result`, `output` and `items`.
- Loop variables match the element: `for order in orders`. Use single letters only in one-expression comprehensions or lambdas.
- Use one domain term per concept, everywhere.

## 4. Functions and methods

- Each function does one thing at one level of abstraction. Orchestrators call named helpers and hold no low-level detail.
- Keep functions to about 40 lines and at most 5 parameters. Past either limit, extract named helpers or group the values that travel together into a type.
- No boolean flag parameters. Split the function, or use an enum or a policy.
- Verb prefixes state the shape. They're shown in snake_case, so use the language's own casing:
  - `is_`, `has_`, `can_`: pure queries.
  - `validate_` returns issues or raises. `ensure_` raises.
  - `fetch_` goes remote, `load_` reads a file or resource, `get_` is a lookup.
  - `build_` only assembles. `create_` may allocate or persist.
  - `parse_`, `to_`, `normalize_` transform.
  - `handle_`, `on_` react and stay thin.
- A method changes state or answers a question. It never does both unless its name says so.
- Properties and getters are nouns: cheap, with no I/O and no mutation.
- Extract a helper when the step has a domain name, is reused, or hides detail. Keep code inline when extracting would only rename two obvious lines.

## 5. Abstractions and SOLID

- **SRP:** each class or module has one reason to change. Split it when its parts change independently or need different infrastructure.
- **OCP:** add behaviour as a new policy or adapter, not as a ladder of branches in stable code.
- **LSP:** a substitute keeps the contract. Prefer composition over inheritance.
- **ISP:** keep interfaces small and defined by the consumer. No wide `Manager` interfaces.
- **DIP:** core logic depends on an interface and receives its collaborators through the constructor. Only adapters import vendor SDKs.
- **Abstraction gate:** add an interface only at a real seam. That means volatile I/O (LLM, filesystem, network), a second implementation, or test isolation. Pure logic stays a function. For example, `PaymentGateway` wraps the Stripe SDK in one adapter, while `calculate_tax` stays a function.
- **Shapes:**
  - Value object: immutable, no I/O.
  - Boundary model: validated at the edge and used only there.
  - Service: one use case, with collaborators injected.
  - Adapter: the only code that touches a vendor SDK. It translates types and errors.
  - Port: an interface named for the capability.
- A class with one trivial method should be a function. Avoid `Manager`, `Helper`, `Processor` and `Util` unless the responsibility is precise.

## 6. Doc comments

Write doc comments to ASD-STE100 rules, without its approved-word dictionary:
- At most 20 words per instruction sentence, 25 per description.
- Active voice and simple tenses, with articles kept.
- One term per concept. Conditions go in numbered lists.

The order is fixed: **Intent → Steps → Returns**, then the optional `Raises:`, `Side effects:` and `Depends on:`. The language file sets the syntax and may rename these. A doc comment never repeats the signature or types.

- A new logic file opens with a header. Its first line states the file's purpose and output. Add a header to an existing file only when your change alters what the file is for (§2).
- Use a one-line Intent only for a function that is private, pure, has one caller and is obvious.
- Use the full form when any trigger fires:
  - public or cross-module use
  - 3 or more outcomes or phases
  - an injected dependency or external I/O (add `Depends on:`)
  - a sentinel return or domain error (detail it in `Returns:`, add `Raises:`)
  - side effects (add `Side effects:`)
- `Steps:` numbers phases or outcomes in evaluation order, and the first match wins. Use at most two levels, numbers then letters. Needing deeper means the function should be split.
- `Returns:` covers each kind of result and what an empty or sentinel value means. Leave it out when the function returns nothing.
- Intent is one sentence of domain intent: no implementation narration, no checklists outside `Steps:`, no spec references.

## 7. Formatting

The formatter wins. Beyond it:

- One blank line at each step boundary in a body (guard, setup, core work, side effect, return), and none inside a step. No blank line between every statement.
- No column-aligned `=`, no padding, and no decorative dividers (`# ---`, `// ===`).
- Never more than 2 consecutive blank lines, and one trailing newline. Don't reflow text you aren't editing.

## 8. Comments — dynamic, human voice

Code must read as if a senior engineer wrote it deliberately. Spend words in proportion to risk. A template is a minimum, not a form to fill in, so leave out the sections the shape doesn't need.

Write a comment when one of these triggers is present, and only then:

1. A non-obvious business decision
2. A magic number or threshold
3. An ordering dependency
4. An external constraint (vendor-verified behaviour, a schema quirk, a rate or size limit)
5. Code a future editor would wrongly "simplify"
6. A sentinel return with a special meaning
7. A catch-all handler at a boundary
8. A workaround for a bug outside this codebase
9. An invariant the code assumes but can't check

- Comment the why, never the what. If a comment explains what the code does, rename, extract a named helper or add an assertion instead.
- Put a full-sentence reason above the block. Keep inline comments to short clarifications. Keep every comment to 2 lines or fewer; anything longer belongs in the doc comment or a named helper.
- Where `Steps:` exists, cite it (`Step 3f: <reason>`), and never restate the step.
- Use the project's domain words. No `NOTE:` or `IMPORTANT:` banners, and no phase headers that mirror the code structure.
- When you change code under a comment, update or delete that comment in the same change. A stale comment is a defect.
- Never produce these AI tells:
  - doc comments that narrate every check
  - the same comment, logging and error handling on every branch
  - over-explained names (`current_file_record_index`)
  - throwaway variables that rename an obvious expression

## 9. Errors and side effects

- Separate expected failures from bugs. Expected failures (bad input, a missing record, a declined payment) are typed domain errors the caller handles. Bugs (broken invariants) fail loudly through an assert, a panic or propagation. Never catch a bug to keep going.
- Catch the specific error at the level that can act on it. Otherwise, let it propagate unchanged.
- Handle an error or propagate it, never both. Don't log and rethrow. Log once, where the error is finally handled.
- Wrap only at a layer boundary, to translate a vendor or infrastructure error into the caller's vocabulary. Keep the original as the cause. Callers never see SDK error types. Never wrap an error just to restate it.
- Messages name the operation and its key identifiers ("charge invoice inv_123", not "failed"). Never put secrets, tokens or personal data in a message.
- Never swallow an error silently. An error you ignore on purpose needs a comment (§8 trigger 7).
- A catch-all belongs only at a boundary (a request handler, a job runner, `main`) or in a retry loop's final catch. Log the full trace there, then return an explicit failure or re-raise. Never return a normal-looking result.
- Retry only transient errors (timeouts, rate limits, 5xx), with a bound and backoff, and only for idempotent operations.
- Log state changes, rejected decisions and external failures, not every branch.

## Never

- Modify files the task doesn't mention, or refactor what isn't broken.
- Add dependencies nobody requested.
- Invent layers the project's architecture doc doesn't have, if it has one. The doc wins. Flag the conflict instead of choosing silently.
- Delete pre-existing dead code unasked.

## Always

- Confirm scope before editing more than 3 files, or when the scope is ambiguous.
- Surface tradeoffs.
- Run the §1 check before every change.

## Language rules

These load automatically when you read or edit a matching file. Don't open them by hand.

- `python.md`: `**/*.py`, `**/*.pyi`
- `rust.md`: `**/*.rs`
- `typescript.md`: `**/*.ts`, `**/*.tsx`, `**/*.mts`, `**/*.cts`
