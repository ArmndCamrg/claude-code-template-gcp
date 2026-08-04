---
name: api-design
description: Use when designing or reviewing an HTTP API that serves data — defining endpoints, the OpenAPI contract, versioning, pagination, error schema, auth, or rate limiting. Enforces contract-first design so the frontend's typed client is generated from the contract. Triggers on API design, endpoints, OpenAPI, or building a backend to consume data.
---

# API Design Skill

Framework-agnostic design rules for HTTP APIs. For implementation with FastAPI (routers,
Pydantic models, dependency injection), see the fastapi skill — that skill owns *how* the
contract gets built; this skill owns *what* the contract says.

## Contract-first

`api-contract/openapi.yaml` (repo root) is the single source of truth.

- Write or adjust the OpenAPI contract **before** implementing the endpoint. Implementation
  conforms to the contract, not the other way around.
- The frontend's typed client is generated from this file (see the react skill for consuming
  it). A contract change is a breaking change for that generation step — treat it accordingly.
- Never let the contract drift from the implementation. If a response shape changes, the
  contract changes first, in the same PR.

## Endpoint rules

- **Version from day one**, under `/v1`. Never break a published contract without bumping the
  version — additive changes (new optional field, new endpoint) don't need a bump; anything
  that changes existing response shape or removes a field does.
- **Resources are plural nouns, not verbs.** `GET /v1/customers`, not `GET /v1/getCustomers`.
  Actions that don't map to CRUD are a sub-resource or a verb-suffixed POST
  (`POST /v1/orders/{id}/cancel`), not a new top-level verb endpoint.
- **Paginate every collection.** Cursor-based or limit/offset — pick one convention and use it
  consistently. Never return an unbounded list; a "small" resource today is a timeout tomorrow.
- **Filtering and sorting are documented query params**, not implicit or endpoint-specific
  conventions the client has to guess.

## Schemas and errors

- **Typed request/response schemas** (Pydantic on the FastAPI side). No loose `dict` bodies —
  if it's not in the schema, the contract doesn't say it exists.
- **Consistent error envelope** across every endpoint: `{ code, message, details }`, paired with
  the correct HTTP status code. Clients branch on `code`, not on parsing `message`.

## Auth, limits, reliability

- **Explicit auth per consumer** — API key, OAuth, or IAM, chosen deliberately per endpoint or
  group. No open endpoints by default; an unauthenticated route is an exception that must be
  justified, not the starting state.
- **Rate limiting and timeouts are defined**, not left to infrastructure defaults discovered
  under load.
- **Idempotency for sensitive writes** (payments, resource creation with side effects) — an
  idempotency key so a retried request doesn't double-execute.
- **Structured logging with a request id** threaded through the call. Latency and error rates
  must be observable per endpoint, not just in aggregate.

## Contract tests

- Validate real responses against the OpenAPI schemas — a response that doesn't match its own
  documented shape is a bug, whether or not the caller noticed.
- Test pagination (bounds, next-page behavior), auth failure (missing/invalid credentials), and
  the error envelope format, for every endpoint group — not just the happy path.
