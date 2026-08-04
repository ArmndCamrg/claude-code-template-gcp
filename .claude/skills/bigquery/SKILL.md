---
name: bigquery
description: Use when writing or reviewing BigQuery SQL, designing tables or datasets, or discussing partitioning, clustering, query cost, or raw/core/mart data layering.
---

# BigQuery Skill

## Rules
- document source and grain
- prefer partitioning for large fact-like tables
- use clustering when query patterns justify it
- avoid unnecessary SELECT *
- document cost-sensitive operations
- separate raw/core/mart or similar logical layers