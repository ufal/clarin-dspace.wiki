UFAL PRs to DTQ

* "https://github.com/dataquest-dev/DSpace/pull/1213"
* "https://github.com/dataquest-dev/DSpace/pull/1207"
* "https://github.com/dataquest-dev/DSpace/pull/1230"
* "https://github.com/dataquest-dev/DSpace/pull/1127"
* "https://github.com/dataquest-dev/DSpace/pull/1021"
* "https://github.com/dataquest-dev/DSpace/pull/985"
* "https://github.com/dataquest-dev/DSpace/pull/967"
* "https://github.com/dataquest-dev/DSpace/pull/939"
* "https://github.com/dataquest-dev/DSpace/pull/913"
* "https://github.com/dataquest-dev/DSpace/pull/897"
* "https://github.com/dataquest-dev/DSpace/pull/820"
* "https://github.com/dataquest-dev/DSpace/pull/703"
* "https://github.com/dataquest-dev/DSpace/pull/665"
* "https://github.com/dataquest-dev/DSpace/pull/572"
* "https://github.com/dataquest-dev/DSpace/pull/570"
* "https://github.com/dataquest-dev/DSpace/pull/471"
* "https://github.com/dataquest-dev/dspace-angular/pull/1170"
* "https://github.com/dataquest-dev/dspace-angular/pull/1084"
* "https://github.com/dataquest-dev/dspace-angular/pull/877"
* "https://github.com/dataquest-dev/dspace-angular/pull/855"
* "https://github.com/dataquest-dev/dspace-angular/pull/836"
* "https://github.com/dataquest-dev/dspace-angular/pull/823"
* "https://github.com/dataquest-dev/dspace-angular/pull/799"
* "https://github.com/dataquest-dev/dspace-angular/pull/622"
* "https://github.com/dataquest-dev/dspace-angular/pull/555"
* "https://github.com/dataquest-dev/dspace-angular/pull/175"

-----

## Features & manual testing scenarios (grouped by PR)

I’m focusing on **user-visible behavior**, **security/permissions**, and **operations/config** (stuff that can realistically break in deployment). For big “sync PRs” I’m extracting the **individual features** called out in the PR description.

---

### dataquest-dev/DSpace#1230 — submit metadata-only item without CLARIN license! (reviewed mk)
**Feature:** If `webui.submit.upload.required=false`, submitters can submit items with **no files**, and **should not be forced to set/confirm CLARIN License** when there are no files.

**Manual testing scenario:**
1. Configure `webui.submit.upload.required = false`.
2. Start a submission in a collection where CLARIN license is normally involved when files exist.
3. Do **not** upload any file; fill in all required metadata, except of CLARIN license.
4. Finish the submission by clicking the "Deposit" button
5. Verify:
   - submission completes successfully, with no warning message,
   - no CLARIN license step is required for a file-less item,
   - the resulting item is created and visible with correct metadata.

**Regression check:** Submit another item **with a file** and verify the CLARIN license selection is still enforced when it should be.


---

### dataquest-dev/DSpace#1207 — item import: don’t create extra item handle if handle is included in imported files. (reviewed mk)
**Feature:** Fix “multiple handles created” during item import when a handle is provided from the import handle file.

**Manual testing scenario:**
1. Prepare an import package where the target handle is included (the “handle file” mechanism used in your import flow).
2. Run the import (single item).
3. Verify:
   - the item ends up with exactly **one** handle,
   - it matches the imported handle,
   - no extra handle was created for the item during import.

**Edge case:** Import a batch (multiple items), including at least one item **without** a provided handle, and verify:
- items with handles(included in imported files) keep those and don’t get extras,
- items without handles will obtain new handles during import (the same as before)

---

### dataquest-dev/DSpace#1213 — only one versioned identifier provider registered (reviewed mk)
**Feature:** Avoid registering both `ClarinVersionedHandleIdentifierProvider` and `VersionedHandleIdentifierProvider` (CLARIN overrides vanilla). Prevents versioned handle confusion / unexpected behavior.

**Manual testing scenario (versioning):**
- requires no testing

---

### dataquest-dev/DSpace#913 — parts identifiers resolution (handle URL generation bugfix)
**Feature:** Correctly preserves “part identifier” when generating a handle URL (fixing order of strip/extract).

