#!/bin/bash

set -e
rm -rf .git
git init

git config -f .gitmodules --get-regexp '^submodule\..*\.path$' > tempfile

while read -u 3 path_key path
do
    url_key=$(echo $path_key | sed 's/\.path/.url/')
    url=$(git config -f .gitmodules --get "$url_key")

    rm -rf $path; git submodule add -f $url $path; echo "$path has been initialized";

done 3<tempfile

rm tempfile

cd lib/SDL
git checkout SDL2
cd ../../
git add lib/SDL

git submodule update --init --recursive

sed -i .orig 's/SG_MAX_COLOR_ATTACHMENTS = 4/SG_MAX_COLOR_ATTACHMENTS = 8/g' lib/sokol/sokol_gfx.h
sed -i .orig 's/_SG_DEFAULT_PIPELINE_POOL_SIZE = 64/_SG_DEFAULT_PIPELINE_POOL_SIZE = 256/g' lib/sokol/sokol_gfx.h
sed -i .orig 's/_SG_DEFAULT_ATTACHMENTS_POOL_SIZE = 16/_SG_DEFAULT_ATTACHMENTS_POOL_SIZE = 64/g' lib/sokol/sokol_gfx.h
rm lib/sokol/sokol_gfx.h.orig

make all