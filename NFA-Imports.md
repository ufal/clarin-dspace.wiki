My experience with NFA (Narodní Filmový Archiv) imports.

Using [Lindat Repository Imports](https://github.com/ufal/lindat-repository-imports) tools.

## Example: Mizející řemesla

1. I've cloned the [Lindat Repository Imports](https://github.com/ufal/lindat-repository-imports) first
2. updated **fixed_subject** list in **lindat-repository-imports/NFA/transformations/transform.xslt** file:
```
    <xsl:variable name="fixed_subject">
        <xsl:choose>
            <xsl:when test="$collection='MNICHOV'">Mnichovská dohoda</xsl:when>
            <xsl:when test="$collection='GALERIE'">Galerie osobností</xsl:when>
            <xsl:when test="$collection='HEYDRICH'">Heydrichiáda</xsl:when>
            <xsl:when test="$collection='VZNIK_CSR'">Vznik ČSR</xsl:when>
            <xsl:when test="$collection='VYZNAMNE_POHRBY'">Významné pohřby</xsl:when>
            <xsl:when test="$collection='KURATORIUM'">Kuratorium</xsl:when>
            <xsl:when test="$collection='NARODNI_DIVADLO'">Národní divadlo</xsl:when>
            <xsl:when test="$collection='USPORNA_OPATRENI'">Úsporná opatření</xsl:when>
            <xsl:when test="$collection='ZDRAVOTNI_SOCIALNI'">Zdravotní a sociální péče</xsl:when>
            <xsl:when test="$collection='STAVEBNI_RUCH'">Pražský stavební ruch</xsl:when>
            <xsl:when test="$collection='NARODNI_PAMET'">Národní paměť</xsl:when>
            <xsl:when test="$collection='KVETEN_1945'">Květen 1945</xsl:when>
            <xsl:when test="$collection='MIZEJICI_REMESLA'">Mizející řemesla</xsl:when>
        </xsl:choose>
    </xsl:variable>
```
3. Original NFA format provides the list of DATA and METADATA in the following format (DATA and METADATA folders):

```
   cd /NFA/BK_2025_MIZEJICI_REMESLA
   ls DATA
      ZF0169_ID_3900243  ZF0262_ID_3900005  ZF0362_ID_3900425  ZF0411_ID_3900452  ZF0649_ID_3900674
   # each DATA folder contains two files - full video, and short preview
   ls DATA/ZF0169_ID_3900243
      3900243_3_hd-master.mov  3900243_3_NAHLED.mp4
   # the METADATA folder contains metadata files for corresponding items
   ls METADATA
      3900243.xml  3900005.xml  3900245.xml  3900425.xml  3900452.xml  3900674.xml ... (contain metadata)
```

4. Copy each metadata (xml) file from METADATA folder to corresponding DATA folder:
```
   cd /NFA/BK_2025_MIZEJICI_REMESLA 
   for i in `ls ./METADATA/390*`; do f=$(basename $i .xml); cp -v $i DATA/*$f*; done
```

5. created following exports.sh file:
```
#!/usr/bin/env bash

# location of Saxon jar file
export CP=/home/kosarko/.m2/repository/net/sf/saxon/Saxon-HE/10.3/Saxon-HE-10.3.jar
# MD_ONLY=FALSE means only the metadata will be imported, not video files
export MD_ONLY=FALSE
export DATADIR=/home/mkuchtiak/NFA/BK_2025_MIZEJICI_REMESLA/DATA
# Handle prefix for newly imported items
export PREFIX=20.500.12801
export CONTACT_PERSON="Technical;Contact;lindat@nfa.cz;Národní filmový archiv"
# this corresponds to collection ID in transform.xslt file
export COLLECTION=MIZEJICI_REMESLA
```

The used following commands to export env variables.
```
   chmod a+x exports.sh
   source ./exports.sh
```
6. I've created an import directory, by running:
```
   cd /NFA/BK_2025_MIZEJICI_REMESLA
   ~/sources/lindat-repository-imports/NFA/scripts/run.sh >/tmp/run_out.log
```
This will create the **/NFA/BK_2025_MIZEJICI_REMESLA/import** directory in the format required by import script

7. Copied the import foler (with all its subfolders) to dspace-dev machine:

On dspace-dev folder I've created new folder for mizejici_remesla import:
```
  /home/mkuchtiak/DATA/imports/nfa_mizejici_remesla/
```
Then I copied import folder to dspace-dev machine: 
```
  cd /NFA/BK_2025_MIZEJICI_REMESLA
  scp -r import mkuchtiak@10.10.51.112:/home/mkuchtiak/DATA/imports/nfa_mizejici_remesla/
```

8. Then I manually created a new [Disappearing Traditional Crafts](https://dspace-dev.ufal.mff.cuni.cz/repository/collections/be5f0322-af70-4616-a50d-f36a3d1ca0b9) collection in dspace-dev.

9. then I've exported collection id on 10.10.51.112 by:
```
export COL_ID=123456789/6141
```
and finally run the **import script** on this machine:
```
   ~/../okosarko/sources/just_for_docker/lindat/
   docker compose -p lindatrepo --env-file .env -f docker/docker-compose.yml -f docker/docker-compose-rest.yml -f docker/cli.yml run -v /home/mkuchtiak/DATA/imports/nfa_mizejici_remesla/import:/import --rm dspace-cli import -a -e kuchtiak@ufal.mff.cuni.cz -c "$COL_ID" -s /import/ -m /import/mapfile_mizejici_remesla.txt
```