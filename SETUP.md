# Setup

This course has **two independent tracks** — get each one running before its phases start.

| Track | Where | What you need | Optional |
|---|---|---|---|
| Agentic AI course | [separate fork](https://github.com/naguraghu99/40_day_of_agentic_ai) | Python 3.10+ · a free Groq API key | Ollama (local models) |
| Lakehouse course | `lakehouse/` | Podman (or Docker) + `podman-compose` | AWS CLI (host, for `s3 ls`) |

Both together need roughly **4 GB of free RAM** and ~2 GB of disk for the lakehouse containers.

There is no GPU requirement — every LLM call in this repo goes to Groq's free tier, and the lakehouse runs locally in user-space containers.

---

## Track A — Agentic AI course (Python + one free API key)

### 1. Python version

The pinned dependency set (`40_day_of_agentic_ai/requirements.txt`) requires **Python 3.10+**. Python 3.11 / 3.12 is what it is tested with.

Check your version:

```bash
python3 --version   # needs to report 3.10 or higher
```

### 2. Create a virtual environment

We use **uv** (the Rust-based, drop-in replacement for pip/venv) for environment and dependency management.

Install uv once (official standalone installer — no sudo):

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
# ensure ~/.local/bin (or the printed path) is on your PATH, then:
uv --version
```

If you have not already cloned the separate course fork, clone it beside this repository. Then
create the environment and install the pinned set (exact match to `requirements.txt`):

```bash
git clone https://github.com/naguraghu99/40_day_of_agentic_ai.git ../40_day_of_agentic_ai
cd ../40_day_of_agentic_ai
uv venv .venv
source .venv/bin/activate           # Linux/macOS
# .venv\Scripts\activate            # Windows (PowerShell)
uv pip sync requirements.txt
```

The requirements include Groq, LangChain, LangGraph, ChromaDB (for RAG), FastAPI/uvicorn (for the async module) and ruff. `uv pip sync` installs the whole set exactly as pinned — fast, reproducible, and it uninstalls anything extra. (The nearest pip equivalent, `pip install -r requirements.txt`, still works but resolves slowly.)

Two modules need one extra step beyond the pinned set:

```bash
uv pip install langchain-huggingface sentence-transformers   # 10.memory_management/6.semantic_memory.py only
```

That script downloads `all-MiniLM-L6-v2` (~90 MB) on first run; everything else in modules 10 and 11
runs on the pinned set. Module 11's MCP scripts need the venv **activated** (they launch
`python mcp_server.py` as a subprocess and look it up on `PATH`).

### 3. API keys — what is required vs optional

| Variable | Required? | Used by | Where to get it |
|---|---|---|---|
| `GROQ_API_KEY` | **Yes** for LLM modules (4, 5, 7, 8, 10, 11) | the Groq client + LangChain Groq | Free at https://console.groq.com/keys |
| `GEMINI_API_KEY` | No — nothing in the course calls it yet | reserved | https://aistudio.google.com/apikey |
| `META_*` / Llama keys | No — reserved for future modules | reserved | — |

The reader also supports **Ollama** (`langchain-ollama` is in the pinned deps) if you want fully local, key-free models — but all course examples target Groq.

### 4. Configure a module

Each LLM module ships an `.env.example`. Copy it and fill in your key:

```bash
# from 40_day_of_agentic_ai/4.prompt_engineering/
cp .env.example .env
# edit .env →  GROQ_API_KEY="gsk_..."
```

The example modules (e.g. `groq_client.py`, `tool_calling.py`) read the key via `python-dotenv` (`load_dotenv()`), so run them **from that module's directory**.

```bash
cd 4.prompt_engineering && python groq_client.py
cd 5.tool_calling        && python tool_calling.py
cd 7.simple_rag          && python simple_rag.py
cd 10.memory_management   && python 1.buffer_memory.py
cd 11.tools-custom        && python 4_database_tools.py
```

**Never commit a `.env` or the raw key files.** See [Secrets, data, and credentials](#secrets-data-and-credentials).

---

## Track B — Lakehouse course (containers on your laptop)

### 1. Install Podman (or Docker)

Podman is the tested path (rootless, daemon-free):

```bash
sudo apt update && sudo apt install -y podman podman-compose   # Debian/Ubuntu
# podman + podman-compose on Fedora, or Docker Desktop + docker compose elsewhere
```

Docker works too — the compose file is Docker-compatible; replace `podman-compose` with `docker compose` in every command below.

> **Rootless note:** if `podman-compose up` complains about binding ports, run with `sudo` or configure rootless podman networking.

### 2. Start the stack

```bash
cd lakehouse
podman-compose up -d          # first run downloads images + hadoop-aws jars — allow a few minutes
podman-compose ps             # wait until spark shows healthy/up
```

| Service | Purpose | URL |
|---|---|---|
| RustFS | S3-compatible object storage ("the lake") | http://localhost:9001 (console) |
| Spark + Jupyter | PySpark compute | http://localhost:8888 · Spark UI http://localhost:4040 |
| Iceberg REST | table metadata catalog (JSON API, no UI) | http://localhost:8181/v1/config |
| RustFS S3 API | endpoint your scripts use | http://localhost:9000 (admin / password) |

`rustfs-init` auto-creates five buckets on startup: `raw`, `bronze`, `silver`, `gold`, `warehouse`.

### 3. Run Week 1

```bash
podman-compose exec spark python /home/week-1/bronze_silver_gold.py
```

Then watch bronze → silver → gold Parquet appear in the RustFS console, or from the host:

```bash
aws --endpoint-url http://localhost:9000 s3 ls --recursive s3://bronze/  # per-command; see week-1/README.md for the full watch loop
```

The detailed week-1 walkthrough (how the containers talk to each other, driver–executor, reset options) is in `lakehouse/week-1/README.md`.

### 4. Stop / clean up

```bash
podman-compose down      # stop, keep data (volumes survive)
podman-compose down -v   # stop AND wipe all buckets / Parquet — full reset
```

Two one-shot containers (`rustfs-perms`, `rustfs-init`) exit `0` on startup — that is normal, not a crash (details in `lakehouse/week-1/README.md`).

---

## Track C — the Hiver build (agent + eval)

The build has its own pinned environment and one-command entrypoints, so the 15-minute rule is
enforced by tooling rather than prose. You need `uv` (Track A); the scripts are bash, so use
Linux/macOS or WSL on Windows.

```bash
cd hiver
cp .env.example .env        # fill in GROQ_API_KEY
./scripts/setup.sh          # uv sync → .venv from pyproject.toml
./scripts/check.sh          # ruff + byte-compile (same checks as CI)
./scripts/up.sh             # start the lakehouse stack from ../lakehouse
./scripts/data.sh           # prints how to fetch twcs.csv (never committed)
./scripts/help.sh           # list every script
```

Phase-specific commands (`./scripts/pipeline.sh`, `./scripts/eval.sh`, `./scripts/repro.sh`)
are stubs until the phase that creates their scripts — they fail loudly with a "not built yet"
message rather than pretending to run.

---

## Secrets, data, and credentials

**Never commit these** (the `.gitignore` already excludes them — keep it that way):

- `api_gemini`, `api_key_groq`, `api_meta` — raw key files at the repo root
- `.env` files (templates `.env.example` are committed and safe)
- `*.key`, `*.pem`
- Notebook checkpoints (`.ipynb_checkpoints/`)

A CI check in `.github/workflows/validate.yml` guards the repo against accidentally tracking keys or the raw key files.

**The Hiver dataset** (`phases 1–5`) is **not** in this repo and must be downloaded manually:

- Source: Kaggle — `thoughtvector/customer-support-on-twitter` (`twcs.csv`, ~3M rows, Twitter support conversations).
- Download it yourself, keep it **outside** the repo, and work from a 1% subsample only (Phase 1).
- It is historical (~2017) and cannot be redistributed from this repo, so a fresh clone will not contain it.

**The 15-minute rule:** this course is built so a clean clone plus the steps above reproduces every headline number in under 15 minutes. If a step here takes longer, that is a bug — log it in `hiver/journey/learning-log.md`.