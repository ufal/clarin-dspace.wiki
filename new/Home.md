Welcome to the DSpace wiki!

[//]: # (This should be comment)

Contents:
- [Users](#Users)
- [Developers](#Developers)
- [[Installation]]
- [List of guides](#about-the-composition-of-this-project)

# Users
If you are interested in using dspace, check out [the part of wiki for users](wiki/For-Users).

# Developers
Check out [[Developing frontend]] and [[Developing-backend]] and [[Developing dev-5]]


# About the composition of this project
Dspace consists of several parts. First of all it is
- Dspace backend (this repo) 
- [Dspace frontend](https://github.com/dataquest-dev/dspace-angular)

Both of those parts have installation and usage manual in this wiki in [[Installation]]

Then there is [Python REST API](https://github.com/dataquest-dev/dspace-python-api). It can be used for
data import to running dspace, tests and in general any interaction with running DSpace instance.
It uses [DSpace Python REST Client Library](https://github.com/the-library-code/dspace-rest-python)
created for Vanilla DSpace.

Extensive instructions are written in [README of that project](https://github.com/dataquest-dev/dspace-python-api#readme).
However, short instructions for import follow:
- update `const.py` and `import_db_const.py` with proper paths, passwords etc.
- manually copy `assetstore` folder into new dspace installation under `<docker-installation-folder>\assetstore` (usually `/dspace/assetstore`).
- use `docker build -t dspace_import . && docker run --name dspacedataimport dspace_import` to run data pump.

# Tasks that could be used in smoke tests:

This list is basically a filtered version of https://wiki.lyrasis.org/display/DSDOC7x/Command+Line+Operations#CommandLineOperations-Generaluse
 
All commands are used as first argument of `./dspace` script, e.g. `./dspace checker`
 
## Good candidates:
- [checker](https://wiki.lyrasis.org/display/DSDOC7x/Validating+CheckSums+of+Bitstreams): Run the checksum checker
- [cleanup](https://wiki.lyrasis.org/display/DSDOC7x/Storage+Layer): Remove deleted bitstreams from the assetstore
- create-administrator: Create a DSpace administrator account (see [Installing DSpace](https://wiki.lyrasis.org/display/DSDOC7x/Installing+DSpace))
- [curate](https://wiki.lyrasis.org/display/DSDOC7x/Curation+Tasks): Perform curation tasks on DSpace objects
- [database](https://wiki.lyrasis.org/display/DSDOC7x/Database+Utilities): Perform various tasks / checks of the DSpace database
- dsprop: View the value of a DSpace property from any configuration file (see [Configuration Reference]- (https://wiki.lyrasis.org/display/DSDOC7x/Configuration+Reference))
- dsrun: Run a (DSpace) Java class directly (used mainly for test purposes)
- [export](https://wiki.lyrasis.org/display/DSDOC7x/Importing+and+Exporting+Items+via+Simple+Archive+Format): Export items or collections
- [filter-media](https://wiki.lyrasis.org/display/DSDOC7x/Mediafilters+for+Transforming+DSpace+Content): Perform the media filtering to extract full text from documents and to create thumbnails
- generate-sitemaps: Generate search engine and html sitemaps (see [Search Engine Optimization](https://wiki.lyrasis.org/display/DSDOC7x/Search+Engine+Optimization))
- harvest: Manage the OAI-PMH harvesting of external collections (see [OAI](https://wiki.lyrasis.org/display/DSDOC7x/OAI) harvesting docs)
- import: Import items into DSpace (see [Importing and Exporting Items via Simple Archive Format](https://wiki.lyrasis.org/display/DSDOC7x/Importing+and+Exporting+Items+via+Simple+Archive+Format))
- [index-discovery](https://wiki.lyrasis.org/display/DSDOC7x/Discovery): Update [Discovery](https://wiki.lyrasis.org/display/DSDOC7x/Discovery) (Solr) search and browse Index
- itemupdate: Item update tool for altering metadata and bitstream content in items (see [Updating Items via Simple Archive Format](https://wiki.lyrasis.org/display/DSDOC7x/Updating+Items+via+Simple+Archive+Format))
- [make-handle-config](https://wiki.lyrasis.org/display/DSDOC7x/Command+Line+Operations#): Run the handle server simple setup command
- [metadata-export](https://wiki.lyrasis.org/display/DSDOC7x/Batch+Metadata+Editing): Export metadata for batch editing
- [metadata-import](https://wiki.lyrasis.org/display/DSDOC7x/Batch+Metadata+Editing): Import metadata after batch editing
- [oai](https://wiki.duraspace.org/display/DSDOC6x/OAI+2.0+Server#OAI2.0Server-OAIManager(SolrDataSource)): OAI script manager
process-cleaner: Delete old Processes from the system
- registry-loader: Load entries into a registry (see [Metadata and Bitstream Format Registries](https://wiki.lyrasis.org/display/DSDOC7x/Metadata+and+Bitstream+Format+Registries))
- structure-builder: Build DSpace community and collection structure (see [Exporting and Importing Community and Collection Hierarchy](https://wiki.lyrasis.org/display/DSDOC7x/Exporting+and+Importing+Community+and+Collection+Hierarchy))
- [update-handle-prefix](https://wiki.lyrasis.org/display/DSDOC7x/Command+Line+Operations#): Update handle records and metadata when moving from one Handle prefix to another
- [user](https://wiki.lyrasis.org/display/DSDOC7x/Managing+User+Accounts):  Create, List, Update, Delete EPerson (user) records
- [validate-date](https://wiki.lyrasis.org/display/DSDOC7x/Development+Tools+Provided+by+DSpace):  Test date-time format rules
- [version](https://wiki.lyrasis.org/display/DSDOC7x/Troubleshooting+Information): Show DSpace version and other troubleshooting information

## Can be used but not relevant for us:
- classpath: Calculate and display the DSpace classpath
- [index-authority](https://wiki.duraspace.org/display/DSDOC6x/ORCID+Integration#ORCIDIntegration-Importingexistingauthors&keepingtheindexuptodate): import authorities and keep SOLR authority index up to date
- [sub-daily](https://wiki.lyrasis.org/display/DSDOC7x/Email+Subscriptions): Send daily subscription notices
- [rdfizer](https://wiki.lyrasis.org/display/DSDOC7x/Linked+%28Open%29+Data): tool to convert contents to RDF

## Hard to use in dev environment:
- [bitstore-migrate](https://wiki.lyrasis.org/display/DSDOC7x/Storage+Layer#StorageLayer-MigrateBitStores): Migrate all files (bitstreams) from one assetstore (bitstore) to another
- [checker-emailer](https://wiki.lyrasis.org/display/DSDOC7x/Validating+CheckSums+of+Bitstreams): Send emails related to the checksum checker
- [community-filiator](https://wiki.lyrasis.org/display/DSDOC7x/Managing+Community+Hierarchy): Tool to manage community and sub-community relationships
- [migrate-embargo](https://wiki.lyrasis.org/display/DSDOC7x/Embargo#Embargo-Pre-3.0EmbargoMigrationRoutine): Embargo manager tool used to migrate old version of Embargo to the new one included in dspace3
- [embargo-lifter](https://wiki.lyrasis.org/display/DSDOC7x/Pre-3.0+Embargo+Lifter+Commands): Pre DSpace 3.0 embargo manager tool used to check, list and lift embargoes
- [read](https://wiki.lyrasis.org/display/DSDOC7x/Executing+streams+of+commands) : execute a stream of commands from a file or pipe
- [test-email](https://wiki.lyrasis.org/display/DSDOC7x/Command+Line+Operations#): Test the DSpace email server settings are OK

# Undecided:
- [doi-organiser](https://wiki.lyrasis.org/display/DSDOC7x/DOI+Digital+Object+Identifier#DOIDigitalObjectIdentifier-CommandLineInterface): Transmit information about DOIs to the registration agency.
- [packager](https://wiki.lyrasis.org/display/DSDOC7x/Importing+and+Exporting+Content+via+Packages): Execute a packager

