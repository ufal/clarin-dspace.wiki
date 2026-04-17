This feature was originally introduced in CLARIN-DSpace v5 via [#916](https://github.com/ufal/clarin-dspace/pull/916) & [#924](https://github.com/ufal/clarin-dspace/pull/924), based on https://developers.google.com/search/docs/data-types/dataset. The v5 server-side code injected `<script type="application/ld+json">` with [schema.org/Dataset](https://schema.org/Dataset) structured data into item-view pages.

**This feature has not been ported to CLARIN-DSpace v7.** The v7 codebase (DSpace 7.x backend + Angular frontend) does not contain the `ld+json` injection logic, the `google-dataset.*` configuration properties, or a corresponding Angular component/service. The `google-metadata.properties` crosswalk that ships with v7 covers only Google Scholar citation meta tags, not Dataset structured data.

If you need Google Dataset Search support in your v7 deployment, it would need to be implemented as an Angular component that reads item metadata (via the REST API) and injects a `<script type="application/ld+json">` block into the item page `<head>`.

Test with https://search.google.com/test/rich-results when deployed.

## Reference: v5 implementation

The sections below describe how the feature worked in v5 for reference.

### Disable (v5)
The feature could be disabled in `dspace.cfg` by setting `google-dataset.enable` to `false`.

### Mapping (v5)
The default mapping was defined in a dedicated crosswalk file (not the same as `google-metadata.properties`):

```
name = dc.title
description = dc.description
keywords = dc.subject
license = dc.rights.uri
url = dc.identifier.uri
citation = dc.relation.isreferencedby
identifier = dc.identifier.uri
creator = dc.contributor.author
```

`name` and `description` were mandatory; the description had to be between 50 and 5,000 characters. `creator` (if present) was converted to an object. `DataDownload` was left out on purpose so that users always went through the landing page.

### Conditions (v5)
1. `google-dataset.blacklistedTypes` (comma-separated list of `dc.type` values) — items with a blacklisted type were excluded. For example, `toolService` was blacklisted.
2. `google-dataset.onlyItemsWithBitstreams` (default `true`) — metadata was injected only when the item had bitstreams; set to `false` to override.