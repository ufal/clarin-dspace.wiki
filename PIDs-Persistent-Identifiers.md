> 📝 **This page needs a review** A mix of policy, configuration and LINDAT specific things

# Persistent identifiers

We summarise policies and our usage of PIDs below. See also the [Handle Server](Handle-Server) page for setting up the CNRI Handle Server.

## What should a PID be resolved to (bits, web page, metadata)?

By default to a landing page (web page), where a user can read more information on the data (metadata) and download the data (if possible). With a specific query, resolve for "pure metadata". That is supposed to be mainly for automation. 

## Technical details

* https://lindat.mff.cuni.cz/repository/handle/11858/00-097C-0000-0022-AAF5-B
  * has this PID: 11858/00-097C-0000-0022-AAF5-B 
  * which can be accessed through a handle http proxy http://hdl.handle.net/11858/00-097C-0000-0022-AAF5-B 
    * (see http://hdl.handle.net/11858/00-097C-0000-0022-AAF5-B?noredirect)
* asking directly for cmdi http://hdl.handle.net/11858/00-097C-0000-0022-AAF5-B@format=cmdi 
  * (see http://hdl.handle.net/11858/00-097C-0000-0022-AAF5-B@format=cmdi?noredirect) 
    * which points to https://lindat.mff.cuni.cz/repository/handle/11858/00-097C-0000-0022-AAF5-B?format=cmdi
    * and that is redirected to https://lindat.mff.cuni.cz/repository/oai/request?verb=GetRecord&metadataPrefix=cmdi&identifier=oai:lindat.mff.cuni.cz:11858/00-097C-0000-0022-AAF5-B

# Should it point to a state in time or can it change (what about new versions, new formats)?

PID should point to a state of data in time. "Data" here means primarily the abstract information, so a trivial change in format is OK. A non-trivial format change is borderline and it is better to assign it a new PID. A format change that changes the information in data, like exporting PDT 2.5 from PML to CoNLL format (that can only store a subset of the information) clearly requires a new PID.

## Who should be able to change the actual data where a PID points to?

Only repository administrators. Persistency is very important. That being said not all changes are equal and maybe submitters (and definitely Editors) could add new files (like readmes, documentation) and change metadata. Submitters' changes should still go to through the Editors.

We should also simplify creating new versions (derived records) from existing records (and specify the relation of records by dc.relation: subset, version-of, supersedes, etc.).

## What should be the granularity (file, submissions, word, it depends)?

Submission. This way submitters can decide the granularity. They submit (and describe) what should be preserved with PID (a corpus, a sub-corpus of an existing corpus, one document, or even a special sentence).  

PIDs could be used also for pointing to words in a corpus, for instance, but there are significantly more effective ways to do it.


# Handle subsystem in CLARIN-DSpace v7

The handle subsystem has been carried over to DSpace 7 and extended with REST API endpoints and an Angular-based administration UI.

## EPIC PID service integration

CLARIN-DSpace supports registering handles through an external EPIC PID service (v2). The integration is implemented in `PIDServiceEPICv2` (in `dspace-api`, package `org.dspace.handle`), which communicates with the EPIC REST API using HTTP (GET/POST/PUT/DELETE) with Basic authentication.

The service type and credentials are configured in `clarin-dspace.cfg`:

```properties
# PID service – only "epic" and "epic2" are supported; use "epic2" for EPIC v2
lr.pid.service.type = epic2
lr.pid.service.url = https://handle.gwdg.de/pidservice/
lr.pid.service.user =
lr.pid.service.pass =
```

TODO: rephrase and mention https://github.com/ufal/clarin-dspace/issues/1270
When `lr.pid.resolvemetadata` is `true` (the default), the **local** handle server plugin (`HandlePlugin`) retrieves item metadata from DSpace and includes it in the handle record. This config applies only to locally-hosted handles; EPIC handles are managed exclusively via `PIDServiceEPICv2` which does not consult this flag.

```properties
lr.pid.resolvemetadata = true
```

The EPIC handle management UI is available in the Angular frontend at `/epic-handle-table` (admin-only). It allows browsing, creating, editing, and deleting EPIC PIDs by prefix.

![EPIC handle table](docs/images/Epic_Handles.png)

> The screenshot above is illustrative — it shows the empty EPIC table layout (no handles), just to convey the rough look of the admin UI.

## Per community handle prefix

Functionality to define different handle prefixes for different communities was added. This can be useful for instance in case of merging multiple repositories into one, where the former repositories are transformed into communities.

Configuration is in `clarin-dspace.cfg`. Each community is identified by its UUID (use `*` for the default). Multiple lines can be added:

```properties
# per community pid configurations for pid prefixes of the format:
# community=<community UUID>,prefix=<prefix>,alternative_prefixes=<pipe separated list>,type=<local|epic>,canonical_prefix=<URL of handle>,subprefix=<subprefix>
# community=<community UUID> is required
# multiple configurations can be added using a new configuration line
# default configuration should have asterisk as the community ID
# subprefix is only used for local handles
lr.pid.community.configurations = community=*, prefix=123456789, type=local, canonical_prefix=http://hdl.handle.net/, subprefix=1
lr.pid.community.configurations = community=47501cdc-e2eb-44e5-85e0-89a31dc8ceee, prefix=123456789, type=local, canonical_prefix=http://hdl.handle.net/, subprefix=2
```

Each community can specify its own EPIC prefix in `lr.pid.community.configurations`. However, the EPIC API credentials (`lr.pid.service.user`/`lr.pid.service.pass`) are currently shared regardless of prefix.

The `subprefix` keyword is optional and can be used to generate prefixes of the form: &lt;prefix&gt;/&lt;subprefix&gt;-&lt;handle&gt;.

Additional handle-related settings in `dspace.cfg`:


`handle.additional.prefixes` and `handle.plugin.checknameauthority = false` are only necessary when the local handle server must serve handles from multiple prefixes (e.g. after merging two repositories, each with its own prefix). For a single-prefix deployment these two settings can be omitted.

TODO: fact check
The `community=*` entry serves as the catch-all fallback configuration, applied to any community (including newly-created ones) that does not have a specific entry in `lr.pid.community.configurations`.

In LINDAT/CLARIN project the following subprefixes are used for new items starting from June 17th, 2014:

| Subprefix | Description           |
|-----------|-----------------------|
| 1         | Common submissions    |
| 5         | Weblicht Web Services |
| 6         | Demos                 |

## External handles

New functionality to store links to external resources in the handle table (so called External handles) was added. It is now possible to have records that do not point to an object in the database, but rather to some defined absolute URL. 

This serves for two main purposes:

* it can be used as a mean to point multiple handles at the same record if needed (for instance if an item is a duplicate of some existing item and has to be deleted or if the handle prefix changes, but old handles should remain resolvable)
* it can be used to point to external non data entities such as services


Table handle was extended by adding new url column:
```
                 Table "public.handle"
      Column      |          Type           | Modifiers 
------------------+-------------------------+-----------
 handle_id        | integer                 | not null
 handle           | character varying(256)  | 
 resource_type_id | integer                 | 
 resource_id      | integer                 | 
 url              | character varying(2048) | 
```

The following record is an example of an external handle pointing at an external resource:

```
 handle_id |             handle             | resource_type_id | resource_id |                                     url                                     
-----------+--------------------------------+------------------+-------------+-----------------------------------------------------------------------------
       288 | 11234/5-CESILKO-URL            |                  |             | https://lindat.mff.cuni.cz/services/rest/cesilko/translate
```

The following record is an example of an external handle pointing at an existing handle:

```
 handle_id |             handle             | resource_type_id | resource_id |                                     url                                     
-----------+--------------------------------+------------------+-------------+-----------------------------------------------------------------------------
       123 | 11858/00-097C-0000-0001-4870-7 |                  |             | http://hdl.handle.net/11858/00-097C-0000-0001-4877-A
```

## Changing handle prefix

Although a tool for changing handle prefix already existed in DSpace as a command line tool (`bin/dspace`), the functionality was reimplemented and corrected and a GUI was added to facilitate this task and prevent user made mistakes. Old handles are preserved in item metadata and if needed the old handles are archived i.e. preserved in handle table but pointed to new handles via the external handle functionality mentioned above.

In the Angular UI the "Change Handle Prefix" form is available under `/handle-table/change-handle-prefix`.

## REST API endpoints

The v7 backend exposes the following REST endpoints for handle management:

| Endpoint | Description |
|----------|-------------|
| `GET /api/core/handles` | List all handles (paginated) |
| `GET /api/core/handles/{id}` | Get a single handle by database ID |
| `POST /api/core/handles` | Create a new handle |
| `PATCH /api/core/handles/{id}` | Update an existing handle |
| `POST /api/core/epichandles/{prefix}` | Create an EPIC handle (admin) |
| `GET /api/services/handles/magic` | List "magic" external handles |
| `POST /api/services/handles` | Create/shorten an external handle |
| `PUT /api/services/handles` | Update an external handle |

## Admin UI for managing handles

The handle administration UI is part of the Angular frontend and is restricted to site administrators. It provides pages for browsing handles, creating and editing external handles, and changing the handle prefix.

Frontend routes (admin-only):

| Route | Page |
|-------|------|
| `/handle-table` | Handle listing with search and pagination |
| `/handle-table/new-handle` | Create a new external handle |
| `/handle-table/edit-handle` | Edit an existing handle |
| `/handle-table/change-handle-prefix` | Change the global handle prefix |
| `/epic-handle-table` | EPIC PID listing by prefix |
| `/epic-handle-table/new-epic-handle` | Create a new EPIC PID |
| `/epic-handle-table/edit-epic-handle` | Edit an existing EPIC PID |

Screenshot of listing of existing handles:

![Listing](docs/images/Handles.png)

Screenshot of form for changing handle prefix:

![Change handle prefix](docs/images/Change_Handle_Prefix.png)

Screenshot of form for editing external handle:

![Edit handle](docs/images/Edit_Handle.png)
