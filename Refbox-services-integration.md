## Refbox?

A box to display repository-service integration:

![](docs/images/refbox.png)

[#359](https://github.com/ufal/lindat-dspace/issues/359) [#233](https://github.com/ufal/lindat-dspace/issues/233), part of [lindat-common](https://github.com/ufal/lindat-common)

Internally it uses rest api call to obtain json such as the following (shortened...)

```
{
  "displayText": "Zeman, Daniel; Mareček, David; Mašek, Jan; Popel, Martin; Ramasamy, Loganathan; Rosa, Rudolf; Štěpánek, Jan and Žabokrtský, Zdeněk, 2015, \n  <i>HamleDT 3.0</i>, LINDAT/CLARIN digital library at Institute of Formal and Applied Linguistics, Charles University in Prague, \n  <a href=\"http://hdl.handle.net/11234/1-1508\">http://hdl.handle.net/11234/1-1508</a>.\n",
  "exportFormats": {
    "exportFormat": [...]
  },
  "featuredServices": {
    "featuredService": [
      {
        "name": "PML-TQ",
        "url": "https://lindat.mff.cuni.cz/services/pmltq/",
        "description": "Tool for searching and browsing treebanks online",
        "links": {
          "entry": [
            {
              "key": "Czech",
              "value": "https://lindat.mff.cuni.cz/services/pmltq/#!/treebank/hamledt_cs"
            },
            {
              "key": "Arabic",
              "value": "https://lindat.mff.cuni.cz/services/pmltq/#!/treebank/hamledt_ar"
            },
            ...
          ]
        }
      },
      {
        "name": "KonText",
        "url": "http://lindat.mff.cuni.cz/services/kontext",
        "description": "KonText is a basic web application for querying corpora",
        "links": {
          "entry": [
            {
              "key": "Tamil",
              "value": "http://lindat.mff.cuni.cz/services/kontext/run.cgi/first_form?corpname=hamledt_30_ta_a"
            },
            {
              "key": "Dutch",
              "value": "http://lindat.mff.cuni.cz/services/kontext/run.cgi/first_form?corpname=hamledt_30_nl_a"
            },
            ...
          ]
        }
      }
    ]
  },
  "title": "HamleDT 3.0"
}
```

There are two featured services and both of them have links (shown in the dropdown list) to subsets of the data. The available services, their url and description are defined in a configuration file. Association between an item and a service happens by adding specific metadata fields. This is possible through UI (see sections below).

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