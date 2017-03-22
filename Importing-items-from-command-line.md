## Command(s)
```
bin/dspace import -a -e USER_EMAIL -c COLLECTION_HANDLE -s /tmp/import -m /tmp/mapfile
```
* `/tmp/mapfile` is an output file that'll be created
* `/tmp/import` is a directory with structure described below

## Directory structure
At the moment this is pure [Simple Archive Format](https://wiki.duraspace.org/display/DSDOC5x/Importing+and+Exporting+Items+via+Simple+Archive+Format). Create the structure by hand or explore [this tool](https://wiki.duraspace.org/display/DSPACE/Simple+Archive+Format+Packager)

```
$ ls -R /tmp/import/
/tmp/import/:
1

/tmp/import/1:
contents         license.txt  metadata_local.xml
dublin_core.xml  Makefile     moses.ini
```

## Required metadata
* for licensing to work put `dc.rights.uri`, `dc.rights` and `dc.rights.label` in your `dublin_core.xml`
  * these should match license uri, license name and license label of a defined license
* you'll want `dc.title` and `dc.type`