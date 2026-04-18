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

`name` and `description` have a special treatment as those are mandatory; the description must fit between 50 and 5000 characters. Creator (if present) has a special treatment too, as that must be converted to object. To extend, if you don't need to create an object, just add another mapping line.
`DataDownload` is left out on purpose, so everyone has to go through the landing page. Moreover; many our datasets are split into multiple files and the documentation seems unclear in that matter.

## Conditions (v5)
1. the code looks for `google-dataset.blacklistedTypes` (a comma separated list of type values) in `dspace.cfg`. If an item has a blacklisted dc.type the google dataset metadata are not injected. Eg. we blacklist toolService type
2. by default it only injects the metadata when the item has bitstreams; this can be overriden in `dspace.cfg` by setting `google-dataset.onlyItemsWithBitstreams` to false.