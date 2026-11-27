# Integrated Roadmap: Agentic AI + Lakehouse via Hiver

Total: 7 phases, ~60–70 focused hours (~1–2 h/day for 10 weeks). Each phase = AgenticAI concept + Lakehouse concept + Hiver deliverable.
Do them in order. Checkboxes are your definition-of-done.
Corrections and preferences go in `journey/learning-log.md` — the assistant reads it first each session and appends new lessons the same turn they surface.

**Status ownership:** this file owns the build checkboxes. `PROGRESS.md` mirrors them;
`COURSE.md` and `weekly-plan.html` carry no status. If they disagree, this file wins.

**Pacing:** phase headers give **hours**, not "days" — the weekly plan maps those hours onto
calendar weeks. A "day" was ambiguous at 1 h/day vs 8 h/day; hours are not.

> **Every concept used below is explained — for beginners — in `/concepts/`** (numbered in the
> order you meet them). Each phase links the concept numbers you should read before building.

## Architecture

### Diagram A — Numbered flow (boxed by phase)

```mermaid
flowchart TB
    subgraph P0["P0 Orientation"]
        B0["two parallel tracks:<br/>0A tool-calling agent + 0B medallion"]
    end
    subgraph P1["P1 Framing"]
        F["1 brand + intents + GOOD"]
    end
    subgraph P2["P2 Lakehouse"]
        B["bronze: raw subset"] --> S["silver: clean threads"] --> G["gold: threads + eval_pool"]
    end
    subgraph P3["P3 Agent"]
        A["2 baselines + Agent v0<br/>classify → retrieve → draft/route"]
    end
    subgraph P4["P4 Eval"]
        H["golden 150-250 + metrics/judge"]
    end
    subgraph P5["P5 Harden"]
        HD["streaming + DAG + guardrails"]
    end
    subgraph P6["P6 Report"]
        R["report.md: 6 sections"]
    end

    SRC["twcs.csv ~3M"] -->|"1. sample"| F
    F -->|"2. ingest"| B
    G -->|"3. RAG"| A
    G -->|"4. label"| H
    A -->|"5. score"| H
    H -->|"6. write"| R
    HD -.-> G
    HD -.-> A
```

### Diagram B — System view (no phases)

```mermaid
flowchart LR
    subgraph ST["Store"]
        B2["bronze"] --> S2["silver"] --> G2["gold"]
    end
    subgraph AG["Agent"]
        P["classify → retrieve → draft/route"] -.- LLM["Groq LLM"]
    end
    subgraph EV["Eval"]
        GL["golden"] --> SC["metrics + judge"]
    end

    CSV["twcs.csv"] --> B2
    SPARK["Spark + Iceberg + Trino"] -.- ST
    G2 --> P
    G2 --> GL
    P -->|"intent, reply, route"| SC
    SC --> REP2["report.md"]
```

A = build order (follow 1–6). B = running system (left → right).

---

## Phase 0 — Orientation + two parallel foundation tracks (exit items NOT yet done)

Phase 0 is **two tracks run in parallel, not a sequence**: finish the first small artifact in
each, then move into the integrated build. Deepen each subject later, only when the project
demands it (T-shaped: shallow in both, deep where needed).

### Phase 0A — Agentic AI foundations
- Python basics, LLM params (temp/top-k/top-p), 9 prompting techniques, basic tool calling
- **Use:** `40_day_of_agentic_ai/` modules 0–5 · concepts [`01`](../concepts/01-what-is-an-llm.md) → [`08`](../concepts/08-tool-calling.md)
- [ ] Re-run `tool_calling.py`, explain `bind_tools` flow in your own words in `journey/00-start-here.md`

### Phase 0B — Lakehouse foundations
- Week 1 medallion on synthetic trades; RustFS+Spark+Iceberg up
- **Use:** `lakehouse/week-1/` · concepts [`09`](../concepts/09-medallion-architecture.md) → [`11`](../concepts/11-parquet-and-iceberg.md) · infra `26` (containers) written when this phase starts
- [ ] Re-run Week 1 pipeline, screenshot RustFS buckets

### Phase 0 exit — connect the two tracks
- [ ] Fill `journey/00-start-here.md`: explain temp 0 vs 1.0 AND Bronze vs Gold — and how the
      tool-calling agent would retrieve from a Gold table. This gates Phase 1. Do not start
      framing until the checkboxes above are all green.

## Phase 1 — Problem Framing (≈ 4–6 h) ← START HERE
**AgenticAI:** intent taxonomy design, task decomposition (classify/draft/route as 3 sub-tasks), what "good" means
**Lakehouse:** data profiling at scale — sampling strategy, no full ingest yet
**Hiver:** §4.1 problem framing + what you chose NOT to build
**Concepts first:** [`15`](../concepts/15-baseline-thinking.md), [`16`](../concepts/16-golden-set-and-sampling.md), **17 (planned — precision/recall/F1)**
> 17 moved here from Phase 4: you cannot set "escalation recall ≥ Y" without knowing what recall is.
- Pick 1 brand (suggestion: AmericanAir, AppleSupport, or AmazonHelp — high volume, clear intents)
- Download Kaggle `thoughtvector/customer-support-on-twitter` (twcs.csv ~3M rows), profile with pandas on 1% sample only
- Define v0 intent set (6-9 intents, e.g. flight_delay, baggage, refund, booking_change, rude_service, praise, other)
- Write `journey/01-problem-framing.md`
- [ ] Brand chosen + why; v0 intents listed; out-of-scope list; "good = ?" definition

