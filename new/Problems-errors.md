# Laggy dspace
## Solr memory
DSpace uses solr for searches and for caching some data. If many users add extremely long text data or create items with extremely long descriptions (or other fields), solr might have trouble with memory and might crash.
### How to detect
DSpace appears non-functional, impossible to find communities, collections, items.. when clicking on [Catalogue](http://dev-5.pc/community-list):
![image](https://user-images.githubusercontent.com/88670521/217223557-ad66d58f-90f3-4116-96b8-764570b40458.png)

site is just loading and no results are visible

### How to check in logs (in docker)
Solr creates a file each time it crashes due to OOM (Out of Memory). It can be found by entering solr docker `docker exec -it dspacesolr /bin/bash`
and checking contents of `/var/solr/logs`. Those are OOM files with date. (Contents are not important, just check if files are present)

![image](https://user-images.githubusercontent.com/88670521/217227317-a9ec0de5-00b4-469b-a17f-fc746a9f9912.png)

Note that time might be different (wrong timezones and such) so if you know exactly when it happened, hours might be off, but minutes should be fine.


### What to do? (in docker environment)
#### Short term
Nothing. Solr will restart itself and work normally in a few tens of seconds or minutes. It might happen that it fails several times in a row for the same entry, but it will resolve the problem eventually.
#### Long term
##### Check memory
Check and/or increase memory. To check, enter solr docker `docker exec -it dspacesolr bash` and execute `solr status`
![image](https://user-images.githubusercontent.com/88670521/217224229-964141aa-9c2e-4502-b602-b0844764440a.png)

last line shows currently used memory and max memory. If it's low, it can be increased
##### Increase memory
In our case, docker-compose-rest.yml must be modified. 
https://github.com/dataquest-dev/dspace-angular/blob/bf743b702de6b09c292911d14f6771b42b37e5c9/docker/docker-compose-rest.yml#L116
Command `solr -f -m 4g` (where -m 4g is argument specifying 4GB of memory) can be modified to for example `solr -f -m 8g`. Then rerun deploy of dspace, preferably from github action on front-end repository. Similar procedure is to be expected when running outside of docker.

### FE Integration tests: http://127.0.0.1:8080/server/api/core/sites timed out on retry 6 of 5
![image](https://github.com/dataquest-dev/DSpace/assets/90026355/75120026-1615-4110-8482-036b52a0e428)
**Reason:** FE tests use database dump which is not up to date with BE docker test image.
**Solution:** You must update test BE docker - update branch `dtq-dev`

### Caused by: java.lang.NullPointerException: Cannot invoke "org.dspace.submit.factory.SubmissionServiceFactory.getSubmissionConfigService()" because the return value of "org.dspace.submit.factory.SubmissionServiceFactory.getInstance()" is null
**Check if the solr is started**

### Caused by: org.hibernate.HibernateException: Calling method 'contains' is not valid without an active transaction (Current status: MARKED_ROLLBACK)
Finally we found out what was the problem. The test `VersioningWithRelationshipsIT#test_placeRecalculationAfterDelete_complex` has some `context.commit()` calls, which set all previously fetched entities as DETACHED (e.g., Collection). And we were trying to update the Item's metadata in the `ItemServiceImpl#update` method after setting it's `owning_collection` in the `finishItem()`. Here is a moment when the error Calling method 'contains' is not valid without an active transaction (Current status: MARKED_ROLLBACK)  came. By updating Item's metadata in the `ItemServiceImpl#updatethe` Java is trying to persist Item's owning collection (because of `CascadeType.persist`), but that Collection object is already committed, therefore DETACHED. 

I'm going to fix it by moving the code where is updating Item's metadata from ItemServiceImpl#update to ItemServiceImpl#populateMetadata


# Known Errors
## Failing integration tests
- WorkspaceItemRestRepositoryIT.lookupPubmedMetadataTest is still failing in vanilla DSpace also.
- WorkspaceItemRestRepositoryIT.createPubmedWorkspaceItemFromFileTest is failing after some our change. If is run only this test it pass but if are run all tests it pass. The test fail in the `PubmedImportMetadataSourceServiceImpl.splitToRecords`, row 329, code: `OMElement element = records.getDocumentElement();`


## Angular locally, backend in docker error
Caused by node trying to go through ipv6, disable by using `NODE_OPTIONS=--dns-result-order=ipv4first` env var