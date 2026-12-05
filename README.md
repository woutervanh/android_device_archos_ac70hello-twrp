# TWRP for Archos Hello 7

This repository builds TWRP for the Archos Hello 7 (`ac70hello`, MT8167,
arm64). The source is not committed here: GitHub Actions initializes the
minimal TWRP 8.1 manifest, adds this Archos device tree, applies the
standalone-decryption patch, and builds `recovery.img`.

## Contents

- `device/archos/ac70hello/` - Archos device tree and recovery ramdisk.
- `patches/bootable/recovery/standalone-decrypt.patch` - TWRP recovery changes.
- `scripts/build-twrp.sh` - source checkout and build script.
- `.github/workflows/build.yml` - GitHub Actions build.
- `artifacts/recovery.img` - uploaded build artifact, or run output.

## Build

The default build is started with **Actions → Build TWRP → Run workflow**.
It uses the TWRP 8.1 minimal manifest and pins `bootable/recovery` to
`90e5d9559065cfa8b2b9a5dbb1c5cb7a88f034fa`.

The expected lunch target is:

```text
omni_ac70hello-eng
```

The image is:

```text
/out/target/product/ac70hello/recovery.img
```

The local equivalent, from a fresh TWRP source checkout:

```bash
cp -a device/archos/ac70hello <source>/device/archos/ac70hello
git -C <source>/bootable/recovery apply patches/bootable/recovery/standalone-decrypt.patch
```
