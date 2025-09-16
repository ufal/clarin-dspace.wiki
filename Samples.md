# lindat `.env` file

This is a sample `.env` as currently (2025-09-16) used on lindat production machine.
Don't mind the `DSPACE_VER`, `DOCKER_OWNER` and `DSPACE_*_IMAGE` variables too much (they are there to test upcoming releases from dataquest and/or apply hotfixes). Most deployments will default to what's in [Installation](NewInstallation)

The URLs are `https://lindat.mff.cuni.cz/repository/` for the UI and `https://lindat.mff.cuni.cz/repository/server` for the REST API. There's a `HOST_IP` as the machine where the docker host sites is a different machine than the one with nginx server.

```
INSTANCE=0
DSPACE_HOST=lindat.mff.cuni.cz
DSPACE_VER=lindat-2025.07.16502729677
DSPACE_SSL=true


DOCKER_OWNER=dataquest
DSPACE_UI_IMAGE=${DOCKER_OWNER}/dspace-angular:$DSPACE_VER
DSPACE_REST_IMAGE=ufal/dspace:1f2eb0a31cada0d641585448dbaffc9b9056617a

DSPACE_REST_PORT=443

DSPACE_REST_NAMESPACE=/repository/server
DSPACE_UI_NAMESPACE=/repository/


REST_URL=https://${DSPACE_HOST}${DSPACE_REST_NAMESPACE}
UI_URL=https://${DSPACE_HOST}${DSPACE_UI_NAMESPACE}

HOST_IP=10.10.51.174
```

