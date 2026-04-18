# Search, browse & filters 

Few notes about what/where is searched and how to configure it.

## Solr

`SolrServiceImpl` creates all the Solr documents for the `search` core. It adds a field for each metadata record and other fields based on facet/filter configuration.

For more details see the
[DSpace Discovery documentation](https://wiki.lyrasis.org/display/DSDOC7x/Discovery).

### (advanced) search

This applies to what you type in the search box. By default all metadata fields are in the search index. Module-level settings live in `[dspace]/config/modules/discovery.cfg` (Solr URL, fulltext char limit, projection fields, etc.).
To exclude a metadata field from the search index, add it to the `toIgnoreMetadataFields` map in the `defaultConfiguration` bean in `[dspace]/config/spring/api/discovery.xml`. For ITEMS, `dc.description.provenance` is already excluded there by default. Add any additional fields to the `<list>` under the ITEM entry in that map.

### facets and filters

Facets and filters are configured as Spring beans in `[dspace]/config/spring/api/discovery.xml`. Each filter bean maps an index field name to one or more metadata fields and is then referenced in the `defaultConfiguration` bean (or a context-specific configuration such as `homepageConfiguration`).

The default sidebar facets are: author, subject, rights, language, type, content-in-original-bundle, entity-type, and items-community. Additional search filters (title, publisher, file name/description, relation filters, etc.) are also defined in the same file.

TODO: describe in more detail
For the facet "View More" functionality (`/search-filter?field=language`), it is still necessary to maintain the value schema (`value.toLowerCase()|||value`). This is Solr's display-value format: the part before `|||` is the lowercased value used for case-insensitive sorting/matching, and the part after is the human-readable display label shown in the UI. Test thoroughly when adding a new facet type.

## Browse

In the Angular frontend the browse pages are available under **Browse → All of the Repository**.

Browse indexes are configured in `[dspace]/config/dspace.cfg`. The current active indexes are:

    webui.browse.index.1 = dateissued:item:dateissued
    webui.browse.index.2 = author:metadata:dc.contributor.*\,dc.creator:text
    webui.browse.index.3 = title:item:title
    webui.browse.index.4 = subject:metadata:dc.subject.*:text
    webui.browse.index.5 = language:metadata:local.language.name:text

Browse indexes for publisher (`index.6`), itemtype (`index.7`), and rights (`index.8`) are commented out in `[dspace]/config/dspace.cfg` — intentionally omitted in CLARIN-DSpace to keep the browse list focused.

Details at the
[DSpace Browse documentation](https://wiki.lyrasis.org/display/DSDOC7x/Browse) and the
[Browse Index Configuration reference](https://wiki.lyrasis.org/display/DSDOC7x/Configuration+Reference#ConfigurationReference-BrowseIndexConfiguration).

## Angular frontend configuration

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

Search and browse page components are routed under `/search` and `/browse/:id`. Filter types supported by the frontend include: text, authority, range, hierarchy, boolean, and ISO-language.