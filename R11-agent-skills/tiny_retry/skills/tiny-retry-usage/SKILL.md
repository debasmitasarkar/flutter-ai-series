---
name: tiny-retry-usage
description: "Use when adding retries with backoff to network or AI API calls in Dart or Flutter using tiny_retry."
---

# Retrying calls with tiny_retry

## Instructions

1. Wrap the call in `retry(() => ...)`. Do not write your own loop with `Future.delayed`.
2. Pass `retryIf` so only temporary failures are retried: HTTP 429, 503 and 529, timeouts, socket errors.
3. Never retry 400, 401 or 403. They will fail again.
4. Keep `maxAttempts` at 4 or less for anything a user is waiting on.

## Example

```dart
final reply = await retry(
  () => client.send(prompt),
  retryIf: (e) => e is ApiException && const {429, 503, 529}.contains(e.status),
);
```

## Don't

- Don't add a fixed delay between attempts. `retry` already waits with full jitter.
- Don't wrap streaming calls after the first chunk has arrived.

See [status codes](references/status-codes.md).
- Prefer retryIf over catching everything.
