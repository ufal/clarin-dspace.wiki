# Compilation and Installation of Shibboleth

## Manual Installation and Compilation Guide Shibboleth

### Prerequisities

```
sudo apt-get update

sudo apt-get install gcc

sudo apt-get install g++

sudo apt-get install libcurl4-openssl-dev

sudo apt-get install apache2-dev
```

```
#!/bin/bash

LOG4SHIB=log4shib-1.0.8

XERCES=xerces-c-3.1.1

XMLTOOLING=xmltooling-1.5.3

OPENSAML=opensaml-2.5.3

SHIBSP=shibboleth-sp-2.5.2

XMLSEC=xml-security-c-1.7.2

SHIB=shibboleth-sp-2.5.2

#Check shibboleth wiki for the latest compatible version of these headers (the latest version is currently 1.54 but that is not recommended)

BOOST_VERSION=1.52.0

BOOST_NAME=boost_$(echo $BOOST_VERSION | tr . _)


wget -O ${BOOST_NAME}.tar.bz2 "http://sourceforge.net/projects/boost/files/boost/${BOOST_VERSION}/${BOOST_NAME}.tar.bz2/download"

wget http://shibboleth.net/downloads/log4shib/latest/${LOG4SHIB}.tar.gz

wget http://apache.miloslavbrada.cz/xerces/c/3/sources/${XERCES}.tar.gz

wget http://shibboleth.net/downloads/c++-opensaml/latest/$XMLTOOLING.tar.gz

wget http://shibboleth.net/downloads/c++-opensaml/latest/$OPENSAML.tar.gz

wget http://shibboleth.net/downloads/service-provider/latest/$SHIBSP.tar.gz

wget http://mirror.switch.ch/mirror/apache/dist/santuario/c-library/$XMLSEC.tar.gz

export SHIB_HOME=/opt/shibboleth-sp

INSTALLATION=${SHIB_HOME}

read -p "Everything has been downloaded?"

rm /etc/shibboleth

if [ 0 -eq 0 ]

then

    tar xvjf ${BOOST_NAME}.tar.bz2

    #No need to compile

    export BOOST_ROOT=$(pwd)/$BOOST_NAME

fi

if [ 0 -eq 0 ]

then

    tar xvfz ${LOG4SHIB}.tar.gz

    cd ${LOG4SHIB}

    ./configure --prefix=$SHIB_HOME --disable-static --disable-doxygen

    make

    make install

    read -p "Ok?"

    cd ..

fi

if [ 0 -eq 0 ]

then

    tar xvfz $XERCES.tar.gz

    cd $XERCES

    ./configure --prefix=$INSTALLATION --enable-netaccessor-socket

    make

    make install

    read -p "Ok?"

    cd ..

fi

if [ 0 -eq 0 ]

then

    tar xvfz $XMLSEC.tar.gz

    cd $XMLSEC

    ./configure --prefix=$SHIB_HOME --without-xalan --disable-static --with-xerces=$INSTALLATION

    make

    make install

    read -p "Ok?"

    cd ..

fi

if [ 0 -eq 0 ]

then

    tar xvfz $XMLTOOLING.tar.gz

    cd $XMLTOOLING

    ./configure --prefix=$SHIB_HOME --with-boost=$BOOST_ROOT --with-log4shib=$SHIB_HOME --with-xerces=$SHIB_HOME  --with-xmlsec=$SHIB_HOME -C

    make

    make install

    read -p "Ok?"

    cd ..

fi

if [ 0 -eq 0 ]

then

    #aptitude install libboost1.53-dev

    tar xvfz $OPENSAML.tar.gz

    cd $OPENSAML

    ./configure --prefix=$SHIB_HOME --with-boost=$BOOST_ROOT --with-log4shib=$SHIB_HOME --with-xerces=$SHIB_HOME --with-xmlsec=$SHIB_HOME --with-xmltooling=$SHIB_HOME -C

    make

    make install

    cd ..

fi

tar xvfz $SHIBSP.tar.gz

cd $SHIBSP

#Know version of your apache (13, 20, 22)

./configure --prefix=$SHIB_HOME --with-boost=$BOOST_ROOT --with-log4shib=$SHIB_HOME --with-xerces=$SHIB_HOME --with-xmlsec=$SHIB_HOME --with-xmltooling=$SHIB_HOME --with-saml=$SHIB_HOME --enable-apache-22 --disable-odbc -C

make

make install

cd ..

echo " ================== WHAT TO DO NEXT ? ======================"

echo " ADD FOLLOWING FILE: TO ADD"

echo " Add into /etc/apache2/httpd.conf :"

echo "# <UFAL>"

echo "Include $INSTALLATION/etc/shibboleth/apache22.config"

echo "# </UFAL>"

echo "Or modify one of your enabled sites according to that file."

echo " Modify $INSTALLATION/etc/shibboleth/shibboleth2.xml and $INSTALLATION/etc/shibboleth/attribute-map.xml appropriately following instructions of your federation!"

read -p "Ok?"

#cd ..
```

