# LXPHERE Cloud API

Base URL: `https://biidnhrdkyetgpdcohfd.supabase.co/functions/v1/lxphere-api`

## Authentication

- Cloud dashboard management calls require a valid Supabase user session (Bearer access token).
- External API consumers use the `x-lxphere-key: lx_live_...` header.
- API secrets are generated with cryptographically secure random bytes. Only SHA-256 hashes are stored in `public.api_keys`.
- The raw secret is displayed once when created. Store it in a server-side secret manager. Never place it in browser JavaScript or GitHub Pages.

## Management actions

Send JSON POST requests with an authenticated user's Supabase session:
- `list_projects`
- `create_project` with `name` and optional `description`
- `list_keys`
- `create_key` with `name` and `project_id`
- `revoke_key` with `key_id`

## API key validation

Send a POST request to the base URL with:
- Header: `x-lxphere-key: <your-issued-key>`
- JSON body: `{"action":"validate_key"}`

A valid key returns `{"valid":true,"project_id":"..." }`; revoked, malformed, or unknown keys return HTTP 401.

## Current scope

This first live gateway supports account-owned API projects, key issuance, listing, revocation, and key validation. It is not yet a general proxy for Drive, databases, AI, or compute. Those service endpoints must be implemented individually with their own input validation, quotas, authorization, and audit logging before being advertised as production APIs.
