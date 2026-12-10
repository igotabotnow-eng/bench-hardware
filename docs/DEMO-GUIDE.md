# Bench demo and submission

Live app: https://bench-personal-hardware-nyc.ripplingazure6.chatgpt.site

Public repo: https://github.com/igotabotnow-eng/bench-hardware

Supabase project: `bench-builder-day-nyc` / `euwnhgobpgxbheoxvsbb` in the `igotabotnow` organization.

## A short walkthrough

1. On the landing page choose **Bring your idea** to enter the fictional Creator workbench.
2. Open **The Daily Mix · draft example**. Its package is missing a battery and fails readiness; a private sample assembly note is attached. Edit the package or start a new project with **Use mixtape example** to demonstrate correcting requirements and publishing.
3. Switch to **Maya · Maker**. Approved Makers must acknowledge confidentiality terms before marketplace access. The demo fixture may already have acknowledged them during verification.
4. Open the project accepting proposals. Submit a private price, approach, turnaround, and delivery method.
5. Switch back to **Creator**, open the project, and choose a Maker. The workspace shows the agreed proposal and target date, with persisted private text chat.
6. Alternatively, open the already-matched **collaboration example** to immediately demonstrate chat and logistics.

The agent skill is available from the header or `/bench-agent-skill.md`. It prepares structured design-package JSON for upload. Supplementary design files upload to a private Supabase Storage bucket.

## Demo boundaries

Demo accounts are shared, intentionally public fictional identities. Do not submit confidential materials under those accounts. Demo projects are isolated from ordinary accounts by immutable database-owned demo membership. New accounts default to unapproved Maker status; approval is an operator action, with no self-approval endpoint.

Vendor estimates are samples, not fetched prices or inventory. Feasibility rules check structured declarations, not file geometry or circuit correctness. Confidentiality checkboxes record actor, role, version, and timestamp, without establishing legal enforceability or ownership. The phone control is an explicitly disabled demonstration. No music library, NFC hardware, purchasing, payments, or shipment tracking is implemented.

## Verification completed

- Production build and five feasibility-rule tests pass.
- Browser: Creator sign-in, missing battery detection, correction, publication, Maker access, proposal submission, selection, and chat persistence across both matched parties.
- Live Supabase: private proposal isolation; denial of anonymous project/file access; matched-workspace isolation; protected Maker approvals; server rejection of invalid packages; private file upload and download; draft file isolation; denial of direct project-state changes.
- Security advisors: no table RLS or database-function findings. The project reports the default warning that leaked-password protection is disabled; this optional Auth setting has not been enabled.
- npm audit reported zero vulnerabilities after updating dependencies.

`npm test` runs offline rule tests. `node scripts/verify-live.mjs` runs live checks using fictional demo accounts and creates a new draft example with a sample private file; it requires network access and the seeded demo users.

## Event submission

Submit the live URL and public repository on the NYC Builder Day page and select the connected Supabase project above. The application title, description, and favicon are already set. Submitting freezes the event preview; live code can still be improved until the event deadline.
