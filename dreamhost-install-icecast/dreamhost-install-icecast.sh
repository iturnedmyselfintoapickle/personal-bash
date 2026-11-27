#!/bin/bash

LIBXML2_VER="2.15.4"
LIBXSLT_VER="1.1.45"
LIBOGG_VER="1.3.6"
LIBVORBIS_VER="1.3.7"
LIBIGLOO_VER="0.9.5"
LIBRHASH_VER="1.4.6"
ICECAST_VER="2.4.4"

CURRENT_DIR=$(pwd)

USERNAME=$(whoami)

exec &> dreamhost-install-icecast.log

setup () {
    # clean up tmp if it already exists
    rm -rf "$CURRENT_DIR/tmp"
    # make new tmp directory
    mkdir tmp && cd tmp
}

cleanup () {
    echo "DELETING TEMPORARY DIRECTORY: $CURRENT_DIR/tmp"
    rm -rf "$CURRENT_DIR/tmp"
}

get-deps () {
    # Download
    wget "http://downloads.xiph.org/releases/icecast/icecast-$ICECAST_VER.tar.gz" \
	&& wget "https://github.com/rhash/RHash/archive/refs/tags/v$LIBRHASH_VER.tar.gz" \
	&& wget "https://downloads.xiph.org/releases/igloo/libigloo-$LIBIGLOO_VER.tar.gz" \
	&& wget "https://download.gnome.org/sources/libxml2/2.15/libxml2-$LIBXML2_VER.tar.xz" \
	&& wget "https://download.gnome.org/sources/libxslt/1.1/libxslt-$LIBXSLT_VER.tar.xz" \
	&& wget "http://downloads.xiph.org/releases/ogg/libogg-$LIBOGG_VER.zip" \
	&& wget "http://downloads.xiph.org/releases/vorbis/libvorbis-$LIBVORBIS_VER.zip"
    # Unpack
    ls *.tar.gz | xargs -n1 tar xvzf && ls *.tar.xz | xargs -n1 tar xJf && unzip \*.zip
}

install_stuff () {
    if [ ! -d ~/usr/bin ]; then
	cd ~/ && mkdir -p usr/bin
    fi
    if [ ! -d ~/usr/var/log/icecast ]; then
	mkdir -p usr/var/log/icecast
    fi
    if ! grep -q ':~/usr/bin' ~/.bash_profile; then
       echo 'PATH=$PATH:~/usr/bin' >> ~/.bash_profile && source ~/.bash_profile
     fi
    if ! grep -q 'PKG_CONFIG_PATH=' ~/.bash_profile; then
       echo 'export PKG_CONFIG_PATH=~/usr/lib/pkgconfig' >> ~/.bash_profile && source ~/.bash_profile
     fi
    # LIBXSLT
    cd "$CURRENT_DIR/tmp/libxslt-$LIBXSLT_VER/" && \
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install && \
	# LIBXML2
	cd "$CURRENT_DIR/tmp/libxml2-$LIBXML2_VER/" && \ 
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install && \
	# LIBRHASH
	cd "$CURRENT_DIR/tmp/RHash-$LIBRHASH_VER/" && \
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install-lib-shared install-lib-so-link install-lib-headers install-pkg-config && \
	# LIBOGG
	cd "$CURRENT_DIR/tmp/libogg-$LIBOGG_VER/" && \
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install && \
	# LIBVORBIS
	cd "$CURRENT_DIR/tmp/libvorbis-$LIBVORBIS_VER/" && \
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install && \
	# LIBIGLOO
	cd "$CURRENT_DIR/tmp/libigloo-$LIBIGLOO_VER/" && \
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install && \
	# ICECAST
	cd "$CURRENT_DIR/tmp/icecast-$ICECAST_VER/" && \
	./configure --prefix="/home/$USERNAME/usr" && \
	make && make install
}

setup && get-deps && install_stuff

cleanup
