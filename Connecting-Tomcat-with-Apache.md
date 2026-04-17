> ⚠️ **This page documents DSpace v5 and is kept for reference only.** For current docs, see the [Home](Home) page.

# Connecting Tomcat and Apache

There are several possibilities how to connect tomcat and apache. These include

* mod_jk
* [mod_proxy](https://httpd.apache.org/docs/2.4/mod/mod_proxy.html)
  * [mod_proxy_http](https://httpd.apache.org/docs/2.4/mod/mod_proxy_http.html)
  * [mod_proxy_ajp](https://httpd.apache.org/docs/2.4/mod/mod_proxy_ajp.html)

mod_proxy (_ajp or _http) is easier to configure than mod_jk. We describe it below briefly.


# Configuration with mod_proxy

In apache it's just the matter of using ProxyPass (with either `ajp://` or `http://` and a right port number, these depend on what you configure in tomcat). Let's use ajp. Below the minimum configuration is shown, note there will be other configuration in thath file (eg. enabling shibboleth), also you should make oai available through http, so you also need to add ProxyPass to your :80 VirthualHost.

sites-enabled/https

```
<VirtualHost *:443>
...
 ProxyRequests Off
 ProxyTimeout 600

 ProxyPass         / ajp://127.0.0.1:8009/
 ProxyPassReverse  / http://ufal-point-dev.ms.mff.cuni.cz/
...
```

In [tomcat](http://tomcat.apache.org/tomcat-8.0-doc/config/index.html) `server.xml` enable the [AJP Connector](http://tomcat.apache.org/tomcat-8.0-doc/config/ajp.html) (or [HTTP Connector](http://tomcat.apache.org/tomcat-8.0-doc/config/http.html)). Example configuration of tomcat usually has a HTTP Connector available on port 8080 and AJP on 8009. Your server.xml should contain lines simmilar to these below.


Top level server element.
```
<Server port="8005" shutdown="XXX">
```

AJP Connector listening on port 8009.
```
<Connector address="127.0.0.1" port="8009" protocol="AJP/1.3" enableLookups="false" URIEncoding="UTF-8" />
```

```
<Engine name="Catalina" defaultHost="localhost" jvmRoute="ajp13_worker">
```

Default host allows loading of webapps (manager, probe) from webapps directory (relative to CATALINA_BASE)
```
<Host name="localhost" appBase="webapps" unpackWARs="true" autoDeploy="true" xmlValidation="false" xmlNamespaceAware="false">
```

A context for each of the webapps that's part of the repository ([details](https://github.com/ufal/lindat-dspace/wiki/Installation#update-tomcat-configuration))
```
<Context path="/repository/xmlui" docBase="/xxx/dspace-1.8.2/webapps/xmlui" reloadable="true" cachingAllowed="false" allowLinking="true" />
```


