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

### Matomo installation
Matomo is listening on the port `8135` (it is defined in the `matomo-w-db.yml`), so you can reach Matomo page on the e.g., `localhost:8135`.
1. Step - next
2. Step - just check it and if everything is OK - next
3. You have to set up database user - he's credentials are defined in the `matomo-w-db.yml` as default values of the properties: `MATOMO_DATABASE_USERNAME`, `MATOMO_DATABASE_PASSWORD`, `MATOMO_DATABASE_DBNAME` 
![image](https://user-images.githubusercontent.com/90026355/235616128-77cdd8d5-1225-4ab7-9ffd-f2f393055a67.png)