## Phase 2 — Lakehouse Ingest: Twitter Bronze→Silver→Gold (≈ 10–15 h)
**AgenticAI:** (supporting) data prep for LLM — thread reconstruction, cleaning for prompts
**Lakehouse:** Weeks 2-3 in practice: Parquet, Iceberg tables, partitioning, MERGE/dedup
**Hiver:** runnable pipeline foundation (§3.1)
**Concepts first:** [`09`](../concepts/09-medallion-architecture.md) → [`11`](../concepts/11-parquet-and-iceberg.md), [`16`](../concepts/16-golden-set-and-sampling.md), **31 (planned — thread reconstruction)** · infra `27`–`28` (object store, Spark vs pandas) written when this phase starts
- `lakehouse/` structure:
  - `bronze/` = raw twcs.csv subset (1 brand, immutable, partitioned by `created_at` date)
  - `silver/` = cleaned + thread-reconstructed (join `tweet_id`↔`response_tweet_id`/`in_response_to_tweet_id`), deduped, language-filtered
    - Expect heavy loss here: many inbound tweets have no reply chain (`response_tweet_id` empty) — reconstruct threads FIRST, keep rows as single-tweet threads if that's all the data has, and make "% dropped + why" the centerpiece of `journey/02-lakehouse-ingest.md`.
  - `gold/` = `threads`, `intent_candidates` (weak labels via keywords), `eval_pool` (stratified sample source)
    - Export `eval_pool` (200–300 rows) AS SOON as Silver stabilizes — do NOT wait for Phase 4. Golden labelling runs in parallel with Phase 3; labelling is the long pole.
    - **Labelling cadence (fixed):** start in Week 3 and label **~40 rows/week through Week 7** (~3 min/row). Do not leave all 150–250 labels to Week 6 — that was the old plan's contradiction.
    - **Holdout rule (blocks eval leakage):** the exact `tweet_id`s in `eval_pool`/`golden.csv` are EXCLUDED from the agent's retrieval index. Retrieval over a golden example's own thread makes RAG trivial and inflates reply scores. Enforce in `agent/graph.py` + `tools.py`, record in `journey/decisions.md`.
- Reuse `bronze_silver_gold.py` pattern, swap trades → tweets. Use Iceberg tables (not just Parquet) — this completes your Week 2.
- [ ] 1-brand subset in `s3a://bronze/tweets/`; silver thread table queryable; gold eval_pool exported as CSV (200-300 rows)
- [ ] Document in `journey/02-lakehouse-ingest.md`: row counts bronze→silver→gold, % dropped + why, partition choice

