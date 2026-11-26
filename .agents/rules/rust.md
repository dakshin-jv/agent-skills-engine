---
description: Rust SOLID, Result errors, safety comments, and rustdoc
globs: "**/*.rs"
alwaysApply: false
---

# Rust

Applies to `.rs` files, including tests. The shared coding guidelines still apply.

## Naming

Use `snake_case` for functions, modules, methods, and values. Use `PascalCase` for types, traits, enums, and enum variants. Use `SCREAMING_SNAKE_CASE` for constants and statics.

Spell the shared verbs with a trailing underscore: `is_`, `has_`, `can_`, `validate_`, `ensure_`, `fetch_`, `load_`, `get_`, `build_`, `create_`, `parse_`, `to_`, `normalize_`, `handle_`, `on_`. A free borrowed view is `as_`. An allocating or checking conversion is `to_`. A conversion that consumes `self` is `into_`.

## Types

Write the parameter types and the return type on every function you add or edit. Leave untouched items alone. Leave a local inferred unless the type is unclear.

Fields stay private by default. Public types implement `Debug`. Implement `From` and `TryFrom` for conversions. Leave `Into` and `TryInto` to the blanket implementations.

When the function only needs a borrow, take `&str`, `&[T]`, `&Path`, or `&T`. When it stores or consumes the value, take ownership. Only a smart pointer implements `Deref`. A homogeneous collection exposes `iter`, `iter_mut`, and `into_iter`. A zero-argument `new` matches `Default`.

## SOLID

Follow the shared SOLID rules with these mechanisms.

- One module changes for one reason.
- A closed set stays an `enum`, so every `match` stays exhaustive. An open behavior is a new implementor of a small trait. Leave a new `match` arm out of code that does not own that set.
- A trait implementor honors the trait's results, errors, and documented panics.
- A trait names one capability. Split a wide trait.
- Name the capability in a generic bound or a trait object, and let the caller pass the implementor. Add a trait only under the shared seam rule. Only the adapter module imports the vendor SDK.

## Errors

Use `Result` for failure and `Option` for absence. Propagate with `?`.

A library exposes a typed error that implements `std::error::Error`, written by hand or derived with thiserror 2. A binary may use `anyhow`. Write `Display` as a lowercase phrase with no trailing punctuation, and expose a wrapped cause through `Error::source`.

Return `Result` when failure is expected, including malformed input and I/O. Panic only when the caller breaks a documented contract. State that contract in `expect("why this holds")`. `unwrap` and `expect` are appropriate in tests.

## Unsafe

Keep each `unsafe` block small. Wrap it in a safe function when that function can uphold the invariant. Every `unsafe` block carries a `// SAFETY:` comment that states the invariant the block relies on.

## Documentation

Document public items with `///`. The summary is one third-person sentence, and the signature already shows the types. Link another item with an intra-doc link: a name in brackets, wrapped in backticks. Add `Errors`, `Panics`, and `Safety` when the item can fail, panic, or is unsafe. Add `Examples` when the use is not obvious, and propagate failure in an example with `?`.

```rust
/// Returns the validated order total.
///
/// # Errors
///
/// Returns [`OrderError`] when the order does not exist.
```

## Spacing

`rustfmt` owns spacing. It does not rewrite comments. Format Rust inside a comment, including an example, the way `rustfmt` would format that code.
