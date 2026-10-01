# Common Citation framework for CLARIN repositories and VLO
_(proposal)_


## Summary
The goal of this proposal is to create a specification for handling citation metadata in CLARIN repositories. The specification only relies on the fact that all CLARIN B-centre repositories provide "human access to language resources/services and their metadata" and that is in practice realised as HTML pages for the resources. ([Checklist for CLARIN B-Centres, v. 7.4.1](http://hdl.handle.net/11372/DOC-78), section 6.d). 

## Content of the citations (what metadata must be included)
As for the content of _what attributes to export_, the [CLARIN Data Citation Guidelines](https://office.clarin.eu/v/CE-2025-2608-CLARIN-data-citation-guidelines.pdf) capture it. In short: 
  -  Author: The creator or editor of the dataset (typically persons, but can also be a group
or an organization)
  - Title: Name of the dataset
  - Date: Year of addition to the repository
  - Repository: The CLARIN repository that makes the dataset available
  - PID

## Form (how to do it)
We propose a recommendation to add item metadata in 3 different formats into the HTML source of the item web page served by the repository.

1) Google Scholar format (HTML `<meta />` elements)
   – in DSpace supported by default
2) Google Datasets format 
   - `ld+json`
   - see https://github.com/ufal/clarin-dspace/issues/878; 
     - implemented in CLARIN-DSpace v5, regression in v7, currently not supported
3) CSL JSON for bibliographic managers, exporting to other formats, and formating citations

## CSL JSON discussion
[Citation Style Language](https://citationstyles.org) is a de facto standard solution for formating citations and bibliographies in the web. It is used by dozens of tools, services and libraries, and their repository provides 10,000+ [citation styles](https://github.com/citation-style-language/styles). Technically the CSL consists of a CSL JSON data format for the citation data, and citation styles that are used by a javascript library to format the citations. There are also libraries providing export from CSL JSON into many other bibliographic formats. We propose that all CLARIN repositories, and also VLO would support all of the following 3 functionalities based on inclusion of the CSL JSON format.

### 1. providing formated citations

CSL project provides thousands of citation styles, and also javascripts that allow transforming the JSON metadata into formated citations. Dozens of web-based projects like Mendeley, CitacePro, RefWorks, CrossRef, or Zenodo repository are using this approach. 

### 2. exporting metadata in other bibliographic formats

There are several projects (citeproc-js, Citation.js, ad.) that provide import / export of other bibliographic formats. That means that CLARIN would not need to discuss whether we'll support traditional `bibtex` format via the `@misc` type for datasets, or rather the newer `biblatex` with less compatibility, but with support for `@dataset` type. Rather the CSL JSON would allow by integration of an appropriate library to export many bibliographic formats. 

### 3. direct use of the CSL JSON in the web page by web browser plugins

Several web-based bibliographic services like Mendeley or Zotero provide browser plug-ins that simplify adding a user-found resource on the web into the user's bibliographic library. When the web page includes metadata directly in CSL JSON the browser plug-in doesn't try to analyse the HTML to identify the metadata attributes, but takes the ready-made bibliographic record directly. 

This would ensure that users of such services will have ideally simplified 1-click access to highest quality metadata of any resources in CLARIN repositories and VLO.

## status of `dataset` type support
Zotero now supports explixit `@dataset` type (see the end of https://forums.zotero.org/discussion/63616/new-citation-type-research-data-dataset), but how well it is supported in all export formats and citation styles has to be investigated. 

For support of the approach outlinesd in this proposal in CLARIN-DSpace see https://github.com/ufal/clarin-dspace/issues/567.

## Comments
I am not sure how to add a comment, I hope this format is ok (@mmatthiesencsc)

I would like to understand whether we should, and if yes, how we can integrate Signposting's "cite-as" relation.

