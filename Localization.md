The following sections describe steps that need to be taken in order to provide the repository in a different language. Basically the changes that were done in [#459](/ufal/lindat-dspace/pull/459) and [0e1454](/ufal/lindat-dspace/commit/0e1454f387d37d69fb2b71a29e3bf1a7b48a304e) minus the work in *.java and *.xsl files which internationalized missed strings.

To jump start the translations it's worth checking whether upstream dspace was translated into the target language. See [dspace-xmlui-lang](https://github.com/DSpace/dspace-xmlui-lang/tree/master/src/main/webapp/i18n) project and/or [DSpace I18n support page](https://wiki.duraspace.org/pages/viewpage.action?pageId=19006307).

## Configuration
Start witch setting supported.locales in local.properties, eg. `supported.locales = en, cs`.

## Translating UI
Most of the UI strings are located in messages.xml file, you'll need to provide your own translation of this file, name it messages_LOC.xml where LOC is the supported locale you've added in the previous step. You can start by copying [[messages.template]] into [dspace/modules/xmlui/src/main/webapp/i18n](/ufal/lindat-dspace/tree/lindat/dspace/modules/xmlui/src/main/webapp/i18n)

The rest of the UI strings are in javascript files, currently each of the files carries its dictionary. Search for i18n.load and provide your own translation either replace the old ones or add a new i18n.load("LOC"... call the files can be [[overlaid|Overlays]].
```
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/dragndrop.js
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/fileupload.js
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/bootstrap/js/ufal.min.js
```

 Potrebujes messages https://github.com/ufal/lindat-dspace/blob/227cb6d923a44c78489c03e85610e81a8251cda6/dspace/modules/xmlui/src/main/webapp/i18n/messages_cs.xml. Obcas je mozny odpichnout se od neceho v https://github.com/DSpace/dspace-xmlui-lang/tree/master/src/main/webapp/i18n (ale neda se to rozumne "overlaynout" takze nakopirovat a pozmenit  dle potreb). Potrebujes pridat slovniky do .js (napr https://github.com/ufal/lindat-dspace/pull/459/files#diff-71deb263ce4444075851a970f9e41abeR17)

+ jestli maj zmeny v input_forms oproti nasemu, bude potreba customizovat messages (oboje)

## Translating static content
statickych strankach e.g., deposit (edited)

## Flags
kde su napr. vlajocky 

vlajecky jsou momentalne zadratovany v lindat-common https://github.com/ufal/lindat-dspace/pull/459/files#diff-5ef3950b78d9022fd7a023e84d598a62R432, ale vlajecky jsou to nejmensi.

## Deposition license
ako aktualne pouzivame deposition license

[2:11] 
kde je schovana?

[2:11] 
a co alternative_..

https://github.com/ufal/lindat-dspace/pull/491 licence je popsana tady, odkud se bere alternativni je nastavitelny, muze to byt v gitignore. a jinak messages a podobny by klidne mohli udelat pr a muze to byt v lindat branch

## Issues