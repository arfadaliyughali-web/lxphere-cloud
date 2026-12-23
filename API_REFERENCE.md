# LXPHERE Cloud API

Base URL: https://biidnhrdkyetgpdcohfd.supabase.co/functions/v1/lxphere-api

## Authentication

- Account management actions require a valid Supabase user session (Bearer access token).
- API-key validation uses the x-lxphere-key header.
- API keys are cryptographically generated. Only SHA-256 hashes are stored.
- The raw secret is shown once. Store it in a trusted server-side secret manager, never in browser code or a public repository.

## Actions

POST JSON body actions:
- health — public gateway health response.
- list_projects / create_project — signed-in customer's API projects.
- list_keys / create_key / revoke_key — signed-in customer's API credentials.
- list_usage — signed-in customer's recent API validation events.
- create_share, list_shares, revoke_share — owner-controlled expiring file-sharing links.
- resolve_share — public bearer-link resolution that returns a five-minute signed file URL.
- validate_key — validate the x-lxphere-key header for an issued key.

## API-key validation example

POST to the base URL with:
- Header: x-lxphere-key: lx_live_<your-issued-secret>
- JSON body: {"action":"validate_key"}

Valid keys return valid=true, project_id and the configured per-minute request limit. Invalid or revoked keys return HTTP 401. Requests over the configured per-key limit return HTTP 429. Usage events are written by the service role through an atomic database function.

## Scope

The current gateway provides project registration, key lifecycle management, key validation, per-key rate limiting and usage records. It is not a general proxy for storage, databases, AI, compute, hosting, or deployment. Each product API must be designed and authorized separately before it can be advertised as a live service.
