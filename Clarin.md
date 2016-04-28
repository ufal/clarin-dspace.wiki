## Machine readable PIDs specified with PID@format=cmdi or accepted content

You can handle it in redirects, see
```
147                 # handle cmdi requests with redirects
148                 RewriteCond %{HTTP_ACCEPT} (.*xml.cmdi.*)
149                 RewriteRule ^(.*)/xmlui/handle/(.*)$ https://%{HTTP_HOST}$1/oai/request?verb=GetRecord&metadataPrefix=cmdi&identifier=oai:%{HTTP_HOST}:$2 [L,R=301]
150                 RewriteCond %{QUERY_STRING} format=cmdi [NC]
151                 RewriteRule ^(.*)/xmlui/handle/(.*)$ https://%{HTTP_HOST}$1/oai/request?verb=GetRecord&metadataPrefix=cmdi&identifier=oai:%{HTTP_HOST}:$2 [L,R=301]
1
```
or for nginx
```

  if ($http_accept ~ "(.*xml.cmdi.*)"){
    rewrite ^/(.*)/xmlui/handle/(.*)$ https://$http_host/repository/oai/cite?metadataPrefix=cmdi&handle=$2? redirect;
  }

  if ($query_string ~* "format=cmdi"){
    rewrite ^/(.*)/xmlui/handle/(.*)$ https://$http_host/repository/oai/cite?metadataPrefix=cmdi&handle=$2? redirect;
  }
```

You can check it using

```
http://hdl.handle.net/11234/1-1548@format=cmdi

curl -L -H "Accept: application/x-cmdi+xml"  https://lindat.mff.cuni.cz/repository/xmlui/handle/11234/1-1548
```

