# Description
The CLARIN-DSpace 5/7.* uses Matomo instead of Google Analytics for tracking statistics. 
It uses Matomo for tracking: 
- OAI harvesting
- Bitstream downloads

### Setting up the Matomo
- You can disable tracking Matomo statistics by setting up the property `matomo.track.enabled` to `false`

Properly which must be set in the `clarin-dspace.cfg`:
- matomo.track.enabled = true
- matomo.auth.token = <AUTH_TOKEN> // you will recieve this token after installation the Matomo
- matomo.site.id = 1
- matomo.tracker.bitstream.site_id = 1
- matomo.tracker.oai.site_id = 1