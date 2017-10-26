In addition to the standard faceted search the Search field also accepts Lucene syntax for advanced features.

### Example 1: 
`field_resource_available` field contains value "No" and at the same time the `dc.source.uri` field (which is displayed in Simple View as "Project URL" is not filled in (the metadata attribute is not present).
```lucene
"field_resource_available:No"  AND -dc.source.uri:[* TO *]
```