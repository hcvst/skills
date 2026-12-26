---
name: "owasp-security-check"
description: "Read-only security review of a web app, API, static site, or server against the OWASP Top 10:2025. Use during spec review, before shipping, and when reviewing code that handles requests, files, secrets, dependencies, or outbound calls. Reports what was checked, what was found, and what could not be checked; never declares a project secure."
---
# OWASP Security Check

Review the project as it is. Stay read-only unless a fix was explicitly requested. Use OWASP Top 10:2025 names: SSRF is part of A01, A03 is software supply chain failures, and A10 is mishandling of exceptional conditions.

## Ground rules
- Never conclude that the project is secure. Say what was checked, what was found, and what could not be reached.
- A finding needs a path from an attacker to the flaw, plus a file and line or a response. If that path cannot be shown, mark it suspect and say what would confirm it.
- Skip controls the project does not have and does not claim, such as login checks in an app with no accounts. Judge it against its own design and threat model.
- Never print secret values. Record secret names only.
- Do not run exploit payloads against systems you do not own, and do not call external services from tests.

## Checklist

### A01 Broken access control, including SSRF and CSRF
- Every privileged action checks authorization on the server. Hiding a link, or checking only in the browser or middleware, is not enough.
- The caller's identity comes from the server's own session or network boundary, never from a client-supplied user id.
- Admin or private listeners are not reachable on public ports. Debug endpoints such as pprof are not public.
- Unauthenticated local/tailnet admin UIs reject unexpected Host headers (blocking DNS rebinding) and reject cross-site writes using Sec-Fetch-Site, with an Origin check when that header is absent. State changes never happen via GET.
- Outbound requests to configured or user-influenced URLs are checked after DNS resolution. Block cloud metadata and link-local addresses. Do not follow redirects without re-checking the target. Do not ban private addresses if private destinations are an intended use; prefer an allowlist.
- File access stays inside an allowed directory, including symlinks that resolve outside it (e.g. `os.Root` in Go 1.24+).
- CORS uses an explicit origin allowlist. Never reflect arbitrary origins, and never combine `*` with credentials.

### A02 Security misconfiguration
- Secure defaults. No leftover debug, seed, or test routes.
- Security headers: `X-Content-Type-Options: nosniff` everywhere; `Content-Security-Policy` and `X-Frame-Options: DENY` (or `frame-ancestors 'none'`) on HTML admin pages; `Referrer-Policy` set. HSTS belongs at the TLS terminator.
- HTTP servers set `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, `IdleTimeout`, and `MaxHeaderBytes`.
- Client IP headers (`CF-Connecting-IP`, `X-Forwarded-For`) are trusted only when the direct TCP peer is a trusted proxy.

### A03 Software supply chain
- The lockfile is committed (`go.sum`, or the ecosystem equivalent).
- Known vulnerabilities are scanned, and each finding is judged by whether this project reaches the vulnerable code.
- CI actions and downloaded scripts are pinned. New dependencies have an acceptable license and are maintained.

### A04 Cryptographic failures
- Secrets are not in the repo, the database, exports, logs, client bundles, or public environment variables.
- Security tokens use `crypto/rand`, vetted algorithms, and constant-time comparison (`hmac.Equal` or `subtle.ConstantTimeCompare`).

### A05 Injection
- SQL is parameterized. No string-built queries with request data.
- HTML output is escaped with a context-aware template (`html/template` in Go). No `eval` or `new Function` in browser code.
- No shell command built from untrusted input. Redirect targets are validated.

### A06 Insecure design
- Untrusted input is validated and bounded: body size, field length, and allowed values.
- Rate limits cover expensive or abuse-prone endpoints, per client and per key. Rate-limit state is bounded in memory.
- Abuse controls (such as timing tokens) are never embedded in cacheable responses.

### A07 Authentication failures
- Where authentication exists: strong password hashing, secure session cookies, session revocation, and rate-limited login.
- Where the network is the access control, that boundary is explicit and tested.

### A08 Software or data integrity
- Inbound webhooks verify a signature over the raw body before acting.
- Outbound webhooks can be signed, and they use timeouts and response-size limits.

### A09 Logging and alerting
- Security-relevant failures are logged: rejected origins, failed token checks, rate-limit hits, webhook failures.
- Logs do not contain secrets, tokens, or full untrusted bodies. Untrusted log fields cannot inject new log lines.

### A10 Mishandling of exceptional conditions
- Security checks fail closed. An error denies the request.
- Clients get generic errors. Details, paths, and stack traces stay in internal logs.
- Partial writes are rolled back where a half-finished change matters.

## Verification
Run the checks that fit the stack, and report fresh output:
- Go: `go test -race ./...`, `go vet ./...`, `gofmt -l .`, `govulncheck ./...`, and `CGO_ENABLED=0 go build ./...` when the project requires a pure-Go build.
- Node: `npm audit` or `pnpm audit`, plus the project's tests and lint.
- Python: `pip-audit`, plus the project's tests.
- Any stack: confirm the lockfile is committed, and scan for committed secrets without printing their values.
- Tests should cover access-control denial, origin and CORS rejection, input limits, path traversal, and security headers where those controls exist.

## Report
List findings worst first. For each one give what is wrong, where, the OWASP 2025 category, how an attacker reaches it, how sure you are, and the smallest fix. Then list what was checked and what could not be checked, and why. Do not end by saying the project is secure.
