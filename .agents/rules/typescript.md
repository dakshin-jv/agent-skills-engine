---
description: TypeScript and TSX SOLID, strict types, errors, and JSDoc
globs: "**/*.{ts,tsx}"
alwaysApply: false
---

# TypeScript

Applies to `.ts` and `.tsx`, including tests. The shared coding guidelines still apply. Code typechecks with `"strict": true`.

## Naming

Use `camelCase` for values, functions, and methods. Use `PascalCase` for types, classes, and components. Use `UPPER_SNAKE` for module-level constants. Leave the `I` prefix off interfaces.

Spell the shared verbs in `camelCase`: `isClosed`, `hasHistory`, `canRetry`, `validateOrder`, `ensureOpen`, `fetchOrder`, `loadConfig`, `getOrder`, `buildHistoryEntry`, `createOrder`, `parseOrder`, `toCents`, `normalizeName`, `handleEvent`, `onClose`.

## Types

Leave `any` out. A boundary accepts `unknown` and narrows it before use. Add types on code you add or edit. Leave untouched signatures alone.

Use `interface` for an object shape. Use `type` for a union or an intersection. Prefer a string-literal union. A plain `enum` is allowed when the value must exist at runtime. Leave `const enum` out.

Use `string`, `number`, and `boolean`. Type an unknown value as `unknown`, `object`, or `Record<string, T>`. Leave out `{}`, `Object`, and `Function`. Write an assertion with `as`, and narrow with a check unless the reason is already obvious. Use `?.` and `??` so `0` and `""` stay present.

When overloads would return the same type, use one signature with a union or optional parameters. Put a more specific overload before a more general one.

Mark a field that is never reassigned as `readonly`. Use `as const` to keep a literal type. Use `satisfies` to check a value against a type. Use `import type` and `export type` for type-only imports.

An exported function declares its return type. A React component may omit it.

## SOLID

Follow the shared SOLID rules with these mechanisms.

- One module changes for one reason. A component does one job.
- Add a behavior as a new function or class. Leave a new `switch` out of code that is already stable.
- A subtype stays assignable to its base and keeps that contract, including which errors it throws.
- Split a wide `interface` by caller. A caller depends only on the operations it uses.
- Pass the implementation in. Depend on the `interface`, not on the concrete class. Only the adapter module imports the vendor SDK.

## Components

A component is a plain function. Type the props on the parameter. Type `children` as `React.ReactNode`. Default exports are allowed.

## Errors

Throw a subclass of `Error`. An empty `catch` includes a comment that says why execution continues. Handle every promise with `await`, `return`, or `.catch`. Await a promise before using it as a condition. Keep an async function out of a void callback, including a JSX event handler.

Pass an `Error` subclass to `Promise.reject` and to `AbortSignal.abort`. Attach a wrapped failure as `{ cause }`, and that cause is an `Error`.

## Documentation

JSDoc on an exported item starts with a short summary, then `@param` and `@returns` when those add information the signature does not show. Mark a deliberate type error with `// @ts-expect-error` and a same-line reason. Leave `@ts-ignore` out.

```ts
/**
 * Return the validated order total.
 * @param orderId - Identifier of the order to total.
 * @returns Total in cents.
 */
```

## Spacing

The formatter the project already runs owns spacing. Adding a formatter is out of scope unless the task asks for it.
