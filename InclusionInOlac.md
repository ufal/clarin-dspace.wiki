Inclusion In OLAC
=================

In CLARIN-DSpace v7 the OLAC metadata format and OAI description files are **pre-configured**. The steps below describe the files involved and what to customise for your repository.

## 1. OAI description files

Open `dspace/config/modules/oai.cfg`. The description files are already registered:

    oai.description.file.0 = ${dspace.dir}/config/crosswalks/oai/description.xml
    oai.description.file.1 = ${dspace.dir}/config/crosswalks/oai/description-olac.xml

TODO: No need to customize here, customize in `local.cfg` also update the mention below.

Customise the `description.*` properties in the same file to match your repository:

    description.archiveURL = http://lindat.cz/
    description.participant.name = Name Surname
    description.institution = Institute of Formal and Applied Linguistics
    description.institutionURL = http://ufal.mff.cuni.cz
    description.shortLocation = Prague, Czech Republic
    description.location = Malostranské náměstí 25,118 00 Prague, Czech Republic
    description.synopsis = http://lindat.cz
    description.access = https://lindat.mff.cuni.cz/repository/static/about
    description.archivalSubmissionPolicy = https://lindat.mff.cuni.cz/repository/static/about

## 2. description-olac.xml

The file `dspace/config/crosswalks/oai/description-olac.xml` uses property placeholders that are resolved from `oai.cfg`:

    <olac-archive type="institutional" currentAsOf="${description.currentAsOf}"
             xmlns="http://www.language-archives.org/OLAC/1.1/olac-archive"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xsi:schemaLocation="http://www.language-archives.org/OLAC/1.1/olac-archive
             http://www.language-archives.org/OLAC/1.1/olac-archive.xsd">
          <archiveURL>${description.archiveURL}</archiveURL>
          <participant name="${description.participant.name}"
             email="${help.mail}" role="repository manager"/>
          <institution>${description.institution}</institution>
          <institutionURL>${description.institutionURL}</institutionURL>
          <shortLocation>${description.shortLocation}</shortLocation>
          <location>${description.location}</location>
          <synopsis>${description.synopsis}</synopsis>
          <access>${description.access}</access>
          <archivalSubmissionPolicy>${description.archivalSubmissionPolicy}</archivalSubmissionPolicy>
    </olac-archive>

## 3. description.xml

The file `dspace/config/crosswalks/oai/description.xml` similarly uses OAI properties:

    <oai-identifier xmlns="http://www.openarchives.org/OAI/2.0/oai-identifier"
        xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
        xsi:schemaLocation="http://www.openarchives.org/OAI/2.0/oai-identifier
        http://www.openarchives.org/OAI/2.0/oai-identifier.xsd">
        <scheme>oai</scheme>
        <repositoryIdentifier>${oai.identifier.prefix}</repositoryIdentifier>
        <delimiter>:</delimiter>
        <sampleIdentifier>${oai.sample.identifier}</sampleIdentifier>
    </oai-identifier>

## 4. OLAC format in xoai.xml

The OLAC metadata format is already registered in `dspace/config/crosswalks/oai/xoai.xml`. The relevant sections are:

In the `<Contexts>` block (default context):

    <Format ref="olac" />

And the format definition in the `<Formats>` block:

    <Format id="olac">
        <Prefix>olac</Prefix>
        <XSLT>metadataFormats/olac.xsl</XSLT>
        <Namespace>http://www.language-archives.org/OLAC/1.1/olac.xsd</Namespace>
        <SchemaLocation>http://www.language-archives.org/OLAC/1.1/</SchemaLocation>
    </Format>

The XSLT stylesheet is located at `dspace/config/crosswalks/oai/metadataFormats/olac.xsl`.


