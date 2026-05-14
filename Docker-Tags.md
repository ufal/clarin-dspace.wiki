# Overview

All Docker images are published to [Docker Hub](https://hub.docker.com/u/ufal) under the `ufal` organisation.
The CI pipeline is defined in two repositories:
- **Backend images** — [`ufal/clarin-dspace`](https://github.com/ufal/clarin-dspace/blob/clarin-v7/.github/workflows/docker.yml), using [`reusable-docker-build.yml`](https://github.com/ufal/clarin-dspace/blob/clarin-v7/.github/workflows/reusable-docker-build.yml)
- **Frontend images** — [`ufal/dspace-angular`](https://github.com/ufal/dspace-angular/blob/clarin-v7/.github/workflows/docker.yml), also using the same reusable workflow from `clarin-dspace`

---

# Published images

## Backend (`ufal/clarin-dspace`)

| Image | Dockerfile | Tag suffix | Purpose |
|-------|-----------|------------|---------|
| `ufal/dspace` | `Dockerfile` | *(none)* | Production backend |
| `ufal/dspace` | `Dockerfile.test` | `-test` | Backend with test/debug tooling |
| `ufal/dspace-cli` | `Dockerfile.cli` | *(none)* | CLI tool for batch/cron operations |
| `ufal/dspace-solr` | `dspace-solr/Dockerfile` | *(none)* | Solr with DSpace cores pre-loaded |
| `ufal/dspace-postgres-pgcrypto` | `dspace-postgres-pgcrypto/` | *(none)* | Postgres with pgcrypto extension |
| `ufal/dspace-postgres-pgcrypto` | `dspace-postgres-pgcrypto-curl/` | `-loadsql` | Postgres with pgcrypto + SQL loader |

## Frontend (`ufal/dspace-angular`)

| Image | Dockerfile | Tag suffix | Purpose |
|-------|-----------|------------|---------|
| `ufal/dspace-angular` | `Dockerfile.dist` | *(none)* | Production frontend (smaller, pre-built) |
| `ufal/dspace-angular` | `Dockerfile` | `-dev` | Development frontend (includes dev server) |

---

# How tags are built — two-step process

Release tags (e.g. `2026.1.1`) are **not** built from scratch on tag push. Instead the pipeline has two separate steps:

## Step 1 — Branch build (`docker.yml`)

Triggered on every push to `clarin-v7` or `customer/*`. Builds **all** images listed above and pushes them with:
- The **commit SHA** as a tag (always)
- The **branch-derived tag** (`dspace-7_x` for `clarin-v7`, or the branch name for other branches)

Suffix variants (`-dev`, `-test`, `-loadsql`) are applied to both the SHA tag and the branch tag.

Example tags produced by a push to `clarin-v7` at commit `abc1234`:

```
ufal/dspace:dspace-7_x
ufal/dspace:abc1234
ufal/dspace:dspace-7_x-test
ufal/dspace:abc1234-test
ufal/dspace-cli:dspace-7_x
ufal/dspace-cli:abc1234
ufal/dspace-solr:dspace-7_x
ufal/dspace-postgres-pgcrypto:dspace-7_x
ufal/dspace-postgres-pgcrypto:dspace-7_x-loadsql
ufal/dspace-angular:dspace-7_x       <- Dockerfile.dist (prod)
ufal/dspace-angular:abc1234          <- Dockerfile.dist (prod)
ufal/dspace-angular:dspace-7_x-dev  <- Dockerfile (dev server)
ufal/dspace-angular:abc1234-dev      <- Dockerfile (dev server)
```

## Step 2 — Release retag (`tag-release.yml`)

Triggered when a **Git tag is pushed** (e.g. `2026.1.1`). Does **not** rebuild images. Instead, it pulls the
existing `<sha>`-tagged images built in Step 1 and adds the version tag.

**Critical:** only the **base images** (no suffix variants) are retagged:

| Retagged | Not retagged |
|----------|-------------|
| `ufal/dspace:<sha>` → `ufal/dspace:2026.1.1` | `ufal/dspace:<sha>-test` — **no** `2026.1.1-test` exists |
| `ufal/dspace-cli:<sha>` → `ufal/dspace-cli:2026.1.1` | |
| `ufal/dspace-solr:<sha>` → `ufal/dspace-solr:2026.1.1` | |
| `ufal/dspace-postgres-pgcrypto:<sha>` → `ufal/dspace-postgres-pgcrypto:2026.1.1` | `...-loadsql` — **no** `2026.1.1-loadsql` exists |
| `ufal/dspace-angular:<sha>` → `ufal/dspace-angular:2026.1.1` | `...<sha>-dev` — **no** `2026.1.1-dev` exists |

> **`latest` is intentionally never set** by any workflow.

---

# Triggers

| Event | Workflow | What happens |
|-------|----------|-------------|
| Push to `clarin-v7` | `docker.yml` | Builds & pushes all images with `dspace-7_x` + SHA tags |
| Push to `customer/*` | `docker.yml` | Builds & pushes all images with branch-name + SHA tags |
| Pull request | `docker.yml` | Build only, **no push** (sanity check) |
| Manual (`workflow_dispatch`) | `docker.yml` | Same as branch push |
| Git tag push (e.g. `2026.1.1`) | `tag-release.yml` | Retags existing SHA images with the version name (no rebuild) |

---

# Tag reference by scenario

## Rolling development (`clarin-v7` branch)

Every commit to `clarin-v7` updates these rolling tags (and also adds a new unique SHA tag):

```
ufal/dspace:dspace-7_x
ufal/dspace:dspace-7_x-test
ufal/dspace-cli:dspace-7_x
ufal/dspace-solr:dspace-7_x
ufal/dspace-postgres-pgcrypto:dspace-7_x
ufal/dspace-postgres-pgcrypto:dspace-7_x-loadsql
ufal/dspace-angular:dspace-7_x        (prod/dist image)
ufal/dspace-angular:dspace-7_x-dev    (dev image with dev server)
```

## Release (e.g. `2026.1` or `2026.1.1`)

Only base images get version tags; suffix variants are **not available** as release tags:

```
ufal/dspace:2026.1.1
ufal/dspace-cli:2026.1.1
ufal/dspace-solr:2026.1.1
ufal/dspace-postgres-pgcrypto:2026.1.1
ufal/dspace-angular:2026.1.1          (prod/dist image only)
```

## Customer branch (e.g. `customer/uk`)

```
ufal/dspace:customer-uk
ufal/dspace:customer-uk-test
ufal/dspace-cli:customer-uk
ufal/dspace-solr:customer-uk
ufal/dspace-postgres-pgcrypto:customer-uk
ufal/dspace-angular:customer-uk
ufal/dspace-angular:customer-uk-dev
```

---



> **Important:** Setting `FE_CMD=yarn start:dev` with the default (non-dev) image will fail — the source codes
> are not bundled. Always pair `start:dev` with a `-dev` tagged image.
>
> **Note:** `-dev` images are only available for branch tags (`dspace-7_x-dev`, `customer-uk-dev`) and SHA
> tags, **not** for release version tags (`2026.1`, `2026.1.1`). For development against a specific release, use the
> SHA-tagged dev image from that release commit.


