# LXPHERE Cloud

LXPHERE Cloud is an early-stage cloud platform by LXPHERE Technology. The repository contains a static GitHub Pages frontend and a Supabase-backed account, storage and API-management backend.

## Live components

- register.html / login.html: Supabase email/password registration and sign-in.
- forgot-password.html / update-password.html: Supabase password recovery flow.
- dashboard.html: signed-in customer dashboard and profile summary.
- Settings.html.: customer profile editing and private profile-picture upload.
- drive.html: private user-folder file upload, listing, download and deletion.
- workspace.html: text and CSV workspace files stored in the private Storage bucket.
- developers.html / projects.html.: real account-owned API project management.
- api.html: API key creation, listing and revocation through the Edge Function.
- integrations.html: live view of registered API projects and active credentials.
- monitoring.html: recorded API-key validation activity.
- databases.html: authenticated database connectivity check against the shared core database.

## Backend

Supabase project: lxphere-cloud (region eu-west-1).
Edge Function: lxphere-api.

Supported actions:
- health
- create_project, list_projects
- create_key, list_keys, revoke_key
- validate_key (API key supplied through x-lxphere-key)
- list_usage

API secrets are generated server-side. Only SHA-256 hashes are stored. The raw key is shown once. API-key validation events are logged and per-key rate limits are enforced by the gateway.

## Important service boundaries

GitHub Pages is static hosting. It cannot run trusted server processes or protect server-side secrets. The current Developer Cloud supports API projects and API credentials; it does not yet provide customer database provisioning, virtual machines, container hosting, build/deploy pipelines, or a general-purpose application API proxy.

The Database page checks the shared LXPHERE core database. It does not provision a separate database for each customer. Integrations lists registered API projects; third-party OAuth connections and webhooks are not enabled. Billing is not connected to a payment processor. Do not represent these unimplemented services as active.

## Configuration and security

- Only the Supabase publishable key belongs in supabase.js. Never commit service-role or secret keys.
- Keep the lxphere-user-files bucket private.
- Storage policies must restrict user paths to the authenticated user's UUID.
- Configure allowed authentication redirect URLs for the GitHub Pages domain.
- Configure production email delivery and rate limits.
- Enable leaked-password protection in Supabase Auth settings (dashboard-level setting; project owner action required).
- Review Supabase Security and Performance Advisors after schema changes.
- Configure backups, support contact, terms, privacy and retention policies before public launch.

## Deployment

GitHub Pages publishes from main. Supabase Edge Functions and database migrations are deployed separately from the static site. After a commit, allow GitHub Pages time to publish and test each workflow using separate customer accounts.
