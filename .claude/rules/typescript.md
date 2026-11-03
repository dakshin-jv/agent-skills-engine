---
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.mts"
  - "**/*.cts"
---

# TypeScript

This file extends `coding-guidelines.md` and overrides its §3 casing and §6 syntax and section names. It assumes `strict: true`. The project's `tsconfig`, ESLint, Prettier or Biome config wins.

## Naming

| Entity | Form | Example |
|---|---|---|
| Variable, function, method | `camelCase` | `orderLines`, `buildRefundEntry` |
| Type, interface, class, enum | `PascalCase` | `RefundService`, `PaymentGateway` |
| Module-level constant | `UPPER_SNAKE_CASE` | `MAX_RETRIES` |
| File | the project's convention, else `kebab-case` | `refund-service.ts` |

- No `I` prefix on interfaces, and no `T` prefix on types except single-letter generics.
- Booleans are assertions: `isClosed`, `hasHistory`, `canRefund`.

## Types

- No `any`. Use `unknown` and narrow it. No non-null `!` without a comment that says why the value can't be null.
- Use `type` for unions and data shapes, and `interface` for contracts that classes or adapters implement.
- Model states as discriminated unions, not boolean flags: `{ status: "settled"; settledAt: Date } | { status: "pending" }`.
- Value objects are `readonly` and do no I/O.
- Avoid `as` casts. An unavoidable one sits at a boundary, next to the check that justifies it.

## Boundaries

- Validate untrusted input where it enters: HTTP bodies, env vars, files, queue messages, LLM output. Use zod or the project's existing validator, and infer the type from the schema. Inside the boundary, trust the types.
- Only adapter modules import vendor SDKs. Everything else depends on the port interface.

## Modules

- Use ESM with named exports. Use a default export only when the framework requires one, as Next.js pages do.
- Use `const` by default and `let` only when you reassign. Never use `var`.
- No barrel files that re-export a whole folder, unless the project already uses them.

## Errors and async

- Throw `Error` subclasses that set `name`, never strings or plain objects. Translate at a boundary: ``throw new PaymentDeclinedError(`charge invoice ${id}`, { cause: err })``. `cause` needs the ES2022 lib or later.
- Write `catch (err: unknown)` and narrow with `instanceof` before you use it.
- If the project already returns results (`{ ok: false, error }`) instead of throwing, keep that pattern for expected failures.
- No floating promises. Every promise is awaited, returned, or handed to a handler that logs failures. Run independent awaits together with `Promise.all`.

## Doc comments

Use the §6 formula in TSDoc `/** */`. The file header comment's first line states the module's purpose and output. `@returns` replaces `Returns:`, and `@throws` replaces `Raises:`.

```ts
/**
 * Refund part or all of a settled order.
 *
 * Steps:
 * 1. Return null when the order is not settled yet.
 * 2. Reject amounts above the refundable balance.
 * 3. Post the refund through the gateway.
 *
 * @returns The gateway receipt, or null when the order is not settled.
 * @throws RefundLimitError when the amount exceeds the refundable balance.
 */
export async function issueRefund(orderId: string, amountCents: number): Promise<RefundReceipt | null> {
```

## Verify

Run `tsc --noEmit`, then the project's linter and test runner. Use the package manager the lockfile names (`pnpm`, `yarn`, `npm` or `bun`), and never mix them. Scope tests to the changed files first, then run the full suite once before you finish.
