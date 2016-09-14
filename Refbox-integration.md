## Refbox?

A box to display repository-service integration:

![](docs/images/refbox.png)

[#359](https://github.com/ufal/lindat-dspace/issues/359) [#233](https://github.com/ufal/lindat-dspace/issues/233), part of [lindat-common](https://github.com/ufal/lindat-common)

## Basic configuration
in local metadata registry (where kontext and pmltq are in featured.services above)

174 local.featuredService.kontext Links to data in kontext

175 local.featuredService.pmltq Links to data in PML-TQ

```
###############
#
# featured services config
#
###############
featured.services = pmltq,kontext
featured.service.kontext.fullname = KonText
featured.service.kontext.url = http://lindat.mff.cuni.cz/services/kontext
featured.service.kontext.description = KonText is a basic web application for querying corpora
featured.service.pmltq.fullname = PML-TQ
featured.service.pmltq.url = https://lindat.mff.cuni.cz/services/pmltq/
featured.service.pmltq.description = Tool for searching and browsing treebanks online
```


## UI

there's a group with permission to manage...

## Adding new service

example...