# LXPHERE Cloud — platform expansion blueprint

## Purpose
Build LXPHERE Cloud into a unified cloud control plane for the LXPHERE ecosystem and, over time, a customer-facing cloud platform. The ambition is to cover useful capabilities found across AWS, Google Cloud, Azure and specialist providers. This is a long-term target, not a claim that LXPHERE owns data centres or matches those providers today.

## Current foundation
- Static customer frontend published with GitHub Pages.
- Supabase Auth-backed accounts and password recovery.
- Private user-file storage bucket with a 50 MiB object limit.
- Personal drive and lightweight text/CSV workspace.
- API projects and API-key lifecycle through the lxphere-api Edge Function.
- API-key hashes rather than raw keys; raw keys are shown once.
- API usage events and per-key rate limiting.
- Account profile, support ticket and notification foundations.
- Shared core database for the LXPHERE Cloud application.

These are not equivalent to customer-provisioned VMs, isolated databases, Kubernetes, a general serverless runtime or a global network.

## Capability map
See services.html for the service catalogue and honest availability labels.

### Identity and organisation
Customer identity, verified email, recovery and session controls; organisations, teams, invitations, roles and scoped service accounts; project IAM and audit events; MFA/passkeys and SSO after the identity architecture supports them securely.

### Resource control plane
Create a tenant-aware resource registry containing organisation, project, region, resource type, lifecycle state and provider reference. Add an asynchronous provisioning queue with idempotency keys, retries, cancellation and audit events. Provider adapters must run server-side. Apply quota and policy checks before paid resources are created. Reconcile desired state with provider state.

### Compute
Start with managed app hosting or small isolated container workloads through a provider. Add build runners, deployment environments, logs and rollback. Add VMs only after isolation, image management, network controls, monitoring, backup and abuse response exist. Kubernetes is a major operational commitment, not just a dashboard screen. GPU compute follows proven demand, cost controls and capacity partners.

### Storage
Keep personal drive separate from customer object-storage products. Add tenant-owned buckets, object metadata, quotas, lifecycle, versioning and multipart upload. Add malware scanning and content-type validation before public sharing. Add backup, restore and replication only with documented recovery objectives. Keep user content private by default and issue short-lived signed URLs.

### Data services
Never expose the shared LXPHERE core database as a customer's database. Provision a separate database/project or isolated cluster per customer workload. Add managed PostgreSQL first; later evaluate cache, document database, queues and analytics. Automate backup, patching, connection limits, credential rotation and deletion lifecycle.

### Networking and edge
Add domain/DNS integration and TLS lifecycle. Add private network and firewall policy abstractions. Add load balancing, CDN and DDoS/WAF through reputable providers before attempting to operate a global network. Offer VPN/private connectivity only when operational support exists.

### Security and reliability
Enforce least privilege and tenant ownership in every database policy and API action. Keep service-role and provider secrets server-side only. Add MFA for privileged roles, rate limits, abuse controls and audit events. Add central monitoring, alerting, incident runbooks and a status page. Test restore procedures, not just backup creation. Establish data retention, deletion, privacy, support and incident notification policies. Review Supabase Security and Performance Advisors after database changes.

### Developer experience
Versioned API, OpenAPI specification, SDKs and webhook signing. API key scopes, rotation, per-project quotas and idempotency. CLI, deployment templates, logs, metrics and sandbox/test environment separated from production.

### Billing and operations
Meter resources from authoritative backend events. Add budgets, usage alerts, invoices, payment integration and failed-payment handling. Client-side totals must never determine billable usage. Set spend ceilings and kill switches before paid compute is enabled.

## Recommended delivery sequence
1. Foundation hardening: auth redirects, leaked-password protection, RLS, storage policies, CORS, indexes, backup and support workflows.
2. Customer experience: consistent navigation, resource catalogue, project/organisation model, notifications and clear service states.
3. Object storage product: bucket ownership, quotas, object API, signed links, lifecycle and usage metering.
4. Developer platform: API scopes, OpenAPI, webhooks, SDK, logs, rate-limit configuration and sandbox keys.
5. Managed app deployment: integrate an established provider, provision one low-risk app type, build logs and rollback.
6. Managed database provisioning: separate customer database instances, credentials, backups and lifecycle automation.
7. Network and security services: DNS, TLS, WAF, private networking and observability through partner infrastructure.
8. Compute expansion: VMs, containers, autoscaling, GPU and regional options after operations and unit economics are proven.

## Non-negotiable architecture rules
- GitHub Pages is only a static frontend. It must never contain service-role keys, provider credentials or trusted provisioning logic.
- Browser requests go to authenticated backend APIs. The backend validates identity, organisation membership, role, quota and policy before provisioning.
- Each resource has an owner, project, region, lifecycle state, provider ID and audit history.
- Provisioning is asynchronous and idempotent. A double tap must not create duplicate paid resources.
- Every provider adapter needs cost estimates, quota ceilings, timeout handling and deletion/reconciliation behavior.
- Keep production and test environments separate. Use migrations and backups; do not experiment on production customer data.
- Do not mark a service Available until it can provision, operate, monitor, bill and support the resource.

## Build versus partner
Build LXPHERE identity, dashboard, unified resource model, developer experience, policies, billing interface and ecosystem integrations. Initially rent or integrate compute, database, network and edge capacity from established providers. Owning physical data centres or recreating all AWS/Azure/GCP infrastructure is not a realistic first milestone.

## Launch gates
The current GitHub Pages plus Supabase setup is a useful early-stage foundation, not a production hyperscaler. Before commercial launch, confirm email delivery, leaked-password protection, data retention, backups, incident response, payment handling, support ownership, service terms and provider contracts. Pricing must reflect measured infrastructure costs and must not promise unbuilt services.


## Implemented control-plane foundation (December 2026)
The first resource registry is now implemented in Supabase: `cloud_resources` stores owner, optional API project, resource type, requested name, region preference, configuration, lifecycle status and provider reference fields. `cloud_resource_events` stores request/cancellation history. RLS allows authenticated users to read only their own rows; writes are mediated by the authenticated API gateway. The resource dashboard can create, list and cancel requests while they remain in the requested state. This is a request registry only: no provider is connected, no resource is provisioned, and no billing meter is activated. The next phase is a server-side provider adapter with explicit provider credentials, quota/cost gates, idempotency, reconciliation and test-environment validation.
