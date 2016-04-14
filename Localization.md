### Configuration
 a potrebujes nastavit config (nejaky detaily jsou k tomu v https://github.com/ufal/lindat-dspace/pull/459)

###Translating UI
messages template
js:
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/dragndrop.js
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/js/fileupload.js
./dspace-xmlui/src/main/webapp/themes/UFAL/lib/bootstrap/js/ufal.min.js

 Potrebujes messages https://github.com/ufal/lindat-dspace/blob/227cb6d923a44c78489c03e85610e81a8251cda6/dspace/modules/xmlui/src/main/webapp/i18n/messages_cs.xml. Obcas je mozny odpichnout se od neceho v https://github.com/DSpace/dspace-xmlui-lang/tree/master/src/main/webapp/i18n (ale neda se to rozumne "overlaynout" takze nakopirovat a pozmenit  dle potreb). Potrebujes pridat slovniky do .js (napr https://github.com/ufal/lindat-dspace/pull/459/files#diff-71deb263ce4444075851a970f9e41abeR17)

+ jestli maj zmeny v input_forms oproti nasemu, bude potreba customizovat messages (oboje)

###Translating static content
statickych strankach e.g., deposit (edited)

###Flags
kde su napr. vlajocky 

vlajecky jsou momentalne zadratovany v lindat-common https://github.com/ufal/lindat-dspace/pull/459/files#diff-5ef3950b78d9022fd7a023e84d598a62R432, ale vlajecky jsou to nejmensi.

###Deposition license
ako aktualne pouzivame deposition license

[2:11] 
kde je schovana?

[2:11] 
a co alternative_..

https://github.com/ufal/lindat-dspace/pull/491 licence je popsana tady, odkud se bere alternativni je nastavitelny, muze to byt v gitignore. a jinak messages a podobny by klidne mohli udelat pr a muze to byt v lindat branch

###Issues