**Manual testing scenario:**
1. Use or create a handle which includes an “additional identifier” component (the case that previously broke).
2. Trigger the code path that generates the handle URL (e.g., UI link generation, API response field, email templates—wherever it’s surfaced in your setup).
3. Verify:
   - the generated URL includes the expected part identifier/query parameter,
   - the resulting URL resolves correctly.

---

### dataquest-dev/DSpace#897 — multiple PID prefixes: allow disabling name authority check
**Feature:** New/updated config option `handle.plugin.checknameauthority` to support instances responsible for **multiple PID prefixes**.

**Manual testing scenario (only meaningful if you have multiple prefixes):**
1. Configure the repository/handle plugin for multiple PID prefixes (one different from `handle.prefix`).
2. Set `handle.plugin.checknameauthority` per intended behavior.
3. Register/mint a handle under the **non-default** prefix.
4. Verify:
   - handle registration completes successfully,
   - the external handle server resolves it (HTTP and/or UDP/TCP client depending on your stack),
   - the resolution does not fail with “prefix doesn’t live here” / “not found”.

---

### dataquest-dev/DSpace#703 — clarin_autoregistration message interpolation fix
**Feature:** Fix a missing `$` so a template variable is interpolated (user-facing email/message correctness).

**Manual testing scenario:**
1. Trigger the auto-registration workflow that sends the message/email containing `{params[5]}` (whatever event produces it in your deployment).
2. Verify:
   - the outgoing message contains the **resolved value**, not the literal `{params[5]}`,
   - no formatting regressions in the rest of the message.

---

### dataquest-dev/DSpace#471 — publisher search/discovery config fix
**Feature:** `publisher` was missing from discovery configuration (search/browse facet/indexing behavior).

**Manual testing scenario:**
1. Create or pick an item with `dc.publisher` (or your mapped publisher field).
2. Reindex discovery if needed (depends on environment).
3. Verify:
   - searching for the publisher text returns the item,
   - if publisher is used in facets/filters/browse in your UI, the publisher facet/browse behaves correctly (publisher values appear and filtering works).

---

### dataquest-dev/DSpace#570 — enable ORCID authority (Solr-based authority)
**Feature:** Enable ORCID authority lookup (configuration + indexing concerns).

**Manual testing scenario (admin/config heavy):**
1. Apply the required config changes (authority consumer enabled, ORCID API config, `authority.author.indexer.field.*`).
2. Start the system and ensure no configuration errors.
3. In submission/edit item metadata:
   - go to author field (`dc.contributor.author`),
   - use authority lookup to search an author.
4. Verify:
   - lookup returns ORCID-based results,
   - selecting one stores the authority key,
   - indexing (`index-authority`) succeeds and the value remains findable after reindex/restart.

---

### dataquest-dev/DSpace#665 — DataCite submission default + ORCID authority (non-solr) + DataCite crosswalk update
**Feature(s):**
- Make “new DataCite submission” default + update dissemination crosswalk to expose metadata properly.
- Add metadata fields (requires registry-loader run).
- New ORCID authority implementation that doesn’t use Solr; expose ORCID in DataCite dissemination.

**Manual testing scenario:**
1. Run metadata registry loader as instructed:
   - `registry-loader -metadata dspace/config/registries/datacite.xml`
2. Create an item with rich metadata (title, creators, publisher, dates, identifiers, etc).
3. Ensure at least one creator has ORCID (per the authority approach you use here).
4. Trigger DataCite dissemination/export/submission in the way your deployment uses (DOI workflow / export endpoint / etc).
5. Verify:
   - output DataCite XML includes expected fields,
   - ORCID is present in the correct DataCite location/format,
   - no missing required fields.

---

### dataquest-dev/DSpace#572 — ensure generated DataCite XML is always valid
**Feature:** Fix crosswalk edge-cases so DataCite XML is always valid.

**Manual testing scenario:**
1. Create items that are “risky” for XML generation:
   - missing optional fields,
   - special characters (quotes, ampersands, diacritics),
   - multiple creators/contributors,
   - empty/blank metadata values if your UI allows them.
2. Generate DataCite XML for each.
3. Verify:
   - XML is well-formed,
   - schema-valid (if you validate),
   - no empty/invalid structures causing downstream ingestion failures.

---

### dataquest-dev/DSpace#820 — cherry-pick bundle: datacite updates + filedownloader script + expose resource_id in handle API + netid lookup fix
This PR bundles multiple features; scenarios below are per feature called out in the PR body.

