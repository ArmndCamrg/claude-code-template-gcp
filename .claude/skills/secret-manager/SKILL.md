---
name: secret-manager
description: Use when handling secrets, API keys, or credentials in code or config, or when discussing Secret Manager, runtime secret injection, or .env / .env.example content.
---

# Secret Manager Skill

## Rules
- never hardcode secrets
- prefer runtime injection
- document required secret names, not values
- keep .env.example safe and fake