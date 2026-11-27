# 26 — Containers for local data infra (podman, RustFS)

> Status: done · Phase: 0 · Prereqs: none

**One-liner:** A container is a packaged, isolated process with its own filesystem — so you can
run a database, an object store, and Spark on your laptop without installing any of them
system-wide, and delete them all with one command.

## What it is

A **container** is an image (a frozen filesystem + a start command) run as a normal process on
your machine. It sees its own filesystem, its own network address, and only the ports you
publish. Three ideas cover 95% of what this course uses:

| Idea | What it means here |
|---|---|
| **Image** | The recipe: `rustfs/rustfs`, `apache/iceberg-rest-fixture`, `jupyter/pyspark-notebook` |
| **Volume** | A named disk that survives container restarts — `rustfs-data` holds your Bronze/Silver/Gold |
| **Port publish** | `9000:9000` exposes the container's port 9000 on your laptop |

**`podman-compose`** reads `lakehouse/docker-compose.yml` and starts several containers as one
stack, in dependency order. `podman` is a daemonless, rootless alternative to Docker; the
compose file is the same format.

## Why it matters for this course

- `lakehouse/week-1` is **only runnable** because the stack is containerized: RustFS (the S3
  object store), `iceberg-rest` (the table catalog), and Spark (the compute) come up with
  `podman-compose up -d`.
- The <15-minute repro rule depends on it: a reader clones the repo, runs one compose command,
  and has the same stack you had — no "install Spark 3.5 and set these 12 env vars" paragraph.
- It keeps the course disposable: `podman-compose down -v` wipes the volumes, so a broken
  experiment never poisons the next one.

## Mental model

Shipping containers. The goods inside are your data and code; the steel box is the container.
The box is standardized, so the same box rides a truck, a train, or a ship — your image runs on
your laptop, a CI runner, or a server unchanged. The **volume** is the warehouse you keep the
box in between journeys; the **published port** is the loading dock door the outside world is
allowed to use.

## The commands you actually need

```bash
cd lakehouse/
podman-compose up -d          # start the stack in the background
podman-compose ps             # what is running?
podman-compose logs -f spark  # follow one service's logs
podman-compose exec spark bash # shell inside the Spark container
podman-compose down           # stop, keep volumes
podman-compose down -v        # stop AND wipe data — the clean-slate reset
```

## Where you'll use it

- `lakehouse/docker-compose.yml` — the whole stack definition (RustFS, Iceberg REST, Spark).
- `lakehouse/week-1/README.md` — install, run, and cleanup walkthrough.
- `hiver/ROADMAP.md` Phase 0B — the exit item is "re-run week 1, screenshot the RustFS buckets".
- `hiver/scripts/` — `./scripts/up.sh` / `./scripts/down.sh` wrap these commands for the build.

## Common mistakes (from week 1, recorded not hypothetical)

- **`Exited (0)` is not a failure.** `rustfs-perms` and `rustfs-init` are one-shot setup
  containers; they are *supposed* to exit 0. Check `rustfs` and `iceberg-rest` instead.
- **Rootless podman and low ports.** Binding ports <1024 needs extra setup; the stack uses
  9000/9001/8181/8888 to avoid it.
- **`down` vs `down -v`.** `down` keeps your data; `down -v` deletes the volumes. Know which one
  you typed before you blame the pipeline.
- **Editing data inside a container.** Volumes are the state; containers are disposable. Fix the
  pipeline, not the container's filesystem.

## Check yourself

1. What is the difference between an image, a container, and a volume — and which one holds your
   Bronze data after `podman-compose down`?
2. Why does a one-shot container exiting with code 0 not mean the stack failed?
3. Which command gives you a clean slate, and why is that useful before a repro test?
