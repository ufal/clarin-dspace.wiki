# License

If a file is taken from clarin, please include license like this:

```
/**
 * The contents of this file are subject to the license and copyright
 * detailed in the LICENSE and NOTICE files at the root of the source
 * tree and available online at
 *
 * http://www.dspace.org/license/
 */


/* Created for LINDAT/CLARIAH-CZ (UFAL) */
```

Later we will be able to modify it, if need be.


# Access 

## Reindex github action

When items are added and one needs them in OAI, when database must be migrated or solr indexes discovered, github action can be used:

It is in dspace-angular repository. It is called __Reindex dev-5__ and only has _workflow_dispatch_ so it can only be triggered manually, here:

![image](https://user-images.githubusercontent.com/88670521/185371733-67281e06-50cd-4262-93aa-586c05fd9c54.png)


## Docker on [dev-5.pc](http://dev-5.pc/)

### Github actions
Root for github actions is _/opt/actions-runner-dq-1/\_work/_

Root for deploy dspace action is _/opt/actions-runner-dq-1/\_work/dspace-angular/dspace-angular/build-scripts/run_

### Container names
Most important container is named _dspace_
To log in to it, use `[sudo] docker exec -it dspace /bin/bash`

#### Create big file in tomcat
After logging in to dspace container according to abovementioned, go to _/usr/local/tomcat/temp_ and then call `fallocate`:

```
cd /usr/local/tomcat/temp
fallocate -l 5G big_file.txt
```

When uploading this file thru GUI, (as specified [here](For-Users#Uploading-files-which-are-bigger-than-maximum-upload-size)) use path `/usr/local/tomcat/temp/big_file.txt`

## Accounts on [dev-5.pc](http://dev-5.pc/)

### Admin:
Name: test@test.edu
Password: admin

### User:
Name: user@test.edu
Password: user