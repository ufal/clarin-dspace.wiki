# Search, browse & filters

How search/browse work is **stock DSpace Discovery** — this page only records
where the config lives and what CLARIN-DSpace changes on top of stock. For the
mechanics see upstream:

- [Discovery (DSDOC7x)](https://wiki.lyrasis.org/display/DSDOC7x/Discovery)
- [Browse (DSDOC7x)](https://wiki.lyrasis.org/display/DSDOC7x/Browse)
- [Browse Index Configuration reference](https://wiki.lyrasis.org/display/DSDOC7x/Configuration+Reference#ConfigurationReference-BrowseIndexConfiguration)

## Where the config lives (clarin-v7)

| File | Purpose |
|------|---------|
| [`spring/api/discovery.xml`](https://github.com/ufal/clarin-dspace/blob/clarin-v7/dspace/config/spring/api/discovery.xml) | Facets/filters and per-context (default/homepage/…) sidebar & search filter lists |
| [`modules/discovery.cfg`](https://github.com/ufal/clarin-dspace/blob/clarin-v7/dspace/config/modules/discovery.cfg) | Solr URL, projection fields, named-resource-type facet values |
| [`dspace.cfg`](https://github.com/ufal/clarin-dspace/blob/clarin-v7/dspace/config/dspace.cfg) | `webui.browse.index.*` browse indexes |

`SolrServiceImpl` builds the `search` core documents: a field per metadata value
plus the facet/filter fields defined in `discovery.xml`.

### Two facet sets: homepage vs. search

There are two relevant `DiscoveryConfiguration` beans in `discovery.xml`, bound
in the `DiscoveryConfigurationService` map at the top of the file:

| context key | bean | used for |
|-------------|------|----------|
| `default`   | `defaultConfiguration`  | the `/search` page |
| `homepage`  | `homepageConfiguration` | the repository homepage facets |

They have **different** `sidebarFacets`/`searchFilters` lists (e.g. the homepage
uses `searchFilterSubjectFirstValue` where the search page uses
`searchFilterSubject`). When you add or change a facet, decide which set(s) it
belongs to and edit each one — adding a bean only registers it; it does not
appear anywhere until it is referenced from a configuration's list.

The dedicated **`homepageConfiguration` is a CLARIN-DSpace addition** (stock has no `homepageConfiguration` bean and no `homepage`
context entry — it instead marks a configuration as the homepage with a
`useAsHomePage` property). The many entity-scoped configurations in the same file
(`publication`, `person`, `orgunit`, …) are stock.

## CLARIN changes on top of stock

### Custom `iso_language` filter type
`searchFilterLanguage` (index field `language`, on `dc.language.iso`) uses
`type="iso_language"` — a CLARIN-specific filter type **still present in v7**
(defined as `DiscoveryConfigurationParameters.TYPE_ISO_LANG` in `dspace-api`, not
a v5 leftover). At index time `ItemIndexFactoryImpl` resolves the ISO code to a
language name via `IsoLangCodes.getLangForCode()` (e.g. `en` → `English`) and
stores that as the facet value, so the facet shows full language names rather
than codes. The REST API reports the filter/facet `type` as `iso_language`; the
Angular frontend (`FilterType.isoLanguage`) renders it with the **plain text**
filter component (`SearchTextFilterComponent`).

### `type` facet maps extra (non-DC) metadata
`searchFilterType` (index field `type`) indexes not just `dc.type` but also the
CLARIN/CMDI fields `edm.type` and
`metashare.ResourceInfo#ContentInfo.mediaType`.

### Hierarchical subject facet
`searchFilterSubjectFirstValue` is a `HierarchicalSidebarFacetConfiguration`
over `dc.subject.*` with `::` as the hierarchy splitter.

### Owning-community facet
`searchFilterItemsCommunity` (index field `items_owning_community`) facets items
by their owning community.

> Note: `searchFilterContentInOriginalBundle` (`has_content_in_original_bundle`)
> and the `original_bundle_filenames` / `original_bundle_descriptions` filters
> are **stock** DSpace 7.6.5, in `searchFilters` but the beans come from upstream.

### Browse indexes
Active indexes in `dspace.cfg`:

    webui.browse.index.1 = dateissued:item:dateissued
    webui.browse.index.2 = author:metadata:dc.contributor.*\,dc.creator:text
    webui.browse.index.3 = title:item:title
    webui.browse.index.4 = subject:metadata:dc.subject.*:text
    webui.browse.index.5 = language:metadata:local.language.name:text

- **index.5 (language)** is a CLARIN addition and browses on `local.language.name`
  (the human-readable name), whereas the search *facet* above uses
  `dc.language.iso`.
- `publisher` (index.6), `itemtype` (index.7) and `rights` (index.8) are present
  but **commented out** — intentionally disabled in CLARIN-DSpace to keep the
  browse list short.

## Gotchas

### "View More" needs the `value.toLowerCase()|||value` schema
For facet *View More* pages (`/search-filter?field=language`) the Solr display
value must keep the `value.toLowerCase()|||value` form: the part before `|||` is
the lowercased key used for case-insensitive sort/match, the part after is the
human-readable label. The named-resource-type facet values in `discovery.cfg`
(e.g. `000item\n|||\nArchived###item`) follow the same convention. Test
thoroughly when adding a new facet that needs View More.

### Item-page links need a matching filter
On the item view page, clickable metadata values (author, type, publisher,
language, subject) are rendered by `ClarinGenericItemFieldComponent`, which
builds a link of the form `/search?f.<name>=<value>,equals`. The `<name>` comes
from `convertMetadataFieldIntoSearchType()` in `clarin-shared-util.ts`, which
maps a metadata field to a **search-filter index name**:

| metadata field(s) | `f.<name>` |
|--------------------|-----------|
| `dc.contributor.author`, `dc.creator` | `author` |
| `dc.type` | `type` |
| `dc.publisher`, `creativework.publisher` | `publisher` |
| `dc.language.iso`, `local.language.name` | `language` |
| `dc.subject` | `subject` |

For such a link to actually return results, a search filter with that
`indexFieldName` must exist in `discovery.xml` **and** be listed in the relevant
configuration's `searchFilters`. So adding a new clickable item-page link is a
two-side change: add the mapping in `convertMetadataFieldIntoSearchType()` (FE)
**and** the matching filter bean (BE). (This is distinct from the stock
metadata→**browse** links handled by `ItemPageFieldComponent` via
`webui.browse.link.<n>` in `dspace.cfg`.)

## Adding a new facet/filter (quick reference)

1. Add a `DiscoverySearchFilterFacet` (or hierarchical/named variant) bean in
   `discovery.xml` mapping an `indexFieldName` to one or more `metadataFields`.
2. Reference the bean from the relevant `sidebarFacets` and/or `searchFilters`
   lists — remember there are two sets (`default` and `homepage`, see above).
3. If the facet needs *View More*, honour the `|||` display schema above.
4. If it should be clickable from the item page, add the FE mapping (see
   "Item-page links need a matching filter").
5. Reindex Solr: `dspace index-discovery -b`.

## Angular frontend

Search/browse pages route under `/search` and `/browse/:id`. Supported
front-end filter widgets: text, authority, range, hierarchy, boolean, and the
CLARIN `iso_language` type.

## Angular frontend configuration

[User Interface Configuration (DSDOC7x)](https://wiki.lyrasis.org/display/DSDOC7x/User+Interface+Configuration).

The DSpace Angular UI exposes additional settings for search and browse in `config/config.yml` (see `config/config.example.yml` in the source):

TODO: fact check / update
```yaml
browseBy:
  showThumbnails: true
  pageSize: 20

vocabularies:
  - filter: 'subject'
    vocabulary: 'srsc'
    enabled: true
```

The `vocabularies` config links a search filter field to a controlled vocabulary (authority). When enabled, searching by that filter shows a hierarchical tree-picker (using the named vocabulary — e.g. `srsc` = Swedish Research Subject Categories) instead of a plain text input. The vocabulary data is served by the DSpace REST API's `/api/submission/vocabularies` endpoint. For the full vocabulary configuration reference see the [DSpace Authority Control documentation](https://wiki.lyrasis.org/display/DSDOC7x/Authority+Control+of+Metadata+Values).
