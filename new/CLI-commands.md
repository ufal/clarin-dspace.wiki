If not specified otherwise, `dspace` means `[dspace-installation-folder]\bin\dspace` CLI tool

# Creating users
## Normal user
`dspace user --add -m <E-MAIL> -g <FIRSTNAME> -s <SURNAME> -l en -p <PASSWORD>`

## Admin
`dspace create-administrator -e test@test.edu -f admin -l user -p admin -c en`

# Reindex OAI-PMH indexes
`dspace oai import -c`

# Reindex Solr indexes
https://wiki.lyrasis.org/display/DSDOC7x/Discovery#Discovery-DiscoverySolrIndexMaintenance

**Remove index of items which removed from the DB:**
`dspace index-discovery -c`

**Update indexes:**
`dspace index-discovery`

**Index files content:**
`dspace filter-media`
https://wiki.lyrasis.org/display/DSDOC7x/Mediafilters+for+Transforming+DSpace+Content#MediafiltersforTransformingDSpaceContent-Executing(viaCommandLine)

# Personal Access Tokens (PAT)

Generate the encryption secret required for PAT (since 2026.1):
```
/dspace/bin/dspace clarin-token -g
```
Copy the output and set it as `clarin.token.encryption.secret` in `local.cfg`.
This property **must** be set before PAT functionality will work.

In Docker:
```
docker compose -p <project_name> exec dspace /dspace/bin/dspace clarin-token -g
```

# Database

## Create database dump
`pg_dump --username "postgres" dspace > dspace-entities-[date].sql`
Without --username it will take logged in user and then it can throw access denied error.

## Connect to postgres (Docker, since 2026.1)
Since 2026.1 the postgres container no longer publishes a fixed port externally, so you can connect directly via `exec`:
```
docker compose -p <project_name> exec dspacedb psql --username=dspace
```