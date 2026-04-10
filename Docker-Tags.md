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

# Tagging strategy

Tag names are generated automatically by [`docker/metadata-action`](https://github.com/docker/metadata-action) according to the following rules (applied in order, multiple tags can apply at once):

| Rule | Condition | Example tag produced |
|------|-----------|---------------------|
| `dspace-7_x` | Push to the `clarin-v7` branch | `dspace-7_x` |
| Git commit SHA | Always (every push) | `3b23b8ef` |
| Branch name | Push to any branch **other than** `clarin-v7` | `customer-uk` (from branch `customer/uk`) |
| Git tag name | When a Git tag is pushed | `2026.1` |

> **`latest` is intentionally never set.** There is no `latest` tag.

When a **tag suffix** applies to an image (see the tables above), it is appended to *every* tag produced by the above rules. For example, the `-dev` frontend image on a `2026.1` git-tag push produces: `2026.1-dev`, `<sha>-dev`.

---

# Triggers

| Event | Builds | Pushes to Docker Hub |
|-------|--------|----------------------|
| Push to `clarin-v7` | ✅ all images | ✅ yes |
| Push to `customer/*` | ✅ all images | ✅ yes |
| Push of a Git tag (e.g. `2026.1`) | ✅ all images | ✅ yes |
| Pull request (any branch) | ✅ all images | ❌ no (sanity check only) |
| Manual (`workflow_dispatch`) | ✅ all images | ✅ yes |

---

# Tag reference by scenario

## Rolling development tag (`clarin-v7` branch)

Every commit to `clarin-v7` overwrites these tags:

```
ufal/dspace:dspace-7_x
ufal/dspace:dspace-7_x-test           (test variant)
ufal/dspace-cli:dspace-7_x
ufal/dspace-solr:dspace-7_x
ufal/dspace-postgres-pgcrypto:dspace-7_x
ufal/dspace-postgres-pgcrypto:dspace-7_x-loadsql
ufal/dspace-angular:dspace-7_x        (production/dist image)
ufal/dspace-angular:dspace-7_x-dev    (dev image)
```

Each commit also gets a unique SHA tag, e.g. `ufal/dspace:3b23b8ef`.

## Release tag (e.g. `2026.1`)

Pushing the Git tag `2026.1` produces:

```
ufal/dspace:2026.1
ufal/dspace:2026.1-test
ufal/dspace-cli:2026.1
ufal/dspace-solr:2026.1
ufal/dspace-postgres-pgcrypto:2026.1
ufal/dspace-postgres-pgcrypto:2026.1-loadsql
ufal/dspace-angular:2026.1            (production/dist image — default)
ufal/dspace-angular:2026.1-dev        (dev image — for start:dev)
```

## Customer branch (e.g. `customer/uk`)

```
ufal/dspace:customer-uk
ufal/dspace-cli:customer-uk
ufal/dspace-angular:customer-uk
ufal/dspace-angular:customer-uk-dev
... (all images with branch-name tag)
```

---



> **Important:** Setting `FE_CMD=yarn start:dev` with the default (non-dev) image will fail — the source codes are not bundled. Always pair `start:dev` with the `-dev` image.