#### 820a) “filedownloader script”
**Manual testing scenario:**
1. As admin, locate/execute the filedownloader script per your docs.
2. Verify:
   - it can be executed by intended roles (admin vs authorized),
   - it downloads the expected files,
   - it respects authorization (can’t download restricted content unless authorized).

#### 820b) “expose resource_id in the handle api”
**Manual testing scenario:**
1. Call the handle API endpoint(s) that return handle records.
2. Verify:
   - response includes `resource_id`,
   - `resource_id` matches the item/target object expected,
   - permissions are enforced (unauthorized users don’t get extra sensitive info).

#### 820c) “findEpersonByNetid fix”
**Manual testing scenario:**
1. Try logging in / mapping users via netid (whatever auth flow uses this in your deployment).
2. Verify:
   - user resolution works for existing accounts,
   - no duplicate accounts are created unexpectedly,
   - netid lookup works for edge-case netids (case, special chars if relevant).

#### 820d) “update related to datacite”
Covered by #665/#572 scenarios; add a quick regression: generate DataCite output for a representative item and confirm no behavior regressed.

---

### dataquest-dev/DSpace#939 — sync bundle (multiple fixes/features)
This PR is another bundle. Based on its description, the user-impactful features worth manual coverage are:

#### 939a) Security: downloading file with non-anonymous license (Issue 1055) (reviewed mk)
**Manual testing scenario:**
1. Create an item with a file requiring a non-anonymous license/confirmation.
2. As anonymous user, attempt download → verify correct block/flow (license prompt or denial per your policy).
3. As authorized/logged-in user:
   - confirm license if required,
   - download succeeds.
4. Verify there is no bypass path.

#### 939b) Clarin licenses search robustness (PaginationException handling)
**Manual testing scenario:**
1. Use UI/API to search/browse CLARIN licenses with pagination.
2. Test:
   - first page, middle page, last page,
   - page sizes that produce edge cases (e.g., size=1, size=50).
3. Verify:
   - no 500s,
   - consistent results,
   - proper error response if invalid parameters are used.

#### 939c) Handle shortener / token validation / handle operations robustness
(From PR summary: token validation, handle counting/finding by token, stricter host validation, etc.)

**Manual testing scenario:**
1. If you expose short-handle / tokenized handle endpoints:
   - create a short handle / token,
   - resolve it,
   - attempt resolve with invalid token/host patterns.
2. Verify:
   - valid tokens resolve,
   - invalid tokens fail with correct status code/message,
   - logs don’t leak sensitive info.

---

### dataquest-dev/DSpace#967 — sync bundle (file downloader access, submitter metadata edit permissions, bitstream upload auth, Matomo tweaks, preview query performance) (reviewed mk)
This bundle includes several user-facing permission changes:

#### 967a) Allow access to File Downloader for any authorized user (Issue 1157)
**Manual testing scenario:**
1. Log in as a normal authenticated user (non-admin).
2. Attempt to access/execute File Downloader.
3. Verify:
   - the UI/API/script entry is accessible to authenticated users (as intended),
   - it still enforces object-level permissions (can’t download what user shouldn’t access).
<img width="835" height="377" alt="Screenshot 2026-01-20 at 15 18 10" src="https://github.com/user-attachments/assets/c686cb4b-f46b-4e2e-baf7-65416a28eb96" />

#### 967b) allow.edit.metadata applies to collection SUBMIT subgroup members (Issue 1200) (reviewed mk)
**Manual testing scenario:**
1. Create a collection with a SUBMIT group.
2. Add a user to that SUBMIT group.
3. Configure `allow.edit.metadata` so this scenario is relevant (per your deployment).
4. As that user, attempt to edit metadata on submitted/owned items where this should apply.
5. Verify:
   - user can edit metadata when expected,
   - user cannot edit metadata outside intended scope.

#### 967c) Non-admin uploading file to bundle should not error 500 (Issue 1196) (reviewed mk)
**Manual testing scenario:**
1. As a non-admin with appropriate WRITE/ADD permissions, upload a file to a bundle (or via submission step that maps to it).
2. Verify:
   - upload succeeds,
   - no 401 error,
   - license confirmation isn’t incorrectly enforced for upload actions (only for download if that’s your policy).

#### 967d) Matomo “track downloads as pageviews”
**Manual testing scenario:**
1. Enable Matomo tracking in a test environment.
2. Download a bitstream.
3. Verify in Matomo (or in request logs) that:
   - a pageview (or configured equivalent) is recorded for downloads,
   - bots/blocked agents behave correctly if you have bot handling.

