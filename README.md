# Agents and Lakehouses

A hands-on learning repository for building an AI support agent on top of a data lakehouse
pipeline — taught as a public, learn-by-building course.

This project combines:

- an **Agentic AI** learning path (a [separate 40-day fork](https://github.com/naguraghu99/40_day_of_agentic_ai)),
- a **lakehouse / data engineering** learning path (`lakehouse/`),
- one real end-to-end problem — the OpenHiver support-agent take-home (`hiver/`).

The repository is organized as a course and a build, with plain-English concept explainers
alongside the code and project artifacts.

## What is in this repo?

- `COURSE.md` — orientation: why, the rules, and how the course works
- `hiver/` — the applied project *and* the course syllabus
  - `weekly-plan.html` — the course front door (week-by-week schedule)
  - `ROADMAP.md` — the 7-phase build plan (the syllabus the schedule follows)
  - `journey/` — dated learning journals (the evidence trail)
  - `lakehouse/ agent/ eval/ report/` — the build itself
- `lakehouse/` — the five-week lakehouse course (week 1 standalone; weeks 2–5 land inside the build)
- `concepts/` — short, beginner-friendly explanations of every concept used in the project
- `resources/` — extra curricula and trackers that sit beside the main path
- `SETUP.md` — Python, Groq key, and the local container stack
- `PROGRESS.md` — the single status ledger

## Learning goals

The main goal is to learn how to:

- reason about LLMs and agent behavior
- build tool-using AI workflows
- clean and structure messy real-world data
- design a lakehouse pipeline for customer conversation data
- retrieve grounded context for AI responses
- evaluate agent performance and trustworthiness
- route requests between automation and human escalation

## Project flavor

This repo focuses on a realistic support-agent workflow:

1. classify customer intent from support conversations
2. retrieve historical resolutions grounded in past cases
3. draft a useful response
4. decide whether to auto-reply or escalate to a human
5. measure success with evals, baselines, and honest failure analysis

## Repository structure

```text
.
├── COURSE.md                  ← orientation + learning path
├── SETUP.md                   ← environment setup (both tracks)
├── PROGRESS.md                ← status ledger (mirrors the owners)
├── concepts/                  ← teaching layer, 01–30+ explainers
├── lakehouse/                 ← lakehouse course (weeks 1–5)
├── hiver/                     ← the build = the course project
│   ├── weekly-plan.html       ← course front door (10-week schedule)
│   ├── ROADMAP.md             ← 7-phase build plan (owns build checkboxes)
│   ├── journey/               ← learning journals + decision log
│   ├── lakehouse/             ← Bronze → Silver → Gold
│   ├── agent/                 ← classify → retrieve → draft/route
│   ├── eval/                  ← golden set + harness + judge
│   └── report/                ← final report
├── resources/                 ← extra curricula / trackers
└── .github/                   ← structure + syntax CI
```

## Start here

1. Read `COURSE.md` for the overall course story and rules.
2. Set up your machine with `SETUP.md`.
3. Open `hiver/weekly-plan.html` — the week-by-week front door.
4. Read `hiver/ROADMAP.md` — the build syllabus the schedule follows.
5. Start with Phase 0 (both tracks), then Phase 1.

## Recommended path

1. Begin with the basics in the Agentic AI curriculum and `concepts/01`–`08`.
2. Learn the lakehouse stack in `lakehouse/week-1` and `concepts/09`–`11`.
3. Work through the project phases in `hiver/ROADMAP.md`.
4. Use the concept files as reference while building.
5. Track status in `PROGRESS.md` (which mirrors the owning files).

## Notes

This repository is intentionally structured as a learning-by-building project. It is designed
to help you understand both the theory and the practical implementation behind AI agents and
lakehouse-style data pipelines.

## License

No explicit license file is present in the repository root. If you plan to reuse or distribute
materials, confirm whether a project license is intended before doing so.
