# Agentic AI × Lakehouse Mastery — via the Hiver Problem

> Learn both worlds by solving **one real problem**: turn ~3M messy Twitter support tweets into a trustworthy AI support agent, built on a real lakehouse.

> This repo is part of a **public, learn-by-building course**. If you are a learner, start at
> [`weekly-plan.html`](weekly-plan.html) (the course front door: week-by-week schedule) —
> for orientation read [`COURSE.md`](../COURSE.md), and read `concepts/` — every concept
> used in the roadmap is explained in plain English there. This folder is the course's *project
> and syllabus*; `concepts/` is the *teaching layer*.

This repo is **both**:
1. Your **self-learning course** (documented journey, step-by-step)
2. Your **Hiver submission repo** (runnable pipeline + eval + report)

## The Three Pieces (analyzed)

**1. Your AgenticAI course** (`../40_day_of_agentic_ai/`):
- Done: Python basics → data structures → LLM terminology (`details.md`) → prompt engineering (9 techniques: zero/few-shot, CoT, ReAct, ToT, self-consistency + CRISP/RICE frameworks via `groq_client.py`) → tool calling (`tool_calling.py` with LangChain `@tool` + `bind_tools` on Groq `openai/gpt-oss-120b`)
- Stack: Groq + LangChain + LangGraph (installed, not yet used)
- Missing for Hiver: agents/graphs, memory, RAG/grounding, eval/LLM-as-judge, guardrails/routing, tracing
- Module 6 (LangGraph) is a planned gap in the fork; the missing lesson is taught locally in
  `agent/langgraph-primer.md` — read it at the start of Phase 3

**2. Your Lakehouse roadmap** (`lakehouse/`):
- Week 1 DONE + working: RustFS (S3) + Spark + Iceberg REST via podman-compose, medallion `bronze_silver_gold.py` on synthetic trades
- Week 2-5 planned but empty (README-only): W2 Parquet/Iceberg/time-travel → W3 streaming/partitioning/MERGE → W4 Airflow/Trino/maintenance → W5 DQ/governance/lineage
- Gap: never used on *real messy data* yet

**3. Hiver problem** (`problem_statement.md`):
- Pick 1 brand → **Classify** (your intents) + **Draft grounded reply** + **Route** (auto vs escalate with reason)
- Prove trust: 150-250 golden labels, eval harness (metrics + LLM-judge + human agreement), baselines (trivial + simple), failure analysis, "what's misleading", decision log
- Repro <15 min, subsample encouraged

**The insight:** Hiver *is* the missing Week 2-5 project + the missing AgenticAI modules 6-12. Twitter data forces you to do Bronze→Silver→Gold for real. The agent forces you to go beyond prompting into RAG + eval.

## How This Course Works

Follow `ROADMAP.md` in order. Each phase gives you:
- `concepts/` — what you learn (agentic + lakehouse), linked by number
- `hiver/lakehouse/`, `agent/`, `eval/`, `report/` — what you ship
- the phase's exit checkboxes — how you verify (the definition of done)
- `journey/` — what you write (your dated learning log — this *is* the course content)

Build scaffolding already exists: `pyproject.toml` (pinned deps) and `scripts/` (one-command
entrypoints). The <15-minute repro rule is enforced through `./scripts/repro.sh`, not prose.
Run `./scripts/help.sh` to see every command.

Do not skip the journal. That *is* the GitHub course.

```
hiver/
├── README.md               ← you are here
├── ROADMAP.md              ← full 7-phase plan (owns build checkboxes)
├── problem_statement.md    ← original brief
├── pyproject.toml          ← pinned dependencies (uv)
├── scripts/                ← setup / up / check / pipeline / eval / repro
├── .env.example            ← GROQ_API_KEY + local lakehouse settings
├── journey/                ← your dated learning logs
│   ├── 00-start-here.md
│   ├── 01-problem-framing.md       ← STEP 1 (start here)
│   ├── decisions.md                ← running 10-15 decision log
│   └── learning-log.md             ← assistant self-improvement log (corrections go here)
├── lakehouse/              ← Bronze→Silver→Gold for Twitter data
├── agent/                  ← classify / draft / route agent (+ langgraph-primer.md)
├── eval/                   ← golden set + harness + judge
└── report/                 ← final 6-page report
```

## Start Now

1. Read `ROADMAP.md`
2. Complete Phase 0 (both tracks) and fill `journey/00-start-here.md` — it gates Phase 1.
3. Then open `journey/01-problem-framing.md` — that's Step 1. Complete it before writing any
   pipeline code.
4. Work step-by-step. Ask your AI assistant for the next step only when the checklist is green.

## Rules for this repo (from Hiver, enforced on yourself)

- Reproducible in <15 min — keep `README` run instructions current every step
- Cite what you borrowed
- Subsample: never process 3M rows locally. Target: 1 brand, ~20-50k tweets max, golden 150-250.
- Every headline number gets a "what's misleading" note.