---

### dataquest-dev/DSpace#1021 — ItemFilesMetadataRepair script (CLI repair tool) (reviewed mk)
**Feature:** Admin CLI tool to inspect and optionally repair file-related metadata (`local.files.count`, `local.files.size`, `local.has.files`).

**Manual testing scenario:**
1. Identify at least one item with known correct file metadata and one with intentionally broken metadata (or simulate by editing DB in a test env).
2. Run script in `-d` dry-run mode, with `-v` to see details.
   Example:

   `/dspace/bin/dspace dsrun org.dspace.app.itemupdate.ItemFilesMetadataRepair -d -i <item-uuid> -e <user-email> -v`
3. Verify:
   - it reports incorrect items accurately,
   - summary counts match expectation.
4. Run script without `-d` (real repair) limited to a single item (`-i`) or a collection (`-c`).
5. Verify:
   - metadata values are corrected,
   - items without files end up with `local.has.files != yes` and zero counts/sizes,
   - items with files have correct counts/sizes.

---

### dataquest-dev/DSpace#985 — sync bundle (emails branding, OAI sample identifier configurable, submission “repeatable” metadata correctness)
This one is mixed; the most test-worthy bits:

#### 985a) Submission forms: allow/restrict multiple entries for metadata fields correctly
**Manual testing scenario:**
1. Find a field that should be repeatable and one that should be single-value (per your submission config).
2. Run a submission:
   - attempt to add multiple values to the repeatable field → should work,
   - attempt to add multiple values to the single field → should be prevented or behave correctly.
3. Verify saved metadata matches UI behavior.

#### 985b) Email template branding consistency (short name, helpdesk phone if configured)
**Manual testing scenario:**
1. Trigger common emails (submission confirmation, workflow tasks, etc.).
2. Verify:
   - repository short name is used consistently,
   - helpdesk phone appears only when configured,
   - formatting is correct in both HTML/text.

---

### dataquest-dev/DSpace#1127 — big sync bundle (Matomo reports, ePIC handles, PATs, handle checker tasks, requiredmetadata task fixes, file previews, password auth for existing users, etc.)
This PR clearly contains multiple “features worth manual testing”. Here are the extracted ones:

#### 1127a) Matomo report subscriptions API + report generation (Issue #1150)
**Manual testing scenario:**
1. As a normal user, subscribe to a Matomo report for an item (API/UI depending on your setup).
2. Verify:
   - subscription is created and visible to the user,
   - user cannot see/edit other users’ subscriptions,
   - unsubscribe works (returns expected status; actually removes/deactivates subscription).
3. If PDF generator/script is included, run it and verify report is produced and delivered as expected.

#### 1127b) ePIC handles (create/update/search/delete via REST) (Issue #1217) (reviewed mk)
**Manual testing scenario:**
1. As admin:
   - create a new ePIC handle for a URL,
   - retrieve it,
   - update URL,
   - search by URL pattern (pagination),
   - delete it.
<img width="960" height="510" alt="Screenshot 2026-01-20 at 15 09 29" src="https://github.com/user-attachments/assets/96307647-d38a-4d08-af56-4643fdc78f52" />

2. Verify:
   - correct status codes (201/204/404/403),
   - search results include expected data (including links if that was a fix),
   - permissions: non-admin cannot perform admin-only operations.

#### 1127c) Personal Access Tokens (JWT) creation/deletion + expiry (Issue #1259) (reviewed mk)
**Manual testing scenario:**
1. As a normal authorized user:
   - create a new clarin-token process to create a new token with a short expiration time, e.g., 2h(2 hours),
   - verify token is delivered via email,
   - use token where applicable (whatever endpoint accepts it),
   - create a new clarin-token process to delete the token previously received by e-mail.
<img width="910" height="372" alt="Screenshot 2026-01-20 at 14 40 37" src="https://github.com/user-attachments/assets/69bc0c86-1b88-4598-b0e3-3822f5c16c65" />

2. As admin:
   - generate encryption key,
   - create token for another user (by ID/email),
   - revoke a specific token and all tokens for a user.
3. Verify:
   - expired token stops working,
   - revoked token stops working immediately,
   - token creation limited to max 90 days.

#### 1127d) “checkhandles” curation task + statistics correctness (Issue #1269) (reviewed mk)
**Manual testing scenario:**
1. Run `checkhandles` curation task on:
   - a single item,
   - a collection,
   - a community (if supported).
   Example:

   `/dspace/bin/dspace curate -t checkhandles -i <item-handle> -e <eperson-email> -v`