Add to /etc/apache2/envvars



```
# <UFAL>

## Path to the installation

export SHIB_HOME=/opt/shibboleth-sp

export LD_LIBRARY_PATH=${SHIB_HOME}/libexec:${SHIB_HOME}/lib

export LD_LIBRARY_PATH

# </UFAL>

```

## Automatic installation using apt-get (Ubuntu, 14.04)



Installing libapache2-mod-shib2 creates the necessary configuration files (shibboleth2.xml) and should enable shib2 apache module

## Automatic installation using yum



Be careful with arch and OS version (use lsb_release -a etc.)



```
yum install mod_ssl

wget http://download.opensuse.org/repositories/security://shibboleth/RHEL_6/security:shibboleth.repo -P /etc/yum.repos.d

yum install shibboleth.x86_64

```


* then in httpd.conf: UseCanonicalName On, set ServerName

* ensure that https can be used and test https://localhost/Shibboleth.sso/Status

* basically if you install mod_ssl and include the ssl.conf it should work (the certificate is automatically created)



### log in dspace 



* ensure that the paths are correct e.g., /var/log/shibboleth to see this in dspace control panel

* ensure that debug loggin is switched on shibd.log to debug

* ensure that the directory is accessible by tomcat /var/log/shibboleth does not need to be (+x +r needs to be added)



## Registering as SP



* check that https://localhost/Shibboleth.sso/Status is working

* follow https://wiki.shibboleth.net/confluence/display/SHIB2/NativeSPGettingStarted

** change entityId

** follow https://wiki.shibboleth.net/confluence/display/SHIB2/MetadataForSP

* ensure that the Shibboleth.sso/Metadata is available and that /Status is *not* available

* follow https://wiki.shibboleth.net/confluence/display/SHIB2/NativeSPApplication

* you should have added metadataproviders

* *be sure to change the metadata.xml to include also contact information etc* like in e.g., https://engine.surfconext.nl/authentication/sp/metadata





### Based on



* http://technical.bestgrid.org/index.php/Installing_a_Shibboleth_2.x_SP

* https://wiki.shibboleth.net/confluence/display/SHIB2/NativeSPLinuxRPMInstall

* https://wiki.surfnetlabs.nl/display/surfconextdev/My+First+SP+-+Shibboleth


# Problems



## Unknown cipher in list: ALL:!aNULL:!LOW:!EXPORT:!SSLv2



* incorrect libcurl, see http://shibboleth.net/pipermail/users/2012-September/005949.html or https://wiki.shibboleth.net/confluence/display/SHIB2/NativeSPLinuxRH6





```
2012-09-21 12:17:11 ERROR XMLTooling.libcurl.InputStream : error while

> fetching https://metadata-server/metadata.xml: (59) Unknown cipher in list: ALL:!aNULL:!LOW:!EXPORT:!SSLv2
```

put

```
 LD_LIBRARY_PATH=/opt/shibboleth/lib64:$LD_LIBRARY_PATH
```

into /etc/init.d/shibd



## No names in DiscoFeed



See #682 namely the part about legacyOrgNames



## Unable to locate a SAML 2.0 ACS endpoint to use for response.



Check shibboleth2.xml for md:AssertionConsumerService, check if those are correct



## Error from IdP Discovery Service [" + sender + "]:



check aai_config.js there's a comment about trusted SPs



## Missing IDPs in the UI



DSpace must be able to connect to Shibboleth.sso/DiscoFeed (watch for trusted certificates if running on https)



## Updates on ufal- machines



Officialy there are no deb packages, there is something by switch federation and something in ubuntu repos but both need >= 13.04



Compile as above. The last step might show the following warning (the compilers are the same on ufal-point-dev)

```
==================================================================

WARNING: You have chosen to compile Apache-2.2 modules with a different

         compiler than the one used to compile Apache.



    Current compiler:      gcc

   Apache's compiler:      x86_64-linux-gnu-gcc



This could cause problems.

==================================================================

```


Point the link /opt/shibboleth-sp to new version.



Optionally `ln -s /opt/shibboleth-sp/etc/shibboleth /etc/shibboleth` (and for logs)





(Update aliases for shib logo and css in apache if not using dspace for displaying shiberrors)



*INIT NEW GIT REPO* at least in config dir



### Configuration



*DON'T forget to turn on debug logging in shibd.logger* (for control panel) and also add these to shibboleth2.xml



```
    <OutOfProcess logger="shibd.logger"/>

 

    <InProcess logger="native.logger"/>
```


You can take the logger settings and attribute map from the older version (syslog.logger, native.logger, attribute-map.xml). Ufal-point also contains metadata template with prefilled contacts etc. - configuration must know about this file if you want these added in the /Metadata.
