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

rm -rf vendor/omni
git clone --depth=1 --branch android-8.1 \
    https://github.com/TeamWin/android_vendor_omni vendor/omni

if ! git -C bootable/recovery cat-file -e "$RECOVERY_COMMIT^{commit}" 2>/dev/null; then
    fetched=false
    for source_url in \
        https://github.com/TeamWin/android_bootable_recovery \
        $(git -C bootable/recovery remote get-url origin 2>/dev/null || true); do
        if git -C bootable/recovery fetch --depth=1 "$source_url" "$RECOVERY_COMMIT"; then
            fetched=true
            break
        fi
    done
    if [[ "$fetched" != true ]]; then
        echo "Cannot obtain recovery commit $RECOVERY_COMMIT" >&2
        exit 1
    fi
fi
git -C bootable/recovery checkout --detach "$RECOVERY_COMMIT"

rm -rf device/archos/ac70hello
mkdir -p device/archos
cp -a "$REPO_ROOT/device/archos/ac70hello" device/archos/ac70hello
# Git does not preserve the empty recovery mount-point directories.
mkdir -p device/archos/ac70hello/recovery/root/{acct,cache,config,data,dev,mnt,oem,proc,storage,sys,system,vendor}

git -C bootable/recovery apply --check \
    "$REPO_ROOT/patches/bootable/recovery/standalone-decrypt.patch"
git -C bootable/recovery apply \
    "$REPO_ROOT/patches/bootable/recovery/standalone-decrypt.patch"

export ANDROID_COMPILE_WITH_JACK=false
export JACK_SERVER=false
export ALLOW_MISSING_DEPENDENCIES=true
export LC_ALL=C

set +u
source build/envsetup.sh >/dev/null
lunch omni_ac70hello-eng >/dev/null
set -u

make -j"$JOBS" recovery
rm -f \
    /out/target/product/ac70hello/recovery.img \
    /out/target/product/ac70hello/ramdisk-recovery.img
make -j"$JOBS" recoveryimage

mkdir -p "$REPO_ROOT/artifacts"
cp /out/target/product/ac70hello/recovery.img \
    "$REPO_ROOT/artifacts/recovery.img"
sha256sum "$REPO_ROOT/artifacts/recovery.img"
