This page describes how to deploy and run clarin-dspace 7+ (DSpace backend and Angular frontend) behind Nginx with Shibboleth (SAML) login. Nginx routes the requests as shown below.

```mermaid
flowchart LR
    browser([Browser]) -- HTTPS --> nginx[Nginx]
    nginx -- "/" --> ui["Angular frontend"]
    nginx -- "/server/" --> rest["DSpace backend"]
    nginx -- "/Shibboleth.sso" --> resp["shibresponder<br/>FastCGI"]
    nginx -. "/shibauthorizer<br/>internal, login only" .-> authz["shibauthorizer<br/>FastCGI"]
    resp --- shibd[(shibd)]
    authz --- shibd
```

# Building Nginx

Two modules are required. Both are compiled statically into the Nginx binary (`--add-module`):
- `nginx-http-shibboleth`: Shibboleth support, https://github.com/nginx-shib/nginx-http-shibboleth
- `headers-more`: clearing of Shibboleth headers ([[see below|[Using-Nginx#shibboleth](https://github.com/ufal/clarin-dspace/wiki/Using-Nginx/see%20below)]]), version 0.33 or newer, https://github.com/openresty/headers-more-nginx-module

Documentation: [[nginx-http-shibboleth](https://github.com/nginx-shib/nginx-http-shibboleth/blob/master/CONFIG.rst)](https://github.com/nginx-shib/nginx-http-shibboleth/blob/master/CONFIG.rst) (including installation) and [[Building nginx from Sources](https://nginx.org/en/docs/configure.html)](https://nginx.org/en/docs/configure.html).

Example build (requires the zlib, PCRE2 and OpenSSL development packages, e.g. `apt install zlib1g-dev libpcre2-dev libssl-dev`):

```
./configure --prefix=/opt/nginx --with-http_ssl_module \
    --add-module=/path/to/nginx-http-shibboleth --add-module=/path/to/headers-more-nginx-module
make
```

# Installing Nginx

```
sudo make install
```

Nginx is installed in `/opt/nginx`. To add it to `$PATH`, create a symlink to the executable at `/usr/sbin/nginx`. The Debian layout with the configuration in `/etc/nginx` is also possible (e.g. `--sbin-path=/usr/sbin/nginx --conf-path=/etc/nginx/nginx.conf`).

Run Nginx as a systemd service or equivalent (a unit that starts `/opt/nginx/sbin/nginx`):

```
sudo systemctl start|stop|restart nginx
```

This build is not updated by the package manager; rebuild it for each Nginx security release.

# Example configuration

Part of the `server` block (`...` stands for your usual settings; paths are examples):

```nginx
server {
  listen 443 ssl;
  server_name repository.example.org;
  ...                                    # ssl_certificate, ssl_certificate_key, client_max_body_size, ...

  # Angular frontend
  location / {
    ...
  }

  # DSpace backend; clears Shibboleth headers (see Shibboleth below)
  location /server/ {
    include shibboleth_clear_headers;
    include proxy_params;
    proxy_pass http://127.0.0.1:8080;
    ...

    # protected path, nested so it inherits shibboleth_clear_headers above
    location /server/api/authn/shibboleth {
      include shibboleth_auth;
      include proxy_params;
      proxy_pass http://127.0.0.1:8080;
    }
  }

  # FastCGI authorizer, invoked by shib_request
  location = /shibauthorizer {
    internal;
    include fastcgi_params;
    fastcgi_pass unix:/opt/shibboleth-sp-fastcgi/shibauthorizer.sock;
  }

  # FastCGI responder
  location /Shibboleth.sso {
    include fastcgi_params;
    fastcgi_pass unix:/opt/shibboleth-sp-fastcgi/shibresponder.sock;
  }

  # Resources for the Shibboleth error pages
  location /shibboleth-sp/ {
    alias /opt/shibboleth-sp-fastcgi/share/shibboleth/;
  }
}
```

- `proxy_params` passes the original host name, client address and scheme to the backend. Nginx packages on Debian/Ubuntu provide this file; for a source build create it next to `nginx.conf` with `proxy_set_header Host $host;`, `proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` and `proxy_set_header X-Forwarded-Proto $scheme;`. Included files are relative to the directory of `nginx.conf`.
- `server_name` must match `<Host name>` in the RequestMapper ([[see below|[Using-Nginx#shibboleth](https://github.com/ufal/clarin-dspace/wiki/Using-Nginx/see%20below)]]), and the socket paths must match the Supervisor configuration.
- Tomcat, Solr and Node must not be reachable from outside; a direct request bypasses Nginx.
- Header clearing applies only to requests that pass through these locations; any component that forwards client requests to Tomcat directly (e.g. the frontend's server-side rendering) must use the public backend URL through Nginx instead.

# [Supervisor](http://supervisord.org/)

[Supervisor](http://supervisord.org/) runs and monitors these processes:
- the Shibboleth SP daemon `shibd`
- the FastCGI programs `shibauthorizer` and `shibresponder`

Example `/etc/supervisor/conf.d/shib_fastcgi.conf`:

```ini
[program:shibboleth]
command=/opt/shibboleth-sp-fastcgi/sbin/shibd -F -f
stdout_logfile=/var/log/supervisor/shibd.log
stderr_logfile=/var/log/supervisor/shibd.error.log

[fcgi-program:shibauthorizer]
command=/opt/shibboleth-sp-fastcgi/lib/shibboleth/shibauthorizer
socket=unix:///opt/shibboleth-sp-fastcgi/shibauthorizer.sock
socket_owner=www-data:www-data
socket_mode=0660
user=www-data
stdout_logfile=/var/log/supervisor/shibauthorizer.log
stderr_logfile=/var/log/supervisor/shibauthorizer.error.log

[fcgi-program:shibresponder]
command=/opt/shibboleth-sp-fastcgi/lib/shibboleth/shibresponder
socket=unix:///opt/shibboleth-sp-fastcgi/shibresponder.sock
socket_owner=www-data:www-data
socket_mode=0660
user=www-data
stdout_logfile=/var/log/supervisor/shibresponder.log
stderr_logfile=/var/log/supervisor/shibresponder.error.log
```

`socket_owner` must be the user the Nginx workers run as (`user` in `nginx.conf`; a source build defaults to `nobody`).

# Shibboleth

`shib_request /shibauthorizer` asks the Shibboleth SP whether a request may pass; the RequestMapper in `shibboleth2.xml` decides whether a session is required. The module adds the SP attributes as request headers but does not remove headers sent by the client, so a client could forge them. Therefore use two files:
- `shibboleth_clear_headers` removes these headers. Put it in the `location /server/` that proxies to the DSpace backend; a location nested inside it (the protected path) inherits it. Nginx uses only one location per request and does not inherit between sibling locations, so a separate top-level location that also reaches Tomcat (e.g. `/oai`) needs its own `include`. Alternatively, place the `include` at the `server` level so every location inherits it.
- `shibboleth_auth` performs the `shib_request`. Include it in the protected location.

Clear the SP headers, every attribute in your `attribute-map.xml` and every header DSpace reads.

shibboleth_clear_headers:
```
# Shibboleth SP headers (the wildcard requires headers-more 0.33 or newer)
more_clear_input_headers 'Shib-*' 'Auth-Type' 'Remote-User';

# Attribute headers: every id and alias in attribute-map.xml and every header DSpace reads
more_clear_input_headers 'affiliation' 'assurance' 'cn' 'displayName' 'eduPersonOrgUnitDN' 'eduPersonStudyiProgramme' 'eduPersonStudySubject' 'entitlement' 'eppn' 'givenName' 'mail' 'o' 'ou' 'pairwise-id' 'persistent-id' 'sn' 'subject-id' 'telephoneNumber' 'unscoped-affiliation';
```

shibboleth_auth:
```
shib_request /shibauthorizer;
shib_request_use_headers on;
```

Users authenticate through `[dspace.server.url]/api/authn/shibboleth` (the Angular UI sends them there); this is the location to protect. Keep the following Nginx defaults: `underscores_in_headers off` and `ignore_invalid_headers on`.

With Nginx the session is required by the RequestMapper in shibboleth2.xml (child of `<SPConfig>`, before `<ApplicationDefaults>`); there are no Apache directives such as `ShibRequireSession`. Replace the existing `<RequestMapper>` (only one is allowed) and require the session on the login path:

```xml
<RequestMapper type="XML">
    <RequestMap>
        <Host name="repository.example.org">
            <Path name="server/api/authn/shibboleth" authType="shibboleth" requireSession="true"/>
        </Host>
    </RequestMap>
</RequestMapper>
```

`Host name` is the Nginx `server_name`; on a port other than 443 add `scheme="https" port="..."` to `<Host>`. `Path name` has no leading slash and includes the DSpace path prefix, if any (e.g. `repository/server/api/authn/shibboleth`). Restart shibd after making changes.