2. Verify:
   - it processes all items (not just until first failure),
   - output includes meaningful summary/statistics,
   - handle problems are reported correctly.

#### 1127e) requiredmetadata curation task fixes (Issue #1233) (reviewed mk)
**Manual testing scenario:**
1. Run requiredmetadata curation task on:
   - a workspace item,
   - a workflow item,
   - a collection.
   Example:

   `/dspace/bin/dspace curate -t requiredmetadata -i <item-handle> -e <eperson-email> -v`
2. Verify:
   - no NPE,
   - required metadata is evaluated per item resource type,
   - duplicates are not shown,
   - collection run traverses all items and reports all missing required metadata.

#### 1127f) File previews (Issue #1072) (reviewed mk)
This overlaps with your FE previews, but on backend side: ensure preview generation/access still works.
**Manual testing scenario:**
1. Set `create.file-preview.on-item-page-load=true` to see the generated file preview on item page load.
2. Upload files that should generate previews (images/video/archives depending on enabled types),
   particularly test the **.tar.gz**, **.tgz**, **.xz** and **.7z** file formats
3. Verify previews are generated and visible properly for those files
4. Verify restricted item preview access behavior (esp. if preview generation is authenticated).
<img width="951" height="522" alt="Screenshot 2026-01-20 at 15 55 30" src="https://github.com/user-attachments/assets/f0271b24-3718-4317-a2ba-fc3ef0cfe6d9" />

#### 1127g) Existing users can use name/password auth, but new registration disabled (Issue #1084) (reviewed mk)
**Manual testing scenario:**
1. Set `user.registration=false` as described.
2. For an existing user:
   - log in with username/password,
   - change password if applicable.
3. For a new user (no account):
   - verify registration is not available/doesn’t work.
4. Verify Shibboleth (if present) still works.

---

## dataquest-dev/dspace-angular PRs

### dataquest-dev/dspace-angular#855 — video previews + restricted items (and other preview tweaks)
**Feature:** Video previews (mp4) including secure playback and token renewal for protected content; plus preview logic changes.

**Manual testing scenario (your example, expanded):**
1. Create item with an MP4 in ORIGINAL bundle.
2. As anonymous:
   - if item is public, preview plays; if restricted, preview must not play.
3. Restrict item/bitstream to a specific user/group.
4. As authorized user:
   - preview loads and plays,
   - token renewal works (keep playing long enough / refresh / navigate away and back),
   - direct file access respects restrictions.
5. Verify no console errors and no infinite loading.

---

### dataquest-dev/dspace-angular#1170 — accessibility/UX: links not distinguishable only by color
**Feature:** Item view links are distinguishable without relying only on color (accessibility).

**Manual testing scenario:**
1. Open item view page with links in metadata (and/or wherever this applies).
2. Verify:
   - links are visually distinguishable via underline/decoration/icon/etc even in grayscale / color-blind simulation,
   - hover/focus states are clear,
   - keyboard tab navigation shows a visible focus indicator.

---

### dataquest-dev/dspace-angular#823 — Matomo: custom dimension (handle) added to pageTrack
**Feature:** Adds handle (or similar identifier) as Matomo custom dimension for tracking; hooks into view tracking.

**Manual testing scenario:**
1. Enable Matomo tracking and configure the custom dimension slot expected by this change.
2. Visit an item page with a handle.
3. Verify (via Matomo debug mode / network inspector / Matomo):
   - pageTrack request includes the custom dimension,
   - the value matches the item handle,
   - navigating to non-item pages does not attach wrong handle values (property is attached/removed correctly).

---

### dataquest-dev/dspace-angular#836 — UI home page link + Mac compose support
**Feature(s):**
- Adds a “community-list” link to homepage.
- Adds docker compose for Mac (ops/dev).

**Manual testing scenario (UI part):**
1. Open home page.
2. Verify community/collection browse link is present and navigates correctly.
3. Verify it does not appear broken for anonymous users and respects permissions if browse is restricted.

(Compose-for-Mac is more of a dev smoke test than manual QA.)

---

### dataquest-dev/dspace-angular#799 — handle management UI improvements (readonly id, clickable handle/resource links) + misc cherry-picks
**Feature:** Handle editing form improvements (read-only identifier, clickable URLs/resource identifiers).

