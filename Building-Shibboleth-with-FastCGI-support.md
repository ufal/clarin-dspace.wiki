# Building Shibboleth SP

Compilation of Shibboleth is a tedious but well [documented on Shibboleth wiki](https://wiki.shibboleth.net/confluence/display/SHIB2/NativeSPLinuxSourceBuild)

Run `./configure` script `--with-fastcgi` to implement FastCGI support required by Nginx.

For the compilation you will need `boost` header files and `libfcgi`. On Ubuntu/Debian installed with:

```shell
sudo apt-get install libfcgi-dev libboost-all-dev
```

These are roughly the commands that get you quickly from ShibbolethSP sources to ShibbolethSP running application:

* The expected installation directory is `/opt/shibboleth-sp-fastcgi`
* NOTE: Links may be broken (Fix them by editing the wiki)
* DO NOT copy the commands blindly

See [this gist](https://gist.github.com/vidiecan/d32d079b72d91adb9c11) for compilation script.

```shell
#!/bin/bash
# https://github.com/ufal/lindat-dspace/wiki/Building-Shibboleth-with-FastCGI-support
# ensure the versions are still latest

sudo apt-get install libfcgi-dev libboost-all-dev

INSTALLDIR=/opt/shibboleth-sp-fastcgi

function get {
  local dirname=$1
  local version=$2
  local url=$3
  local archive="$dirname-$version.tar.gz"

  if [ ! -d "$dirname" ]; then
    wget -O "$archive" "$url$archive"
    tar -xzvf "$archive"
    mv `tar -ztf "$archive" | head -n 1` "$dirname.$version"
        ln -s $dirname.$version $dirname
    rm "$archive"
  fi
}
                                                                    
get log4shib 1.0.9 http://shibboleth.net/downloads/log4shib/latest/ 
get xerces-c 3.1.2 http://mirror.hosting90.cz/apache/xerces/c/3/sources/
get xml-security-c 1.7.3 http://mirror.hosting90.cz/apache/santuario/c-library/
get xmltooling 1.5.6 http://shibboleth.net/downloads/c++-opensaml/latest/
get opensaml 2.5.5 http://shibboleth.net/downloads/c++-opensaml/latest/
get shibboleth-sp 2.5.5 http://shibboleth.net/downloads/service-provider/latest/


function compile {
	local dirname=$1
	local config=$2
	
	cd $dirname
	./configure $config
	make
	sudo make install
	cd ..
}

compile log4shib "--disable-static --disable-doxygen --prefix=$INSTALLDIR"
compile xerces-c "--disable-netaccessor-libcurl --prefix=$INSTALLDIR"
compile xmltooling "--without-xalan --disable-static \
  --with-log4shib=$INSTALLDIR \
  --prefix=$INSTALLDIR"
compile xml-security "--without-xalan --disable-static \
  --with-xerces=$INSTALLDIR \
  --prefix=$INSTALLDIR"
compile xmltooling "--with-log4shib=$INSTALLDIR --prefix=$INSTALLDIR -C"
compile opensaml "--with-log4shib=$INSTALLDIR --prefix=$INSTALLDIR -C"
compile shibboleth-sp "--with-log4shib=$INSTALLDIR \
  --prefix=$INSTALLDIR \
  --with-fastcgi"
```

Congratulation you have compiled and installed your own Shibboleth SP.