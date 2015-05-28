# Handle server

### Verify handle server is running

The $DSPACE_INSTALLATION_DIRECTORY/handle-server should contain multiple files including `config.dct`. Verify that the java process is running

```
~# ps aux | grep handle
root      6036  0.1  2.8 1648728 59296 ?       Sl   08:42   0:01 /usr/bin/java -Xmx256m -Ddspace.log.init.disable=true -Dlog4j.configuration=log4j-handle-plugin.properties -classpath ... net.handle.server.Main /installation/handle-server
```

# Shibboleth

### Turn shibboleth debug logging on

Go to `/etc/shibboleth/shibd.logger` and turn requested DEBUG on e.g., 

```
  1 # set overall behavior
  2 log4j.rootCategory=DEBUG, shibd_log, warn_log
  3
  4 # fairly verbose for DEBUG, so generally leave at INFO
  5 log4j.category.XMLTooling.XMLObject=INFO
  6 log4j.category.XMLTooling.KeyInfoResolver=INFO
  7 log4j.category.Shibboleth.IPRange=INFO
  8 log4j.category.Shibboleth.PropertySet=DEBUG
  9
 10 # raise for low-level tracing of SOAP client HTTP/SSL behavior
 11 log4j.category.XMLTooling.libcurl=INFO
 12
 13 # useful categories to tune independently:
 14 #
 15 # tracing of SAML messages and security policies
 16 log4j.category.OpenSAML.MessageDecoder=DEBUG
 17 log4j.category.OpenSAML.MessageEncoder=DEBUG
 18 log4j.category.OpenSAML.SecurityPolicyRule=DEBUG
 19 #log4j.category.XMLTooling.SOAPClient=DEBUG
 20 # interprocess message remoting
 21 #log4j.category.Shibboleth.Listener=DEBUG
 22 # mapping of requests to applicationId
 23 log4j.category.Shibboleth.RequestMapper=DEBUG

```

# SSL certificates

Ensure that the ssl certificates are stricly valid as they are accessed from a java application that does not ignore even small glitches (`Shibboleth.sso/DiscoFeed`, `lr.statistics.api.url` in case it uses https).

 You can verify with this command
```
openssl s_client -showcerts -connect www.something.org:443
```

# Monitoring urls

Exclude traffic from specific monitoring urls from piwik (see http://piwik.org/faq/how-to/faq_80/) and from dspace by adding the ip address (range) to [ingore file](../../blob/lindat/dspace/config/spiders/ufal.ignore.txt).


# Number of Connections

db.maxconnections (local.properties) + hibernate.c3p0.max_size (hibernate.cfg.xml)  < max_connections  (postgres/postgresql.conf)

# Additional rewrites

For citation box
```
  if ($query_string ~* "format=cite_(cmdi|bibtex|html)"){
    rewrite ^/(.*)/xmlui/handle/(.*)$ https://$http_host/repository/oai/cite?metadataPrefix=%1&handle=$2? redirect;
  }
```

For metadata suggester
```
    location /repository/JSON/solr/ {
      rewrite /repository/JSON/solr/(.*) /repository/solr/search/select/?q=*:*&rows=0&facet=on&wt=json&indent=true&facet.field=$1 break;

      proxy_pass http://localhost:8088;
    }
```