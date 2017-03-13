Ant version

```
ant -version
```

Postgresql version; run as user postgres, e.g.:

```
sudo -u postgres psql -c 'select version()'
```
xxx
connection test
config

jdk

```
javac -version
```

tomcat:
version
```
java -cp $(locate catalina.jar | head -n1) org.apache.catalina.util.ServerInfo
```
user
config
probe

maven:
```
mvn -version
```

other sw
```
for cmd in make wget xmllint xsltproc unzip; do which $cmd > /dev/null || echo "Please install $cmd"; done
```

Webserver:
config
ssl
shibboleth build with fcgi support for nginx
shibboleth from sources or mod-shib2
ajp

in case of nginx run
```
nginx -V
```
to determine what parameters and modules were used during compilation.
