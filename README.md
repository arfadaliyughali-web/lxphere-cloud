# LXPHERE Cloud

LXPHERE Cloud is an early-stage cloud platform by LXPHERE Technology. The repository contains a static GitHub Pages frontend and a Supabase-backed account, storage and API-management backend.

## Live components

- register.html / login.html: Supabase email/password registration and sign-in.
- forgot-password.html / update-password.html: Supabase password recovery flow.
- dashboard.html: signed-in customer dashboard and profile summary.
- settings.html: customer profile editing and private profile-picture upload.
- drive.html: private user-folder file upload, listing, download and deletion.
- workspace.html: text and CSV workspace files stored in the private Storage bucket.
- developers.html / projects.html: real account-owned API project management.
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

GitHub Pages is static hosting. It cannot run trusted server processes or protect server-side secrets. The current Developer Cloud supports API projects and API credentials. LX Compute early-access requests can be submitted through compute.html, but this does not provision infrastructure. The platform does not yet provide customer database provisioning, virtual machines, container hosting, build/deploy pipelines, or a general-purpose application API proxy.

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

## Productivity workspace

The authenticated Workspace home links to four separate browser-based productivity tools:

- LX Docs: rich-text editing, page-size presets, tables, links, page breaks, cloud save/open, print and PDF through the browser.
- LX Sheets: editable grid, formula bar, basic arithmetic, SUM/AVERAGE/COUNT/MIN/MAX, cell references, CSV import/export, formatting, cloud save/open, and keyboard cell navigation.
- LX Slides: widescreen slide canvas, slide thumbnails, layouts, themes, speaker notes, slide ordering, presentation mode, and cloud save/open.
- LX Notes: rich-text notes, page settings, word count, tables, links, print and cloud save/open.

Saved workspace files use the private user's UUID folder in the lxphere-user-files bucket. The Workspace recent-files list routes each native file type back to its matching editor. Ctrl/Cmd+S saves from the productivity editors.

The productivity apps are original browser-based tools and are not yet replacements for the complete Microsoft Office feature set. Native DOCX/XLSX/PPTX round-trip compatibility, advanced formula coverage, multi-sheet workbooks, collaborative editing, and native desktop applications remain future engineering work.


## Cloud resource control plane
- `resources.html` provides an authenticated resource request and lifecycle dashboard.
- The `cloud_resources` and `cloud_resource_events` tables store tenant-owned requests and append-only lifecycle events with Row Level Security.
- API gateway v13 supports `create_resource_request`, `list_resources` and `cancel_resource_request`.
- Requests are recorded as `requested`; there is no provider adapter or infrastructure provisioning yet. No request is represented as an active VM, database, container or network.


## Operations review console
- `admin-resources.html` is a restricted operations queue for resource requests.
- The Edge Function checks the trusted Supabase Auth `app_metadata.lxphere_role` claim for the exact value `cloud_admin`. User-editable profile metadata is not used for authorization.
- Administrators can move a new request to `awaiting_provider` or close it. This review action does not provision infrastructure and cannot mark a resource active.
- No administrator is automatically assigned by this code. The project owner must explicitly assign the trusted app-metadata role to the intended operator account in Supabase Auth before the console can be used.


## DigitalOcean provider connection (prepared)
- API gateway v14 includes the administrator-only `admin_provider_status` action.
- The action checks whether the server-side Edge Function secret `DIGITALOCEAN_API_TOKEN` is configured and reports only a boolean. The token is never returned to the browser.
- No provider credential was available during this setup, so the DigitalOcean account is not authenticated yet.
- No paid infrastructure is created by this readiness check. Provisioning must remain disabled until the owner configures credentials, sets spending/quota limits and explicitly authorises a resource creation workflow.


## DigitalOcean catalogue and provisioning readiness
The provider catalogue was checked through the connected DigitalOcean account on 2026-12-23. Available Basic Droplet examples included:
- `s-1vcpu-1gb`: USD $6/month, 1 vCPU, 1 GiB RAM, 25 GiB disk, 1 TiB transfer.
- `s-1vcpu-2gb`: USD $12/month, 1 vCPU, 2 GiB RAM, 50 GiB disk, 2 TiB transfer.
- `s-2vcpu-2gb`: USD $18/month, 2 vCPU, 2 GiB RAM, 60 GiB disk, 3 TiB transfer.
These are provider catalogue rates and can change; taxes and add-ons may apply. No Droplet was created. The account has no active Droplets and no payment method/balance was available in the prior account check.

Candidate regions to benchmark from Nigeria are Singapore (`sgp1`), Bengaluru (`blr1`) and Frankfurt (`fra1`); do not select a default without latency tests. DigitalOcean API access to the volume-list endpoint returned HTTP 403, so block storage permissions/capability must be resolved before offering customer volumes. No VPCs or firewalls were returned in the read-only inventory check.

### Provisioning gate
The connected DigitalOcean account is available through ChatGPT's DigitalOcean connector, but this does not automatically place a DigitalOcean API token inside Supabase Edge Function secrets. The production LXPHERE API must use its own least-privilege server-side credential. Until that credential is configured and tested, provider operations remain catalogue/read-only. No customer-facing create-server action is enabled. Before enabling provisioning, implement owner approval, per-customer quotas, budget caps, idempotency keys, resource ownership mapping, reconciliation, safe deletion, audit events and abuse controls.