## Phase 3 — Agent v0: Baselines + Simple Agent (≈ 10–12 h)
**AgenticAI:** LangGraph agent with 3 nodes (classify → retrieve → draft+route), few-shot + RAG grounding
**Lakehouse:** Gold tables as retrieval source (brand's historic resolutions)
**Hiver:** §4.2 baselines (trivial + simple) — required
**Concepts first:** [`07`](../concepts/07-agent-loop.md), [`12`](../concepts/12-rag.md) → [`16`](../concepts/16-golden-set-and-sampling.md), **33 (planned — cost & latency)** · infra `29`–`30` are optional/Phase 5, not prerequisites
> **LangGraph:** the fork's module 6 does not exist. Read the local primer
> [`agent/langgraph-primer.md`](agent/langgraph-primer.md) before writing the graph.
> **Retrieval:** v0 is **lexical BM25/TF-IDF over Gold threads** — deterministic, no model
> download, keeps repro under 15 min. Embeddings (concept 29) are an optional Phase 5 upgrade.
> This is decision #9 in `journey/decisions.md`.
- Baseline A (trivial): keyword/regex classifier + template reply + always-escalate router
- Baseline B (simple): zero-shot Groq classifier + prompt-only drafter (no retrieval)
- Agent v0: LangGraph, tools = `search_historic_resolutions(thread)` (lexical BM25 over Gold, with `eval_pool` IDs held out — never over a golden example's own thread), `escalate(reason)`; prompts reuse your `4.prompt_engineering` techniques (start: few-shot + instruction-based, temp 0)
- **Grounding caveat (twcs.csv is ~2017):** retrieved historic resolutions are a *pattern* the brand followed then, not necessarily correct today. Groundedness = "follows the brand's documented historical pattern", never "is correct policy now". This goes in the framing doc and the judge rubric.
- [ ] All 3 run on eval_pool; accuracy + cost/latency logged
- [ ] `journey/03-agent-v0.md`: prompts pasted, 5 errors pasted, what RAG fixed vs didn't

## Phase 4 — Golden Set + Eval Harness (≈ 10–15 h, the hard part)
**AgenticAI:** LLM-as-judge rubric, human agreement, failure taxonomy
**Lakehouse:** Week 5 in practice: DQ checks, lineage (which silver version → which golden label → which score)
**Hiver:** §3.2 + §3.3 (150-250 labels, metrics + judge + agreement proof)
**Concepts first:** [`14`](../concepts/14-data-leakage.md), [`16`](../concepts/16-golden-set-and-sampling.md), **18–20 (planned — judge, BLEU/ROUGE, κ)**, **32 (planned — class imbalance & macro-F1)**
- Finish hand-labelling to 150-250 from `gold/eval_pool` (stratified by v0 intent + confidence): columns `text, true_intent, good_reply_traits, should_escalate, notes`. The set started in Week 3 at ~40 rows/week; this phase is the final push, not the start.
- Metrics: intent accuracy/F1, escalation precision/recall, reply: BLEU/ROUGE (auto) + 1-5 judge rubric (groundedness, tone-match, actionability, no-hallucination), and RETRIEVAL: context hit-rate / recall@k — did the right supporting thread actually get retrieved? A RAG failure at retrieval otherwise only shows up indirectly in reply scores.
- Judge model: use a DIFFERENT model (or at least a different prompt + temperature) than the drafter — a judge that shares the drafter's model biases agreement up. State the judge model in `eval/judge.py` and report κ honestly.
- Judge agreement: you re-score 30-50 judge outputs, report Cohen's κ or % agreement
- **Label stability:** re-label 30 golden rows blind, two weeks apart; report self-agreement. A golden set you cannot reproduce is not ground truth.
- [ ] `eval/golden.csv` (150+ rows) + `eval/run.py` reproduces headline numbers in <15 min
- [ ] `journey/04-evaluation.md` + mandatory "what's misleading about my headline number" draft

## Phase 5 — Harden: Streaming, Orchestration, Governance (≈ 12–18 h, optional for submission, required for mastery)
**AgenticAI:** memory (thread state), guardrails (PII, tone, refusal), tracing, cost control
**Lakehouse:** Weeks 3-4: Structured Streaming file-source backlog, Airflow DAG (ingest→silver→gold→eval), Trino queries, compaction/snapshot expiry
**Concepts first:** `21–25` (written when this phase starts); `29` (embeddings) is the optional retrieval upgrade
- Add: confidence-threshold router, PII redaction pre-LLM, LangSmith/trace log in Silver
- Airflow DAG (or `./scripts/pipeline.sh` if Airflow too heavy) + Trino ad-hoc queries over Iceberg
- **Why this is here (honesty in `journey/05-harden.md`):** streaming a *static* twcs.csv is a simulated backlog — it ticks the lakehouse Week-3 checkbox but adds no real insight. State that explicitly in the log; the point is the mechanism (file-source → compact → snapshot expiry), not the data flow.
- [ ] `journey/05-harden.md`: before/after failure examples, DAG screenshot, Trino query results

## Phase 6 — Report + Course Publish (≈ 4–6 h)
**AgenticAI + Lakehouse:** synthesis, decision log, next-week plan
**Hiver:** §3.4 report (6 pages) + submission to anurag@hiverhq.com
- `report/report.md`: framing, results vs 2 baselines, top-5 failures with real examples, misleading-number section, next week, 10-15 decisions
- Polish `README.md` run instructions and verify `./scripts/repro.sh` from a clean clone (<15 min), push to GitHub public
- [ ] Report complete; repo runnable from clean clone; submission sent
- [ ] Final `journey/06-retro.md`: what you'd teach differently — this closes your self-learning course

---

## Concept Map (where each course topic lands)

| Your course topic | Where Hiver forces you to use it |
|---|---|
| Prompting (few-shot, CoT, ReAct) | Phase 3 classifier/drafter prompts |
| Tool calling (`bind_tools`) | Phase 3 `search_historic_resolutions` tool |
| LangGraph (module 6 gap) | Phase 3 agent graph; primer in `hiver/agent/langgraph-primer.md` |
| Memory, RAG, eval, guardrails | Phases 3-5 (entire agent) |
| Bronze/Silver/Gold, Iceberg, Parquet | Phase 2 (real tweets, not synthetic trades) |
| Streaming, partitioning, MERGE | Phases 2 + 5 |
| Airflow, Trino, compaction | Phase 5 |
| DQ, lineage, governance | Phase 4 (golden provenance) |

## Pacing suggestion
- **Fast track (submission first):** Phase 0 → 1 → 2 → 3 → 4 → 6, skip 5. ~3–4 weeks at
  1–2 h/day (~45 h). The weekly plan maps this to weeks 1–7 and 10.
- **Full mastery (recommended):** all 7 phases, ~60–70 h. The weekly plan maps this to
  10 calendar weeks at ~1 h/day.
- Hours in the phase headers are the single source of truth; the weekly plan is a calendar
  view of the same numbers.
