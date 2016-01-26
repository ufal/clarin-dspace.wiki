# Connecting Tomcat and Apache

There are several possibilities how to connect tomcat and apache. These include

* mod_jk
* [mod_proxy_html](https://httpd.apache.org/docs/2.4/mod/mod_proxy_http.html)
* [mod_proxy_ajp](https://httpd.apache.org/docs/2.4/mod/mod_proxy_ajp.html)

The general decision maker is that if it works for you, leave it. We have ajp in tomcat configured so why not to use mod_proxy_ajp which is easier to configure than mod_jk.


# ajp + mod_proxy_ajp configuration

In apache just ProxyPass the requests (with `ajp://` or `http://` and a right port number)

sites-enabled/http-80
```
  4 <VirtualHost *:80>
  
 24     # put all to https except above
 25   RewriteRule (.*) https://%{HTTP_HOST}%{REQUEST_URI}
 
 35   ProxyRequests off
 36   ProxyTimeout 600
 37

 46   ProxyPass         /oai ajp://127.0.0.1:8009/repository/oai
 47   ProxyPassReverse  /oai http://ufal-point-dev.ms.mff.cuni.cz/oai
```

sites-enabled/https-tomcat-6

```
  4 <VirtualHost *:443>
  5
 
 40     # do not act as a proxy - 2013/02/04 - jm
 41   ProxyRequests Off
 42   ProxyTimeout 600
 43
 45   ProxyPass /secure !
 46   ProxyPass /Shibboleth.sso !
 47
 48   ProxyPass         / ajp://127.0.0.1:8009/
 49   ProxyPassReverse  / http://ufal-point-dev.ms.mff.cuni.cz/
 50

114   <LocationMatch "/.*/xmlui/shibboleth-login">
115     AuthType shibboleth
116     ShibRequireSession On
117     ShibUseHeaders On
118     require valid-user
119   </LocationMatch>
```

and in tomcat enable the AJP or HTTP connector

server.xml

```
 18 <Server port="8005" shutdown="XXX">

 43    <Connector address="127.0.0.1" port="8009" protocol="AJP/1.3" enableLookups="false" URIEncoding="UTF-8" />

 45     <Engine name="Catalina" defaultHost="localhost" jvmRoute="ajp13_worker">

 49       <Host name="localhost" appBase="webapps" unpackWARs="true" autoDeploy="true" xmlValidation="false" xmlNamespaceAware="false">
 
 84   <Context path="/repository/xmlui" docBase="/xxx/dspace-1.8.2/webapps/xmlui" reloadable="true" cachingAllowed="false" allowLinking="true" />
```


