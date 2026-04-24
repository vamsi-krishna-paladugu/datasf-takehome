# DataSF Employee Compensation Pipeline

Senior Data Engineer take-home. Migrates SF's Employee Compensation dataset to Snowflake with role-based access controls.

## Structure

- `datasf/` — dbt project (staging and marts models)
- `infrastructure/` — Terraform (design artifacts; not deployed)
- `sql/` — Snowflake DDL for RBAC policies

## Pipeline

Medallion architecture: `RAW → STAGING → MARTS`

- **RAW** — all-VARCHAR table loaded via `PUT + COPY INTO`
- **STAGING** — `stg_employee_compensation` view with type casting and comma stripping
- **MARTS** — `fct_employee_compensation` table with `total_compensation` and `tenure_bracket`

## Key findings from profiling

1. **2017 publication policy change** — pre-2017 rows use numeric IDs, 2017+ use real names
2. **Thousand-separator commas** in all numeric columns require `REPLACE` before `CAST`
3. **Source arithmetic is self-consistent** — enables a ready-made audit test
4. **Schema drift** between the data dictionary (22 cols) and delivered file (26 cols)

## RBAC

Three roles with three enforcement mechanisms:

| Role | Access | Mechanism |
|------|--------|-----------|
| `PUBLIC_ACCESS` | Aggregates only | Secure view with k≥5 |
| `HR_ANALYST` | Full records, masked names | Dynamic masking policy |
| `AUDITOR` | Specific departments only | Row access policy (data-driven) |

## Running locally

```bash
cd datasf
dbt deps
dbt build
```

Requires Snowflake connection configured in `~/.dbt/profiles.yml` (not included).

## Status

- Pipeline end-to-end: working (1,096,102 rows, PASS=12 WARN=2)
- RBAC policies: deployed directly via DDL
- Terraform: design artifact, not deployed