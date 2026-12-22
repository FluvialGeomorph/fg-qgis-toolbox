# Agent instructions

## Identity and scope

`fg-qgis-toolbox` is the current repository. Treat its code, tests, configuration, and maintained documentation as the authoritative evidence for repository-local behavior.

## Always-applicable rules

- Inspect repository and Git evidence before making consequential changes.
- Keep this file concise; route detailed knowledge into maintained artifacts under `dev/`.
- Preserve unrelated user changes and keep work within the requested repository scope.
- Distinguish verified evidence, reasonable inference, and unknowns.

## Conditional context routes

- Goals, scope, or success criteria: `dev/goals/`
- Architecture, dependencies, or ownership boundaries: `dev/architecture/`
- Consequential and durable choices: `dev/decisions/`
- Governance or artifact lifecycle: `dev/governance/`
- Repeatable development procedures: `dev/workflows/`
- Exact structural contracts: `dev/schemas/`
- Cohesive user-visible capabilities: `dev/features/`
- Resumable unfinished work: `dev/checkpoints/current/`
- R package API, implementation, documentation, or tests: `DESCRIPTION`, `NAMESPACE`, `R/`, `man/`, `tests/testthat/`, and `dev/workflows/r-package-development.md`

Full session transcripts are not normal context sources. Use maintained durable artifacts and concise checkpoints.

## Completion governance

Before declaring meaningful work complete, determine whether it changed goals, architecture, a durable decision, a schema or interface, a repeatable workflow, feature behavior, or resumable state. Update the applicable durable artifact. Create a checkpoint only when useful unfinished state remains.

## Verification and information governance

Run checks proportionate to the change, inspect Git status and diff, and confirm the change boundary. Never record secrets, credentials, PII, restricted data, or unnecessarily large logs in agentic-context artifacts.

## Project participation and shared context

For FG-architecture roles, cross-repository interfaces, migration or shared installation requirements, read `dev/architecture/fg-project-role.md` and the linked governing contracts before choosing a mechanism. Read the local purpose through `dev/goals/README.md`; preserve expert authority, accepted requirements and explicit gaps.

Prefer standard R/ecosystem facilities and short manual procedures over custom build, installation, validation or synchronization machinery. Demonstrate a concrete required capability gap before introducing a new layer. After accepted decisions or discovered drift, use `dev/workflows/maintain-specification-consistency.md` during the work and before completion. For existing scaffold upgrades use `dev/workflows/update-agentic-context.md`; retain local customizations.

For human specification review, follow `spec-book/README.md`. Respect the package-site versus developer-only boundary in the local role document. Source Markdown governs; rendering does not accept a requirement, prove conformance or authorize publication. Do not commit, push, publish, release or deploy without authorization.

For supported software versions, security maintenance and test/release eligibility, read the security route in `dev/architecture/fg-project-role.md`. Follow publicly documented R-community security-supported series and published adoption/deprecation information, accounting for rollout lag; do not require the latest R solely because it is newest. Keep approval, maintenance and tested compatibility distinct.
