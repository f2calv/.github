# Python Logging

Apply the shared event policy through the standard-library `logging` pipeline and the
[Python instructions](../../../instructions/python.instructions.md). Inspect the application's
actual web framework and exporter rather than assuming a particular middleware or JSON library.

- Use `logging.getLogger(__name__)`; configure handlers once at the entry point. Trace logger
  effective levels, propagation, handler levels and filters. A record reaching a child and an
  ancestor handler can be emitted twice; propagated records bypass ancestor logger levels and
  filters, but still pass through handler thresholds and filters. Set propagation deliberately
  and test actual output.
- Use constant messages and safe structured `extra` fields. Avoid reserved `LogRecord` names;
  verify the selected formatter/exporter actually includes custom fields. Standard `logging` does
  not produce structured JSON merely because `extra` is supplied.
- Map information, warning, error and critical to `INFO`, `WARNING`, `ERROR` and `CRITICAL`.
  Standard logging has no built-in trace level: explicitly filter successful probes and static
  files by default instead of treating `DEBUG` as trace or silently defining a custom level.
- Capture exceptions at the boundary that handles them, using `logger.exception` in an exception
  handler when a traceback is required. Do not log and rethrow unchanged. Exception text and
  automatic framework context also require privacy review.
- For async request correlation, use the framework's scoped context or `contextvars` with tokens
  reset in `finally`; do not share mutable request context between tasks. Attach only approved
  correlation values and inspect formatter/exporter output.
- Wrap the full framework request lifecycle; derive the matched route template after routing
  rather than logging the raw path. Verify exception handling, cancellation and streaming with
  that framework. Capture records and formatted output to test filtering, propagation, duplicate
  handlers, scope cleanup and sensitive-field exclusion.

Use the existing `LOG_LEVEL` convention, and do not assume reconfiguration changes already
installed handlers. A runtime switch needs the shared authorization, expiry and restoration rules.
The [logging reference](https://docs.python.org/3/library/logging.html#logging.Logger.propagate)
documents hierarchy and propagation.

For example, the shared batch-summary contract can carry a safe count without formatting it into
the message. The configured formatter or exporter must explicitly include the extra field:

```python
"""Emit a batch summary."""

from __future__ import annotations

import logging

logger = logging.getLogger(__name__)


def report_batch(count: int) -> None:
    """Report the number of processed items."""
    logger.info("processed batch", extra={"count": count})
```
