#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${REPO_ROOT:-/repo}"
SOURCE_ROOT="${SOURCE_ROOT:-/work}"
JOBS="${JOBS:-8}"
RECOVERY_COMMIT="${RECOVERY_COMMIT:-90e5d9559065cfa8b2b9a5dbb1c5cb7a88f034fa}"

mkdir -p "$SOURCE_ROOT"
cd "$SOURCE_ROOT"

if [[ ! -d .repo ]]; then
    repo init --depth=1 \
        -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_omni.git \
        -b twrp-8.1
fi

repo sync -c --force-sync --no-clone-bundle --no-tags -j"$JOBS"

git -C bootable/recovery fetch --depth=1 origin "$RECOVERY_COMMIT"
git -C bootable/recovery checkout --detach "$RECOVERY_COMMIT"

rm -rf device/archos/ac70hello
mkdir -p device/archos
cp -a "$REPO_ROOT/device/archos/ac70hello" device/archos/ac70hello

git -C bootable/recovery apply --check \
    "$REPO_ROOT/patches/bootable/recovery/standalone-decrypt.patch"
git -C bootable/recovery apply \
    "$REPO_ROOT/patches/bootable/recovery/standalone-decrypt.patch"

export ANDROID_COMPILE_WITH_JACK=false
export JACK_SERVER=false
export ALLOW_MISSING_DEPENDENCIES=true
export LC_ALL=C

source build/envsetup.sh >/dev/null
lunch omni_ac70hello-eng >/dev/null

make -j"$JOBS" recovery
rm -f \
    /out/target/product/ac70hello/recovery.img \
    /out/target/product/ac70hello/ramdisk-recovery.img
make -j"$JOBS" recoveryimage

mkdir -p "$REPO_ROOT/artifacts"
cp /out/target/product/ac70hello/recovery.img \
    "$REPO_ROOT/artifacts/recovery.img"
sha256sum "$REPO_ROOT/artifacts/recovery.img"
