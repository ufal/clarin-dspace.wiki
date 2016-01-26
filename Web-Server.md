There are many possible choices of software for this section. We\'ve always used Tomcat, at first with Apache web server, but we\'ve switched to Nginx.

The Apache setup is bit more straight forward and Shibboleth integrates nicely with it. However, we\'ve found Nginx to give better performance.

If you\'ve decided to go with Tomcat, you might find [psi-probe](https://github.com/psi-probe/psi-probe) a nice addition, or a measure how to test your setup is working fine.

## Tomcat / Apache integration

* Additional information: [Connecting Tomcat with Apache](Connecting-Tomcat-with-Apache),
[SUNScholar](http://wiki.lib.sun.ac.za/index.php/SUNScholar/Prepare_Ubuntu)

There are several ways how to connect these two, see document above or google.

## Tomcat / Nginx integration

Look at [Using-Nginx](Using-Nginx).

## HTTPS

* Additional information: google

You\'ll need to acquire a certificate and set it up in your web server.

## Rewrites

You\'ll need to set your web server with additional rewrites to by compliant with Centres\' requirements.
See them in the [checklist](Repository-Checklist#Web server rewrites/redirects)

