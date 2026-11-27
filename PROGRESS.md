# Progress

One page that says exactly where this course is. It is a **mirror**: each item's owner is named
at the bottom of this file, and the owners win if the two disagree. **The journey logs
(`hiver/journey/`) are the evidence for everything ticked here** — a checkbox without a
journal entry is a gap, not progress.

## One-line status

> Course shell complete. Agentic AI modules 0–11 synced (module 6 is a planned gap, taught
> locally). Lakehouse week 1 done (synthetic); weeks 2–5 happen inside the Hiver build.
> **Hiver build: not started** — no pipeline/agent/eval code; Phase 0 exit items open and
> `journey/00-start-here.md` + `journey/01-problem-framing.md` are blank.

## At a glance

| Area | Completed | In progress | Next |
|---|---|---|---|
| Agentic AI | Python basics → custom tools, i.e. modules 0 → 11 | RAG, async coding, data validation (days 7–9, pulled ahead) | LangGraph + agent loop (module 6 gap, primer written locally) |
| Lakehouse | Week 1: RustFS + Spark + Iceberg medallion on synthetic trades | Weeks 2–5 (folded into Hiver Phases 2–5) | Week 2 → Phase 2 of the build |
| Hiver build | Repo shell only — no pipeline/agent/eval code; decisions + learning log started | Phase 0 exit items | Phase 1 problem framing |
| Concepts layer | 01–16 + 26 written | 17–25 and 27–33 planned | write each when its phase starts |

---

## 1. Agentic AI course — [separate fork](https://github.com/naguraghu99/40_day_of_agentic_ai)

| Module | Status |
|---|---|
| 0. Python basics | done |
| 1. Data structures | done |
| 2. Number guessing game | done |
| 3. LLM and terminology | done |
| 4. Prompt engineering | done |
| 5. Tool calling | done |
| 6. LangGraph / agent loop *(planned gap — taught locally in `hiver/agent/langgraph-primer.md`)* | planned |
| 7. Simple RAG | pulled in ahead of schedule (needed for the build) |
| 8. Async coding | pulled in ahead of schedule |
| 9. Data validation | pulled in ahead of schedule |
| 10. Memory management | done (synced 2026-10) — [module folder](https://github.com/naguraghu99/40_day_of_agentic_ai/tree/main/10.memory_management) |
| 11. Custom tools (+ MCP intro) | done (synced 2026-10) — [module folder](https://github.com/naguraghu99/40_day_of_agentic_ai/tree/main/11.tools-custom) |

Status language: `done` · `in progress` · `pulled in ahead of schedule` (synced during the
2026-09 restructure) · `planned`.

Both new modules are `done` as **synced course content**, not as course homework: the upstream code
is in place and `details.md` explains it, but nothing here has been run end-to-end against Groq yet,
so there is no journey entry for them. Module 10's `6.semantic_memory.py` additionally needs
`langchain-huggingface` + `sentence-transformers`, which are deliberately **not** in the pinned set
(see [`SETUP.md`](SETUP.md)) — so it is "done" only once that extra install is verified.

---

## 2. Lakehouse course — `lakehouse/`

| Week | Topic | Status | Proven by |
|---|---|---|---|
| 1 | Ingestion, storage, local env | done | `bronze_silver_gold.py` on RustFS + Spark + Iceberg |
| 2 | Parquet, Spark, tables, metadata | waits for Phase 2 | real-tweets Bronze→Silver→Gold |
| 3 | Streaming, partitioning, resilience | waits for Phase 5 | simulated file-source backlog |
| 4 | Orchestration, querying, ops | waits for Phase 5 | Airflow DAG + Trino queries |
| 5 | Data quality, catalog, governance | waits for Phase 4 | DQ checks + golden-set provenance |

The point of weeks 2–5 is completed *inside* the Hiver build, not as standalone exercises —
that is what `COURSE.md` calls "both skill sets, one problem".

---

## 3. Hiver build — `hiver/ROADMAP.md`

Do these in order; a phase's checkboxes are its definition of done.

- [x] Phase 0 **setup** — Python, Groq, RustFS/Spark/Iceberg installed (installation only, not the exit)
- [ ] **Phase 0 exit items** — 0B: re-run Week 1 pipeline · 0A: re-run `tool_calling.py` · then fill `journey/00-start-here.md` *(this gates Phase 1)*
- [ ] Phase 1 — problem framing (brand, intents, "good")
- [ ] Phase 2 — lakehouse ingest: Bronze → Silver → Gold + eval_pool holdout
- [ ] Phase 3 — baselines + agent v0
- [ ] Phase 4 — golden set + eval harness
- [ ] Phase 5 — harden: guardrails, memory, DAG, streaming
- [ ] Phase 6 — report + publish
- [ ] **Repro rule** — clean clone → headline numbers in < 15 min
- [ ] **Honesty rule** — every headline number carries a "what's misleading about this?" note

## 4. Concepts layer — `concepts/`

The authoritative index + status lives in `concepts/README.md`. Summary:

- **Done (01–16, 26):** LLM → tokens → sampling → prompting → CoT → frameworks → agent loop →
  tool calling → medallion → append-only → parquet/iceberg → RAG → grounding → data leakage →
  baseline thinking → golden set → containers.
- **Planned (17–25, 27–33):** eval + hardening (17–25), object store / Spark / embeddings /
  REST (27–30), and the review appendices: thread reconstruction (31), class imbalance (32),
  cost & latency (33).

The rule (from `concepts/README.md`): a concept is written **when the phase that uses it
starts** — nothing goes stale, nothing is ghost-written ahead of the build.

---

## How to update this file

**This file is a mirror, not an owner.** Each item has exactly one owning file:

| Item | Owner |
|---|---|
| Build phases + exit checkboxes | `hiver/ROADMAP.md` |
| Concept status | `concepts/README.md` |
| Lakehouse week status | `lakehouse/week-N/README.md` |
| Agentic module status | the [40-day fork](https://github.com/naguraghu99/40_day_of_agentic_ai) |

When a checkbox flips, update the **owner first**, then this mirror. If the lists disagree,
the owner wins. `COURSE.md` and `hiver/weekly-plan.html` carry no status at all.
The CI workflow in `.github/workflows/validate.yml` re-checks the repo structure automatically.