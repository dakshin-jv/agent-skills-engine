---
paths:
  - "**/*.py"
  - "**/*.pyi"
---

# Python

This file extends `coding-guidelines.md` and overrides its §3 casing, §6 syntax and §7 spacing. It assumes Python 3.10 or later. The project's own `ruff`, `black`, `mypy` or `pyright` config wins.

## Naming

| Entity | Form | Example |
|---|---|---|
| Module, function, method, variable | `lower_with_under` | `order_lines`, `build_refund_entry` |
| Class, exception | `CapWords`, with an `Error` suffix for exceptions | `RefundService`, `InvoiceValidationError` |
| Constant | `CAPS_WITH_UNDER` | `MAX_RETRIES` |
| Private | `_leading_underscore` | `_get_unpaid_lines` |

## Classes

- **Port:** a `typing.Protocol` named for the capability (`PaymentGateway`), defined in the module that consumes it.
- **Value object:** `@dataclass(frozen=True, slots=True)`, with no I/O.
- **Boundary model:** use Pydantic only if it's already a dependency. Use it at the edge only and convert to plain types inside. Otherwise, use a dataclass with explicit validation.
- **Service:** receives collaborators through `__init__`. Only adapter modules import vendor SDKs.
- `staticmethod` is rare, so prefer a module-level function. Properties are cheap nouns with no I/O.

## Docstrings

Use the §6 formula in `"""triple quotes"""`, with sections as indented labels. Every new logic module gets a module docstring (`__init__.py` is exempt). Its first line states the purpose and output, followed by a `Classes:` list of every top-level class, if there are any.

```python
"""Refund stages: validates a refund request and posts it to the payment gateway.

Classes:
    ValidateRefund — checks a refund request against the original order.
    PostRefund — sends an approved refund through the gateway adapter.
"""


def issue_refund(order_id: str, amount_cents: int) -> RefundReceipt | None:
    """Refund part or all of a settled order.

    Steps:
        1. Return None when the order is not settled yet.
        2. Reject amounts above the refundable balance.
        3. Post the refund through the gateway.

    Returns:
        The gateway receipt, or None when the order is not settled.

    Raises:
        RefundLimitError: The amount exceeds the refundable balance.

    Depends on:
        PaymentGateway for the remote call.
    """
```

## Type annotations

- Annotate every parameter and return, public and private. `__init__` declares `-> None`.
- Use built-in generics and unions (`list[str]`, `str | None`). Import from `typing` only when no built-in exists.
- Keep a signature on one line if it fits in 120 characters. Otherwise, put one parameter per line with a trailing comma.
- Annotate new or edited code only. Don't annotate untouched code.

## Spacing

Follow PEP 8 plus §7: 2 blank lines before a top-level function or class, and 1 between methods.

## Errors

- Domain errors subclass one project base error, so a boundary can catch them as a family.
- Use `except Exception` only at a boundary. Log it with `logger.exception(...)` to keep the traceback, then return an explicit failure or re-raise. Never use a bare `except:`, because it also catches `KeyboardInterrupt` and `SystemExit`.
- Translate at a boundary with `raise PaymentDeclinedError(f"charge invoice {invoice_id}") from err`. Use `from None` only when the original would leak a secret.
- Don't catch and re-raise just to change a message. To add context without changing the type on 3.11+, call `err.add_note(...)` and then a bare `raise`.

## Verify

Run what the project configures, out of `ruff check`, `ruff format --check`, `mypy` or `pyright`, and `pytest`. When there's a lockfile, use the project's runner (`uv run`, `poetry run`). Scope checks to the changed files or package first, then run the full suite once before you finish.
