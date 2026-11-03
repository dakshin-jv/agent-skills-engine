---
paths:
  - "**/*.rs"
---

# Rust

This file extends `coding-guidelines.md` and overrides its §3 casing, the §4 `get_` prefix for getters, and §6 syntax and section names. The project's `rustfmt.toml`, `clippy.toml` and lint attributes win.

## Naming

| Entity | Form | Example |
|---|---|---|
| Crate, module, function, variable | `snake_case` | `order_lines`, `build_refund_entry` |
| Type, trait, enum variant | `UpperCamelCase` | `RefundService`, `PaymentGateway` |
| Constant, static | `SCREAMING_SNAKE_CASE` | `MAX_RETRIES` |
| Error type | `UpperCamelCase`, with an `Error` suffix | `InvoiceValidationError` |

- Getters drop `get_` (`fn balance(&self)`), per the Rust API guidelines. Keep `fetch_`, `load_` and the other §4 prefixes.
- Conversions: `as_` is cheap and borrowed, `to_` is expensive or owned, and `into_` consumes `self`.

## Ownership

- Take `&str`, `&[T]` or `&T` as parameters and return owned values. Take ownership only to store or consume a value.
- Never `clone()` just to get past the borrow checker. Restructure the borrow first. An honest clone needs no comment. A clone that's a workaround needs a comment saying why.
- Prefer iterators over index loops. Collect only when the caller needs an owned collection.

## Errors

- Libraries expose typed error enums defined with `thiserror`. Use `#[from]` only for a 1:1 conversion that needs no context. Otherwise, use context fields and keep the original under `#[source]`.
- Binaries use `anyhow`, with `.with_context(|| format!("charge invoice {id}"))` at each layer boundary. It's lazy, so the success path doesn't pay for the formatting.
- Propagate with `?`, and never log an error you also return. No `unwrap()` or `expect()` outside tests and `main` setup. An `expect` message states the invariant: `expect("config validated at startup")`.
- `panic!` is for broken invariants only, never for input the caller can get wrong.

## Traits and generics

- Add traits only at real seams (the §5 gate). `PaymentGateway` wraps the vendor client, and pure logic stays a free function.
- Prefer generics (`impl Trait`, `<T: Trait>`) over `dyn Trait`. Use `dyn` only when you need dynamic dispatch, such as a mixed collection or a plugin registry.
- Value objects derive only what they honestly support (`Debug`, `Clone`, `PartialEq`, …), nothing speculative.

## Unsafe

Every `unsafe` block needs a `// SAFETY:` comment directly above it that states why the invariants hold. Keep the block as small as the operation and wrap it in a safe function.

## Doc comments

Use the §6 formula in `///`. The file header uses `//!`, and its first line states the module's purpose and output.

```rust
/// Refund part or all of a settled order.
///
/// Steps:
/// 1. Return `Ok(None)` when the order is not settled yet.
/// 2. Reject amounts above the refundable balance.
/// 3. Post the refund through the gateway.
///
/// # Errors
/// Returns `RefundError::LimitExceeded` when the amount exceeds the balance.
pub fn issue_refund(order_id: &str, amount_cents: u64) -> Result<Option<RefundReceipt>, RefundError> {
```

`# Errors` replaces `Raises:`. Every public function that returns `Result` needs it. Add `# Panics` to any function that can panic, and `# Safety` to every `unsafe fn`.

## Verify

Run `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings` and `cargo test`. In a workspace, scope to the changed crate first with `-p <crate>`, then run the whole workspace once before you finish.
