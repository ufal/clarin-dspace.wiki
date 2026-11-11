# Release Notes

## 2026.3

**Backend (clarin-dspace):** https://github.com/ufal/clarin-dspace/releases/tag/2026.3  
**Frontend (dspace-angular):** https://github.com/ufal/dspace-angular/releases/tag/2026.3  
**Backend changelog:** https://github.com/ufal/clarin-dspace/compare/2026.2...2026.3  
**Frontend changelog:** https://github.com/ufal/dspace-angular/compare/2026.2...2026.3

### TL;DR
- Security hardening from the dataquest security audit (dspace-customers 1083/1091/1092) plus upstream DSpace 7.6.6 security backports. Several endpoints are now admin-only, and active content (SVG, XML, XHTML, JS) is always downloaded. See "Behaviour changes" in the backend release.
- Shibboleth autoregistration: fixes an account takeover, and replayed headers are no longer trusted. Binding a login to an existing account **by e-mail is now off by default**.
- CMDI/OAI-PMH: schema-valid dates ([#1420](https://github.com/ufal/clarin-dspace/pull/1420)), machine-actionable `ResourceRef` links ([#1384](https://github.com/ufal/clarin-dspace/pull/1384)), derivative bundles (`TEXT`, `THUMBNAIL`, `SWORD`) no longer exposed
- [ROR authority](ROR-Authority) for `dc.publisher` (opt-in, [#1352](https://github.com/ufal/clarin-dspace/pull/1352))
- `metadatavalue.text_lang = '*'` normalised to `NULL`, which fixes the metadata-export → import round trip for older items ([#1406](https://github.com/ufal/clarin-dspace/issues/1406))
- [Health report](health-report) and report-diff rework; the legacy `dspace healthcheck` command was removed
- Frontend: Node 22 images; Terms of Service `${...}` placeholders filled from backend config; refreshed Deposit page; robots.txt disallows scoped search and facet links
- Two dataquest syncs: `lindat-2026.07.29320217955` and `lindat-2026.11.41471243025`

### New / changed config properties
| Property | Default | Description |
|----------|---------|-------------|
| `authentication-shibboleth.email-fallback` | `false` | Bind a Shibboleth login to an existing account found only by e-mail (see [Shibboleth Accounts](Shibboleth-accounts---email,-netid-and-idp)) |
| `description.country`, `description.city` | (unset) | Shown on the UI's Terms of Service page, together with `description.institution` and `description.location` |
| `description.currentAsOf` | `2026-09-14` | Date the OAI-PMH repository description was last reviewed — keep it current in `local.cfg` |
| `description.participant.name` | `LINDAT/CLARIAH-CZ repository manager` | OAI-PMH description participant — override if you are not LINDAT |
| `message.templates.allowed-config` | see `dspace.cfg` | Config keys e-mail templates may use (upstream 7.6.6 security fix) |
| `org.dspace.app.itemexport.allowed.dir` | `${org.dspace.app.itemexport.work.dir}` | Allowed base dir for item export output |
| `curate.taskfile.base` / `curate.reporter.base` | `${dspace.dir}` / `${dspace.dir}/log` | Allowed locations for curation task files / reporter output |
| `oai.bundle.excluded` | `TEXT, THUMBNAIL, SWORD` | Bundles whose files are not exposed through OAI-PMH |
| `oai.harvester.ore.file.validateUrlPrefix` / `allowedUrlPrefix` | `true` / (unset) | Restrict file URLs accepted when harvesting with ORE |
| `request.item.helpdesk.override` | **removed** | The `requestitem.xml` strategy alone decides whether request-a-copy goes to the helpdesk |
| `include = features/enable-ror.cfg`, `ror.client-id`, `ror.authority.stored-name-type` | opt-in | [ROR authority](ROR-Authority) for `dc.publisher` |

### Upgrade notes
Follow the step-by-step instructions in the [backend release](https://github.com/ufal/clarin-dspace/releases/tag/2026.3) (they cover the frontend too). In short:

1. **Before upgrading**
   - Decide on `authentication-shibboleth.email-fallback`. Count affected accounts with
     `SELECT count(*) FROM eperson WHERE netid IS NULL AND email IS NOT NULL;`. Set it to `true` only if you rely on binding by e-mail and trust every IdP you federate with.
   - Pending e-mail verifications are dropped: migration `V7.6_2026.10.25__Clear_verification_tokens` empties `verification_token`.
   - Review the new/changed `local.cfg` properties above. Check customised e-mail templates against `message.templates.allowed-config`.
   - Replace any `dspace healthcheck` cron job with `dspace health-report` (see [Health report](health-report)).
2. Set `DSPACE_VER=2026.3`, pull the [dspace-angular@2026.3](https://github.com/ufal/dspace-angular/tree/2026.3) compose files, then pull and deploy the images. `docker-compose-rest.yml` now accepts `SOLR_HEAP` (default `4g`).
3. Two migrations run on startup: `V7.6_2026.08.11__Normalize_metadata_language` and `V7.6_2026.10.25__Clear_verification_tokens`. Check them with `dspace database status`.
4. With `discovery.autoReindex = true` (the default), applying the migrations starts a **full Discovery reindex**. Search and browse are incomplete until it finishes. If you disabled autoReindex, run `dspace index-discovery -b`.
5. Optional: run `ItemFilesMetadataRepair` (dry run with `-d` first). It now also fixes stale non-zero `local.files.size`/`local.files.count`. Run it before the OAI rebuild so the rebuilt records carry the corrected sizes.
6. Rebuild OAI-PMH with `dspace oai import -c` and then `dspace oai clean-cache`.
7. Frontend: the UI container must be able to reach its own public `ui.baseUrl`, because static pages are fetched from it. If the UI runs under a namespace, copy the new robots.txt rules, with the prefix, to the host-root robots.txt.

**The `text_lang = '*'` migration** ([#1406](https://github.com/ufal/clarin-dspace/issues/1406), [#1407](https://github.com/ufal/clarin-dspace/pull/1407)). Rows written before the 7.6.5 upgrade carry `'*'` as the language tag. That breaks the `metadata-export` → `metadata-import` round trip, because the export emits `[*]` headers that the import rejects. It also makes OAI emit an invalid `xml:lang="*"` in `oai_openaire`. On a repository with affected rows (LINDAT: ~18k rows on ~3.5k items):
- The migration also bumps `item.last_modified` on the affected items, so **their OAI datestamps change and harvesters will re-fetch them**. This is expected, because the records genuinely change.
- **If the instance has content subscriptions** (`SELECT count(*) FROM subscription WHERE type = 'content';` returns > 0), suspend the `subscription-send` cronjob for one cycle. Otherwise the next daily digest mails every touched item to every subscriber of the affected collections/communities.
- Verify afterwards: `SELECT count(*) FROM metadatavalue WHERE text_lang = '*';` returns 0, and a `metadata-export` of a previously affected item produces `[]` / bare headers that `metadata-import` accepts.

**Known issue:** with `s3.download.direct.enabled = true`, the 302 to S3 carries the file's `Content-Length`. Strict HTTP/2 clients fail on it; browsers are fine. This predates the release ([#1435](https://github.com/ufal/clarin-dspace/issues/1435)).

---

## 2026.2

**Backend (clarin-dspace):** https://github.com/ufal/clarin-dspace/releases/tag/2026.2
**Frontend (dspace-angular):** https://github.com/ufal/dspace-angular/releases/tag/2026.2
**Backend changelog:** https://github.com/ufal/clarin-dspace/compare/2026.1.2...2026.2
**Frontend changelog:** https://github.com/ufal/dspace-angular/compare/2026.1.1...2026.2

### TL;DR
- License label management: full CRUD REST API (`PUT`/`DELETE` on `ClarinLicenseLabel`) and matching UI with in-use delete protection and tooltips
- Allow changing the license on a workflow item via `PATCH` (fixes lost-license regression in edit workflow)
- Bug fixes: tgz file preview, `Content-Disposition` header escaping for filenames with double quotes in allzip downloads
- Accessibility improvements across the UI
- Added CWL 1.0 license text

### Upgrade notes
Minor feature release with bug fixes. No database migration or config changes required. Update both backend and frontend images to `2026.2`.

---

## 2026.1.2

**Backend (clarin-dspace):** https://github.com/ufal/clarin-dspace/releases/tag/2026.1.2  
**Backend changelog:** https://github.com/ufal/clarin-dspace/compare/2026.1.1...2026.1.2

### TL;DR
- Backend-only patch: fixes the refbox / citation buttons — a content-type conflict in the citations endpoint (`produces=application/json` vs. `application/xml`) ([#1367](https://github.com/ufal/clarin-dspace/pull/1367), fixes [#1366](https://github.com/ufal/clarin-dspace/issues/1366))

### Upgrade notes
Backend-only patch on top of 2026.1.1; the frontend stays at 2026.1.1. Update the backend image to `2026.1.2`. No database migration or other special steps.

---

## 2026.1.1

**Backend (clarin-dspace):** https://github.com/ufal/clarin-dspace/releases/tag/2026.1.1  
**Frontend (dspace-angular):** https://github.com/ufal/dspace-angular/releases/tag/2026.1.1  
**Backend changelog:** https://github.com/ufal/clarin-dspace/compare/2026.1...2026.1.1  
**Frontend changelog:** https://github.com/ufal/dspace-angular/compare/2026.1...2026.1.1

### TL;DR
- Minor fixes on top of 2026.1 for both backend and frontend

### Upgrade notes
If you're upgrading from 2026.1, this is a minor patch release with only bug fixes. No special upgrade steps required. Update both backend and frontend images to `2026.1.1`.

---

## 2026.1

**Full release:** https://github.com/ufal/clarin-dspace/releases/tag/2026.1  
**Full changelog:** https://github.com/ufal/clarin-dspace/compare/sync-lindat-2025.07.16502729677...2026.1

### TL;DR
- Built on DSpace 7.6.5 (security fix from 7.6.6 backported)
- Reimplemented some of the v5 curation tasks
- Enhanced provenance logging
- Health report diffs
- Personal Access Tokens (PAT) — see `clarin.token.*` config properties
- Backend now runs as an unprivileged user (`uid 1100`) — volume/bind-mount permissions need updating on upgrade
- `dspace-ui.json` no longer lives in the `docker/` directory in the default image
- New and changed configuration properties (see table below)
- Lots of bugfixes

### New / changed config properties

| Property | Default | Description |
|----------|---------|-------------|
| `assetstore.s3.enabled` | `false` | Enable S3 assetstore |
| `s3.download.direct.enabled` | `false` | Issue presigned S3 URLs for downloads |
| `s3.download.direct.expiration` | `3600` | Expiration of presigned URL in seconds |
| `clarin.token.encryption.secret` | | **Required** if using PAT. Generate with `/dspace/bin/dspace clarin-token -g` |
| `clarin.token.max.expiration.time.in.days` | `90` | Maximum allowed PAT expiry |
| `config.admin.updateable.files` | `item-submission.xml` | Array — config files updatable via the Admin API (must be bind-mounted to persist) |
| `user.registration` | `false` | Controls password-based user registration |
| `versioning.submitterCanCreateNewVersion` | `true` | Allow submitters to create new item versions |
| `versioning.unarchive.previous.version` | `false` | Keep previous versions archived |
| `webui.submit.upload.required` | `false` | Allow submitters to skip the file upload step |

### Upgrade notes
See the full release for step-by-step upgrade instructions. Key points:
1. Set `DSPACE_VER=2026.1` in `.env`
2. If using `FE_CMD=yarn start:dev`, switch to the `-dev` image (see [[Docker Tags]])
3. Fix file permissions for Docker volumes/bind mounts — backend runs as `uid 1100` now
4. Review `local.cfg` and any bind-mounted config files
5. Run database migration and reindex Solr (discovery + OAI-PMH)
6. If running `pg_dump` in a cronjob — postgres no longer needs explicit port in `docker compose exec dspacedb psql`

---

## v2

* in progress

## v1

* https://github.com/ufal/lindat-dspace/releases/tag/lindat-v1.0-dspace-v5.2
* the first lindat-dspace version based on DSpace 5.3 with all features ported from lindat repository based on DSpace 1.8.2
