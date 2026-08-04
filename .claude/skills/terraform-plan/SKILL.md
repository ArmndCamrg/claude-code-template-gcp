---
name: terraform-plan
description: Use when running or reviewing terraform plan output to interpret proposed infrastructure changes before apply, including fmt/validate checks and dev/prod separation.
---

# Terraform Plan Skill

## Rules
- run fmt and validate before plan
- never auto-apply by default
- document variables and environments
- separate dev and prod cleanly