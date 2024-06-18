## Multiple instances running on [dev-5.pc](http://dev-5.pc/info)

Listed [HERE](https://github.com/dataquest-dev/kb/blob/main/devops.md#dev-5).

### Creating new deployment
When creating new deployment, `deploy.yml` in angular repo must be modified.
<pre>
name: Deploy DSpace

on:
  workflow_dispatch:

jobs:
  deploy:
    runs-on: dspace-dep-1
    steps:
      - uses: actions/checkout@v3
        with:
          submodules: false
      - name: deploy
        run: |
          cd $GITHUB_WORKSPACE/build-scripts/run/
          pwd

          touch .env.dev-5 || true
          echo DSPACE_REST_HOST=dev-5.pc > .env.dev-5
          echo REST_URL=http://dev-5.pc:808<b>xxx</b>/server >> .env.dev-5
          echo UI_URL=http://dev-5.pc:8<b>xxx</b> >> .env.dev-5
          echo DSPACE_REST_IMAGE=dataquest/dspace:dspace-7_x >> .env.dev-5
          echo DOCKER_OWNER=dataquest >> .env.dev-5
          ## echo NODE_ENV="development" >> .env.dev-5
          echo DSPACE_UI_IMAGE="dataquest/dspace-angular:dspace-7_x" >> .env.dev-5
          echo INSTANCE=<b>xxx</b> >> .env.dev-5
          echo DSPACE_VER="dspace-7_x" >> .env.dev-5

          export ENVFILE=$(pwd)/.env.dev-5
          ./start.sh dspace-<b>xxx</b>

</pre>

All bold **xxx** must be replaced by one number (REST_URL, UI_URL, INSTANCE, ./start.sh dspace-XXX). Tested only with the same number, so for example 2.
Then nginx on dev-5.pc must be modified. Currently just ports 82, 85, 86 are prepared. In default config (`/etc/nginx/sites-enabled/default`)

Also `erase_db.yml` action must be modified, namely INSTANCE in the beginning and branch ref in the request to issue redeploy at the end.

<pre> 
name: Erase database

on:
  workflow_dispatch:

jobs:
  restart_db:
    env: 
      <b>INSTANCE: 2</b>
    runs-on: dspace-dep-1
    steps:
      - uses: actions/checkout@v3
        with:
          submodules: false
      - name: stop and remove containers
        run: |
          docker stop dspacedb$INSTANCE dspace$INSTANCE dspace-angular$INSTANCE
          docker rm dspacedb$INSTANCE dspace$INSTANCE dspace-angular$INSTANCE
      - name: remove volumes
        if: '!cancelled()'
        run: |
          docker volume rm dspace-${{env.INSTANCE}}_pgdata dspace-${{env.INSTANCE}}_assetstore

      - name: redeploy
        if: '!cancelled()'
        run: |
          curl -H "Accept: application/vnd.github.everest-preview+json" \
          -H "Authorization: token ${{ secrets.DEPLOY_DEV5_GH_ACTION_DISPATCH }}" \
          --request POST \
          https://api.github.com/repos/dataquest-dev/\
          dspace-angular/actions/workflows/deploy.yml/dispatches \
          --data "{\"ref\":\"refs/<b>name-of-the-branch-e-g-dtq-dev</b>\"}"
</pre>

Docker images action, currently in file `docker.yml` must be updated. Branch should be modified accordingly, both in frontend and backend, just like in previous file

```
- name: redeploy
        if: '!cancelled()'
        run: |
          curl -H "Accept: application/vnd.github.everest-preview+json" \
          -H "Authorization: token ${{ secrets.DEPLOY_DEV5_GH_ACTION_DISPATCH }}" \
          --request POST \
          https://api.github.com/repos/dataquest-dev/\
          dspace-angular/actions/workflows/deploy.yml/dispatches \
          --data "{\"ref\":\"refs/your-branch-name\"}"
```

## Importing data to dev-5
If you want to import data to dev-5, first you need erased database. 
Go to dspace-angular repo, click Actions, select Erase Database and dispatch the run.

![image](https://github.com/dataquest-dev/DSpace/assets/88670521/7053f5a9-c733-4ae1-b7a5-fb0b114bccdc)


Note, this assumes running dspace on dev-5. If it is not running, first dispatch deploy dspace
Also note that things take time. 2 or 3 minutes should suffice in each case...

Then you can import from python api. Since we want to import sensitive data, that cannot be uploaded
anywhere, data import must run locally. Download dspace python api project, set `data_import_location`
in `const.py` and run in Docker like usual. 

## Maintain postgres
### Connect to DB
sudo docker exec -it <CONTAINER_NAME> bash



psql -U dspace -p 543 <INSTANCE>
### Stop DB
docker exec -it --user postgres <CONTAINER_ID> bash
### Create DB
docker exec -it <CONTAINER_ID> createdb --username=dspace --owner=dspace --encoding=UNICODE dspace
### Create extension
docker exec -it 72849f84e051 psql --username=dspace dspace -c "CREATE EXTENSION pgcrypto;"
### Run psql command in the docker
docker exec -it <CONTAINER_ID> psql -U dspace -d postgres -c "DROP DATABASE dspace;
### Connect to the dspace database
docker exec -it <CONTAINER_ID> psql -U dspace -d dspace bash
### Select from dspace database
docker exec -it <CONTAINER_ID> psql -U dspace -d dspace -c "SELECT * FROM handle" -p <PORT>
### Restart sequence (start counting from 1)
docker exec -it <CONTAINER_ID> psql -U dspace -d dspace -c "ALTER SEQUENCE <SEQUENCE_NAME> RESTART WITH 1;"
docker exec -it <CONTAINER_ID> psql -U dspace -d dspace -c "UPDATE <TABLE_NAME> SET <ID_COLUMN>=nextval('<SEQUENCE_NAME>');"
### Generate dump
sudo docker exec dspacedb8 pg_dump -U dspace -p 5438 -d dspace > dspace_dump_9.2._imported.sql
### Import dump
sudo docker exec -i dspacedb6 sh -c 'psql -U dspace -p 5436 -d dspace' < dump.sql
### Connect to debug directly on dev-5
It is possible to allow debug connection to dev-5. 
It is necessary to issue command 

`sudo docker exec -d dspace /usr/local/tomcat/bin/redebug.sh` 

on dev-5 ssh command line.
Then it is possible to connect with following configuration:
![image](https://user-images.githubusercontent.com/88670521/220859449-d43c89a1-484e-468c-b4ae-1c85d533ed13.png)
After finishing debugging, issue command

`sudo docker exec -d dspace /usr/local/tomcat/bin/undebug.sh` 

to forbid debugging connections.

Note: Please wait between issuing commands for redebug and undebug at least for a minute or ensure through `docker logs dspace` that server is running, before issuing the commands. 

## Set up nginx
### 8443
`/opt/dockerized-nginx-with-shibboleth/nginx/conf/templates/default.conf.template` 
```
 location /server/ {
        include proxy_params;
        client_max_body_size ${NGINX_MAX_BODY_SIZE};

        ## Timeout ##
        proxy_connect_timeout 6000;
        proxy_send_timeout 6000;
        proxy_read_timeout 6000;
        send_timeout 6000;

        proxy_pass http://tomcat;
    }
```
`sudo docker restart dockerized-nginx-with-shibboleth-nginx-1`
### 82, 85, 86
`/etc/nginx/nginx.conf` 