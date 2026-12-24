#!/bin/sh
# NetHack 5.0 build.sh $NHDT-Date: 1798174304 2026/12/24 23:51:44 $ $NHDT-Branch: NetHack-5.0 $:$NHDT-Revision: 1.26 $
# Copyright (c) Sam Bossley
# NetHack may be freely redistributed.  See license for details.

cd ./sys/unix && \
sh setup.sh hints/linux.500 && \
cd ../.. && \
make fetch-lua && \
make all && \
zig build -Doptimize=safe && \
mv ./zig-out/bin/nethack ./src && \
make install
