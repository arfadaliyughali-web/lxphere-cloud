# LXPHERE Cloud

LXPHERE Cloud is an early-stage LXPHERE Technology infrastructure and productivity prototype.

## Current repository

- `index.html`: public product landing page.
- `register.html` / `login.html`: Supabase email/password account flows.
- `forgot-password.html` / `update-password.html`: password recovery flow.
- `dashboard.html`: account dashboard and storage summary.
- `drive.html`: file upload, listing, download and deletion interface.
- `workspace.html`: text and CSV workspace stored in Supabase Storage.
- `shared.html`, `projects.html.`, support, billing, settings and other pages: several are currently browser-side demonstrations, not fully backed multi-user services.

## Configuration

The shared browser client is configured in `supabase.js`. The public publishable/anon key is intended for browser use; never put a Supabase `service_role` or secret key in this repository.

The Supabase project must have:
1. Email/password authentication enabled.
2. The GitHub Pages site URL and redirect URLs configured in Authentication URL settings, including `https://arfadaliyughali-web.github.io/lxphere-cloud/**`.
3. A private Storage bucket named `lxphere-user-files`.
4. Storage policies that restrict each signed-in user to objects whose first path segment is their own `auth.uid()`. Apply and test least-privilege policies for SELECT, INSERT, UPDATE and DELETE before storing real user files.
5. Email delivery configured for signup confirmation and password recovery.

## Important limitations

GitHub Pages hosts static frontend files. It does not run server-side code, protect secrets, process background jobs, or provide a trusted API server. Features requiring trusted server logic, payment processing, team collaboration, API keys, compute instances, databases or administrative controls need a secure backend and appropriate provider infrastructure.

Some interface pages are still prototypes and may use browser local storage. Browser-local demo records do not sync between devices. Billing does not process payments. No storage quota or uptime guarantee is currently defined.

## Security and launch checklist

- Keep the Storage bucket private.
- Verify Storage policies with two separate test accounts: one account must never list, download, overwrite or delete another account's files.
- Test signup, email confirmation, sign-in, sign-out and password reset using real test accounts.
- Restrict allowed redirect URLs to the intended domains.
- Enable appropriate email rate limits and abuse protection in Supabase.
- Add a reviewed privacy notice, terms, retention policy and verified support contact.
- Add server-side controls before enabling payments, privileged administration or public API features.
- Keep independent backups of important data.

## Deployment

The site is published through GitHub Pages from the repository's `main` branch. Changes committed to `main` may take a short time to appear on the live site.
