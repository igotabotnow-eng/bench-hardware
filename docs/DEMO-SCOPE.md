# Personal hardware fabrication demo

## Purpose

Help people turn agent-assisted hardware ideas into physical objects for themselves and their families. The service supports small quantities, prototypes, and polished personal builds, rather than production manufacturing.

## Agreed journey

1. A Creator uses a downloadable agent skill with their existing agent to prepare a standard design package, then uploads it through the app. An MCP server is outside the demo.
2. A simple feasibility check identifies missing functional essentials and submission information. Blocking gaps stop marketplace submission; warnings remain visible for Maker review. The Creator can update the package and rerun checks. Results identify the checks performed and use “Ready for maker review,” without certifying technical feasibility.
3. The Creator acknowledges confidentiality terms on submission. Projects and files enter a private marketplace accessible only to manually approved Makers who have acknowledged confidentiality terms. Record acknowledgments with actor, text version, and time. This is a demo acknowledgment flow, without claims of legal enforceability or verified ownership.
4. Makers inspect category, required skills/equipment, package files, check results, and estimated parts costs. Vendor estimates use clearly labeled sample data attributed to Adafruit, DigiKey, and PCBWay; there is no live inventory, sourcing, or purchasing.
5. Makers submit private Proposals with total price, inclusions, turnaround, and pickup/shipping method. Only the Creator and submitting Maker can view each Proposal.
6. The Creator accepts one Proposal, closing further Proposals and creating a Match. A private Project workspace shows agreed price, target date, delivery arrangements, and working text chat. Its phone control is visibly marked as a demo.

## Sample project

A personal portable MP3 player for daily mixtapes. A home agent selects songs from the Creator's own CD music library. Tapping the player at a personal CD stand initiates the intended transfer interaction. This is an illustrative high-level project brief; the hardware, home agent, music library, and transfer mechanism are not implemented by this app.

The first supported package concerns low-voltage electronics using off-the-shelf parts, a fabricated enclosure, a BOM, and assembly instructions. Simple demo checks should expose missing power, charging, and transfer information where applicable. An uploaded file's existence is not evidence that a circuit works. Custom PCB fabrication and broader fabrication disciplines are future scope.

## Boundaries

No payments, binding purchase flow, live vendor integrations, equipment booking, shipping tracking, working phone line, or production-scale manufacturing workflows. No public access to marketplace packages or competing Makers' Proposals.

## Event requirements to carry into implementation

- Start a new public repository after the event build window begins.
- Commit and push meaningful changes continuously during the build.
- Use at least two Supabase services, as requested by the Creator; published rules require at least one eligible service.
- Deliver a functioning public app URL, with private project content gated behind access controls.
- Set site title, description, and icon before submitting, because submission freezes the preview.
- Submit the live URL, public repository, and connected Supabase project before the deadline. Continue improving the deployed app afterward within the build window.

## Confirmed implementation

Use Supabase Database, Auth, and private Storage for records, identity/access boundaries, and design files. Prioritize a working persisted chat; Realtime is optional after the complete journey works. Keep the interface to a Creator submission/project view, a gated Maker marketplace, and a shared matched workspace. Provide clearly labeled sample project/vendor data and preapproved demo Maker accounts for demonstration.

Allow one person to participate as both Creator and Maker, while preventing a person from proposing on their own Project. Scope Maker approval and confidentiality gates to Maker access.

The Creator confirmed this scope and authorized implementation. The working demo uses Database, Auth, and private Storage; chat persists to the database and refreshes every five seconds.
