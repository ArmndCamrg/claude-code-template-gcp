# Claude Code GCP Template

## 1. Overview

Reusable repository template for Google Cloud, data engineering, RAG/agentic systems, web applications (including premium, animation-driven data products), data governance (GCP Dataplex and Microsoft Purview), and secure CI/CD — built to be driven end-to-end by Claude Code.

## 2. Project Type

This template supports one or more of the following:

- Data Engineering
- RAG / Agentic System
- Web Application — three delivery routes (see `.claude/skills/ux-ui`):
  - **Route A** — formal web app
  - **Route B** — analytical pilot (Streamlit)
  - **Route C** — premium data product (distinctive design, motion, and a "hero" visualization)
- Data Governance (GCP Dataplex, Microsoft Purview)
- Cloud Deployment

## 3. Core Stack

- **Languages:** Python, SQL, TypeScript, JavaScript, Bash, YAML, Terraform
- **Backend:** FastAPI, contract-first APIs (`api-contract/openapi.yaml` is the source of truth — see `.claude/skills/api-design`)
- **Frontend:** React, Next.js, Vite, Tailwind CSS; for Route C: a shared design system (`.claude/skills/design-system`), Motion (`motion/react`) for animation, Visx + Recharts for data visualization, TanStack Query for server state
- **Cloud services:** BigQuery, GCS, Cloud Run, Pub/Sub, Secret Manager, Artifact Registry, Cloud Build, Workflows, Vertex AI
- **CI/CD:** GitHub Actions + Cloud Build
- **IaC:** Terraform

## 4. Repository Structure

```text
.
├─ src/
├─ tests/
├─ docs/
├─ infra/
├─ scripts/
├─ cloudbuild/
├─ api-contract/        # openapi.yaml — single source of truth for the API
└─ .claude/
   ├─ agents/           # model-routed specialist agents
   ├─ commands/         # /autodream /ralph-loop /review-security /ship-dev /handoff
   ├─ hooks/            # pre-command guard (blocks terraform apply/destroy, prod deploys)
   ├─ skills/           # 32 skills, auto-loaded by trigger — see CLAUDE.md
   ├─ prod-projects.txt # per-project prod denylist (empty by default in this template)
   └─ settings.json     # permissions, hooks, default model, status line
```

## 5. Guardrails

- `terraform apply` / `destroy` are blocked unconditionally from Claude Code.
- Editing `.claude/`, infra, workflows, Cloud Build config, or the Dockerfile requires explicit approval.
- `.env`, credentials, and service-account files cannot be read by Claude Code.
- Default model is Sonnet 4.6; commands and agents are pinned per task (see `CLAUDE.md`).

Full rules, phase-by-phase workflow, and the plan format live in `CLAUDE.md` — read it before starting a new project from this template.

## Planning Templates

This repository can include optional planning templates to improve project framing before implementation.

Current example:

- `docs/templates/ui-brief.md` — UX/UI framing for web application projects
