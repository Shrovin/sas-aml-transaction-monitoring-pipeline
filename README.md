# SAS AML Transaction Monitoring & Customer Risk Data Pipeline

A SAS-based data engineering pipeline that simulates a bank's BSA/AML
(Bank Secrecy Act / Anti-Money Laundering) compliance workflow: ingesting
KYC customer data, account data, and transactions, building a proper
dimensional data warehouse (with a working Type-2 Slowly Changing
Dimension for customer risk history), running automated data quality
checks, and applying five real AML detection rules to flag suspicious
activity.

Built end-to-end in SAS (Base SAS / SAS Studio, via the free **SAS
OnDemand for Academics**) to demonstrate data engineering skills relevant
to banking and financial services, where SAS remains a core platform for
risk, compliance, and regulatory reporting work.

## Business scenario

A bank's compliance function needs a trustworthy pipeline that ingests
customer (KYC), account, and daily transaction data, tracks each
customer's risk rating over time, and flags suspicious patterns using
real BSA rules — producing output a compliance analyst could act on.

## Regulatory concepts encoded

- **CTR (Currency Transaction Report):** cash transaction(s) totaling
  $10,000+ for one customer in one day must be reported to FinCEN.
- **Structuring:** deliberately splitting cash amounts into smaller
  transactions to stay under the $10,000 CTR threshold — itself a
  federal crime, detected here via clusters of near-threshold cash
  transactions within a short time window.
- **SAR (Suspicious Activity Report) candidacy:** built from accumulated
  red flags (risk rating, high-risk countries, unusual volume vs.
  declared profile) rather than a single fixed rule.

## Architecture

Four layers, each its own SAS library: `raw` (source extracts, untouched),
`stage` (cleaned/conformed, bad rows routed to `_rejected` tables instead
of silently dropped), `dw` (star schema: `dim_customer` SCD2,
`dim_account`, `dim_branch`, `dim_date`, `fact_transactions`), and
`audit` (data quality log). Detection rules read from the warehouse and
write to `fact_alerts`.

```mermaid
flowchart LR
    A[raw: customers, accounts,\nbranches, transactions,\nhigh_risk_countries] --> B[stage: cleaned,\nrejected rows isolated]
    B --> C[dw: dim_customer SCD2,\ndim_account, dim_branch,\ndim_date, fact_transactions]
    C --> D{5 AML rules}
    D --> E[fact_alerts]
    C --> F[Data Quality checks]
    F --> G[audit.dq_log]
```

## What's implemented and verified working

- **Source data:** 15 customers (KYC profiles with risk rating, PEP flag,
  expected monthly volume), 16 accounts, 4 branches, a 7-country
  high-risk reference list, and 35 raw transactions (including two
  intentional data problems: one duplicate row, one row with a bad date
  format and a negative amount).
- **Cleaning:** duplicate transaction removed via `PROC SORT NODUPKEY`;
  the bad row isolated into `stage.transactions_rejected` with a specific
  reason, rather than deleted silently.
- **Dimensional model:** `dim_customer` is a true **Type-2 SCD** — proven
  by simulating a real event (a customer's risk rating upgraded from Low
  to High after a suspicious pattern was detected), which correctly
  closed the old row and inserted a new versioned row rather than
  overwriting history.
- **Fact table:** 33 clean transactions joined to all four dimensions via
  surrogate keys.
- **AML detection rules (5), all verified against the sample data:**
  - CTR threshold monitoring — 2 alerts (single and same-day-aggregated
    cash transactions ≥ $10,000)
  - Structuring detection — 1 alert (3 cash deposits just under $10,000,
    clustered within 2 days)
  - High-risk country flagging — 5 alerts (transactions tied to Russia,
    Iran, North Korea)
  - Rapid fund movement — 1 alert (large inflow followed by a
    similarly-sized outflow one day later)
  - Velocity vs. declared volume — 2 alerts (actual activity 6.8x and
    13.7x a customer's declared expected monthly volume)
  - **11 total alerts**, with one customer (a structuring case) also
    triggering the velocity rule — exactly the kind of overlap that makes
    a strong SAR-candidate case in practice.
- **Data quality framework:** a reusable `%dq_rule` macro checks
  referential integrity (no orphaned fact keys), duplicate-key protection
  on the SCD2 dimension, and value plausibility. All 4 rules implemented
  pass cleanly against the built warehouse.

## How to run it

Each numbered script in `sas/` runs independently (each starts with
`%include "&ROOT./sas/00_setup.sas";`) — run them in order in SAS Studio:

1. `00_setup.sas` — library assignments (update `%let ROOT = ...` to your path first)
2. `01_create_customers.sas` through `05_create_transactions.sas` — source data
3. `06_clean_transactions.sas`, `07_flag_bad_transactions.sas`, `08_stage_remaining_sources.sas` — cleaning
4. `09_build_dim_branch.sas` through `14_build_fact_transactions.sas` — star schema
5. `16_rule_structuring.sas` through `19_rule_velocity.sas` — AML detection rules (run in this order; each rebuilds `fact_alerts` cumulatively)
6. `20_dq_framework.sas`, `21_run_dq_checks.sas` — data quality checks

A single-click driver script (`22_driver.sas`) exists but currently has an
intermittent bug (likely a SAS Studio autosave/file-sync issue affecting
one or more included files) that occasionally produces a stray duplicate
alert row. Running the scripts individually in the order above is the
reliable path today; fixing the driver is a natural next improvement.

## Known simplifications (documented, not hidden)

- `fact_transactions` joins each transaction to the customer's *current*
  risk rating (`is_current = 1`), not the rating effective as of the
  transaction date. A fully correct "as-of" join would use
  `transaction_date between effective_date and end_date` instead.
- Structuring detection flags a *cluster* of near-threshold transactions
  within a 6-day window for a customer, rather than a true sliding
  window recalculated per-transaction — simpler to implement and explain,
  functionally equivalent for this dataset's scale.
- `dim_customer`'s SCD2 update in this project demonstrates the mechanism
  via one simulated business event rather than automated change-detection
  across incremental loads — a real system would compare each new source
  extract against the current dimension to detect changes automatically.

## Why this is an educational simulation, not a production system

This project uses synthetic data and simplified rules to demonstrate data
engineering concepts (dimensional modeling, SCD2, data quality frameworks,
rule-based detection) in a banking-relevant context. Real AML systems are
significantly more sophisticated, typically vendor-built (SAS Anti-Money
Laundering, Actimize, Mantas) and subject to extensive regulatory
validation. This is a learning project, built and understood end-to-end
by hand, not a claim of production-readiness.

## License

MIT
