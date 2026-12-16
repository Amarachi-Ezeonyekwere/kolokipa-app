# KoloKipa API

A REST API for managing rotating savings circles. This guide is for developers
who want to call it from their own app. The full machine-readable spec is in
[`docs/api/openapi.json`](api/openapi.json) and can be imported into Postman,
Insomnia, or any OpenAPI code generator.

## Base URL

| Environment | Base URL |
|---|---|
| Local (Docker Compose) | `http://localhost:8080` |
| AWS | `http://<load-balancer-address>/api` |

Interactive docs (local only): `http://localhost:8080/swagger-ui.html`.
Swagger is disabled on AWS on purpose; this file and the committed spec are the reference there.

## Authentication

1. `POST /auth/register` or `POST /auth/login` returns a JWT in the `token` field.
2. Send it on every other request: `Authorization: Bearer <token>`.
3. Tokens last 24 hours. After that, log in again.

A missing, invalid, or expired token returns `403`.

```bash
# Register (use /auth/login for an existing account)
curl -s -X POST http://localhost:8080/auth/register \
  -H "Content-Type: application/json" \
  -d '{"fullName":"Ada Obi","email":"ada@example.com","password":"at-least-8-chars"}'

# Use the token
curl -s http://localhost:8080/circles -H "Authorization: Bearer <token>"
```

## Endpoints

| Method | Path | Purpose |
|---|---|---|
| POST | `/auth/register` | Create an account. Body: `fullName`, `email`, `password` (8+ chars). |
| POST | `/auth/login` | Log in. Body: `email`, `password`. |
| GET | `/circles` | List circles you own or belong to. |
| POST | `/circles` | Create a circle. Body: `name`, `contributionAmount`, `cycleFrequency` (`WEEKLY` or `MONTHLY`), `terminologyProfile`, `currency`, `timezone` (IANA, e.g. `Africa/Lagos`). |
| GET | `/circles/{circleId}` | One circle. |
| GET | `/circles/{circleId}/members` | List members. |
| POST | `/circles/{circleId}/members` | Add a member. Body: `fullName`, `email`. |
| GET | `/circles/{circleId}/cycles` | List cycles. |
| POST | `/circles/{circleId}/cycles` | Start the next cycle. No body. The server picks the collector by join order. |
| GET | `/circles/{circleId}/cycles/{cycleId}/contributions` | Contributions for a cycle. |
| PATCH | `/circles/{circleId}/cycles/{cycleId}/contributions/{contributionId}/pay` | Mark a contribution paid. |
| GET | `/circles/{circleId}/summary` | Collection rate, total collected, cycles completed, member count. |
| GET | `/circles/{circleId}/members/{memberId}/contributions` | One member's contribution history. |
| GET | `/circles/{circleId}/missed-payments` | Contributions past their deadline and unpaid. |

## Rules worth knowing

- You cannot start a new cycle until the previous one is complete, and a circle needs at least one member.
- A cycle completes automatically when every contribution is marked paid.
- Deadlines use the circle's timezone. Missed payments are detected automatically.
- Members are linked to accounts by email: anyone who registers with the email a member was added under sees that circle.

## Errors

Errors return JSON, for example:

```json
{ "error": "Bad Request", "message": "An account with this email already exists", "timestamp": "2026-09-05T13:17:21Z", "status": 400 }
```

| Status | Meaning |
|---|---|
| 400 | Validation failed or a business rule was broken |
| 403 | Missing, invalid, or expired token |
| 404 | The resource does not exist, or is not yours |
