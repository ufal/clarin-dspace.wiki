# Faster build after failure

When there is error during build (e.g. checkstyle error), build can be resumed after fixing mistakes, just as maven states itself:
![image](https://user-images.githubusercontent.com/88670521/178671395-8227d229-f4c3-4875-ab4f-adc83ea40ec6.png)


therefore use 
`mvn install -rf :name-of-project-failed` 

# Skip checking of licensing headers
`-Dlicense.skip` 

# Skip checkstyle
`-Dcheckstyle.skip`

# Non stop on failure
`-fae`

# Import brackets
InteliJ autogenerate import as `import {something} from ..` but DSpace has imports divided by space like `import { something } from ..`. To change this automatic generation follow this settings: 
![image](https://user-images.githubusercontent.com/90026355/191485196-888323db-33b6-4c85-967e-0dc1a9cac6e6.png)

# Translation messages handling (en.json5)
https://wiki.lyrasis.org/pages/viewpage.action?pageId=117735441#DSpace7TranslationInternationalization(i18n)Localization(l10n)-Syncingexistingtranslationswithchangestoen.json5

# How to get one record in OAI-PMH
http://dev-5.pc:88/server/oai/request?verb=GetRecord&metadataPrefix=oai_dc&identifier=oai:dev-5.pc:11372/LRT-492
