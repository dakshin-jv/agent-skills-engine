---
description: Python 3.10+ SOLID, naming, types, errors, and PEP 257 docstrings
globs: "**/*.py"
alwaysApply: false
---

# Python

Applies to Python 3.10 and newer, including tests. The shared coding guidelines still apply.

## Naming

Follow PEP 8. Modules, functions, methods, and variables use `snake_case`. Classes use `CapWords`. Constants use `UPPER_CASE`. Non-public names use a leading underscore. Exceptions subclass `Exception`. An exception that signals an error uses an `Error` suffix.

Spell the shared verbs with a trailing underscore: `is_`, `has_`, `can_`, `validate_`, `ensure_`, `fetch_`, `load_`, `get_`, `build_`, `create_`, `parse_`, `to_`, `normalize_`, `handle_`, `on_`.

Never use `l`, `O`, or `I` as a name. Never invent a `__dunder__` name.

## Types

Annotate every public parameter and the return on code you add or edit. Leave untouched signatures alone. Annotate `__init__` as `-> None`. Use built-in generics (`list[str]`, `str | None`). Import from `typing` only when no built-in exists. Annotate a parameter with the `collections.abc` type the function needs, such as `Sequence[str]` or `Mapping[str, int]`. Annotate the return with the concrete type it builds, such as `list[str]`.

Expose plain data as a public attribute. Use a property only when access stays cheap and has no surprising side effect. Use a method when the operation does real work.

## SOLID

Follow the shared SOLID rules with these mechanisms.

- One module changes for one reason. Pass a small `Protocol` through `__init__`. The `Protocol` names one capability.
- Add a behavior as a new policy object. Leave a new `if` chain out of code that is already stable.
- A subclass or a `Protocol` implementor keeps the method's inputs, results, and exceptions.
- Depend on the `Protocol`, not on the concrete class. Only the adapter module imports the vendor SDK, and it translates types and errors.
- Add a `Protocol` only under the shared seam rule. Use Pydantic to parse untrusted input at the boundary.

## Imports and values

Group imports as standard library, third party, then local, with a blank line between groups. Use absolute imports. Leave `import *` out.

Compare absence with `is None` and `is not None`.

A default argument stays immutable. Use `None`, and create the mutable object inside the function.

## Errors and resources

Chain a translated exception with `raise NewError("...") from cause`. Close files, locks, and connections with a context manager. Reserve `assert` for internal checks a caller cannot reach. Preconditions and user input raise an exception.

Limit a `try` body to the statements that can raise the exception you handle. Do not `return`, `break`, or `continue` out of `finally`. Raise `ValueError` or `TypeError` when that builtin already describes the failure. Catch an `OSError` subclass instead of inspecting `errno`.

## Documentation

Docstrings follow PEP 257. The summary is one imperative sentence. Write it for the caller: behavior, side effects, and restrictions. Leave the signature and the implementation steps out. Add `Args`, `Returns`, and `Raises` when the function has arguments, a return value worth explaining, or raised exceptions.

A one-line docstring stays on one line. In a longer docstring, leave one blank line after the summary and put the closing quotes on their own line. Leave one blank line between a class docstring and the first method.

```python
"""Return the validated order total.

Args:
    order_id: Identifier of the order to total.
Returns:
    Total in cents.
Raises:
    OrderNotFoundError: The order does not exist.
"""
```

## Spacing

When the project already runs Ruff or Black, that formatter owns line length and spacing. Otherwise use PEP 8 blank lines: two before a top-level function or class, one between methods. Adding a formatter is out of scope unless the task asks for it.
