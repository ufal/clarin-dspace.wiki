# Description
The CLARIN-DSpace 5/7.* uses Matomo instead of Google Analytics for tracking statistics. 
It uses Matomo for tracking: 
- OAI harvesting
- Bitstream downloads

### Setting up the Matomo
- You can disable tracking Matomo statistics by setting up the property `matomo.track.enabled` to `false`

**Properties which must be set in the `clarin-dspace.cfg`:**
- matomo.track.enabled = true
- matomo.auth.token = <AUTH_TOKEN> // you will recieve this token after installation the Matomo
- matomo.site.id = 1
- matomo.tracker.bitstream.site_id = 1
- matomo.tracker.oai.site_id = 1

**You must set Matomo API URL in the Spring Bean** - update the file `core-services.xml`, check: https://github.com/dataquest-dev/DSpace/pull/182/files#diff-39dd93aab2debd41b09d0508a15179c528a2a71a07b47f692ea5aec8c256935eR157 

### How to run Matomo
**By the Docker**:
- You can use `dspace-angular/matomo-w-db.yml`
- Run docker by the command `docker-compose --env-file $ENVFILE -p dq-d7 -f docker/matomo-w-db.yml up`
- You can override default Matomo Docker envs in you `$ENVFILE`