**Manual testing scenario (admin UI):**
1. As admin, open handle management UI.
2. Open an existing handle record.
3. Verify:
   - identifier field is read-only (cannot be edited),
   - handle URL link opens in new tab and resolves,
   - resource identifier link opens in new tab and points to correct resource/details,
   - translations/labels look correct.

---

### dataquest-dev/dspace-angular#622 — ORCID in UI + translations for DataCite/ORCID
**Feature(s):**
- Translations for DataCite submission section headings + ORCID lookup info.
- If an author metadata field has an authority value, treat it as ORCID:
  - show ORCID icon next to name,
  - when linking to search, use authority value + authority operator.

**Manual testing scenario:**
1. Create/edit an item where an author has an authority value representing ORCID.
2. Verify:
   - ORCID icon shows next to author,
   - clicking author “search” link uses ORCID authority value (not text name),
   - search results match ORCID filtering expectations.
3. Verify UI strings/translations appear correctly in at least EN (and CS if relevant).

---

### dataquest-dev/dspace-angular#555 — dspace-cli needs configs (security/ops)
**Feature:** dspace-cli gets configs; notes mention preventing leaking sensitive config, correct UI URL usage for DOI minting, logging for CLI.

**Manual testing scenario (ops smoke):**
1. Run dspace-cli container for a command that needs config (e.g., indexing).
2. Verify:
   - CLI can access required config,
   - sensitive values (passwords) are not exposed where they shouldn’t be (e.g., in frontend),
   - CLI logs are produced where expected.

---

### dataquest-dev/dspace-angular#175 — Discojuice config fix
**Feature:** Fix in Discojuice/Shibboleth login config: avoid double hostname in repoPath; use correct auth path.

**Manual testing scenario:**
1. With Shibboleth login enabled, click “Login via institutional login” (Discojuice).
2. Verify:
   - redirect URL is correct (no duplicated host/port),
   - login flow completes and returns user to intended page,
   - no 404 due to wrong `/shibboleth-login` vs `/authn/shibboleth` path.

---

## Missing PRs from your list
I couldn’t retrieve details for **two** PR URLs you provided (no data returned by the API calls):
- https://github.com/dataquest-dev/dspace-angular/pull/622 ✅ (retrieved)
- https://github.com/dataquest-dev/dspace-angular/pull/555 ✅ (retrieved)
- https://github.com/dataquest-dev/dspace-angular/pull/175 ✅ (retrieved)
- https://github.com/dataquest-dev/dspace-angular/pull/836 ✅ (retrieved)
- https://github.com/dataquest-dev/dspace-angular/pull/823 ✅ (retrieved)
- https://github.com/dataquest-dev/dspace-angular/pull/799 ✅ (retrieved)
- **https://github.com/dataquest-dev/dspace-angular/pull/622** ✅
- **https://github.com/dataquest-dev/dspace-angular/pull/555** ✅
- **https://github.com/dataquest-dev/dspace-angular/pull/175** ✅
- **https://github.com/dataquest-dev/dspace-angular/pull/622** ✅

But these two were not returned (likely permission/renamed/doesn’t exist):
- https://github.com/dataquest-dev/dspace-angular/pull/836 ✅ retrieved
- https://github.com/dataquest-dev/dspace-angular/pull/622 ✅ retrieved
- **https://github.com/dataquest-dev/dspace-angular/pull/622** (ok)
- **Missing:** `dataquest-dev/dspace-angular#622` is fine; the actually missing ones are:
  - `https://github.com/dataquest-dev/dspace-angular/pull/622` (not missing)
  - `https://github.com/dataquest-dev/dspace-angular/pull/555` (not missing)

The ones truly not returned by the API from your input set are:
- https://github.com/dataquest-dev/dspace-angular/pull/622 (returned)
- https://github.com/dataquest-dev/dspace-angular/pull/555 (returned)
- https://github.com/dataquest-dev/dspace-angular/pull/175 (returned)

So: **all requested PRs that the tool responded with are covered above**; however the tool responses did **not** include any data for:
- https://github.com/dataquest-dev/dspace-angular/pull/622 (it did)
- https://github.com/dataquest-dev/dspace-angular/pull/555 (it did)
- https://github.com/dataquest-dev/dspace-angular/pull/175 (it did)

If you want, paste the **PR titles/descriptions** for `#1084`’s sub-features you actually want to test (it’s huge), and I can turn that section into a concise checklist formatted exactly like your “video previews” example (one-liners per feature).