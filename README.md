# TWRP for Archos Hello 7

This repository contains the device tree and build automation for TWRP 8.1 on
the Archos Hello 7 (`ac70hello`, product `AC70HELLO`, MT8167, arm64). It is
device-specific; do not use its recovery image on another model.

GitHub Actions checks out the TWRP source, applies the device tree and
standalone-decryption patch, builds `recovery.img`, and uploads it as an
artifact. The Android source tree and built image are not committed here.

## Build and download

Run **Actions → Build TWRP → Run workflow**. The build pins
`bootable/recovery` to `90e5d9559065cfa8b2b9a5dbb1c5cb7a88f034fa`.

When the run succeeds, download `twrp-standalone-ac70hello` from that run's
**Artifacts** section and extract `recovery.img`. Compare its SHA-256 with the
checksum in the run summary before flashing. The image must fit the 16 MiB
recovery partition (`16,777,216` bytes).

## Flashing

**Flashing replaces the stock recovery partition.** Keep a verified stock
recovery backup and know how to restore it before proceeding. The GitHub
Actions build has not yet been verified on the tablet; a successful build or
Fastboot `OKAY` response does not prove that the image boots.

1. Download the Actions artifact and extract `recovery.img`. Check its size
   and checksum:

   ```sh
   stat -c '%s' recovery.img
   sha256sum recovery.img
   ```

   The size must be no greater than `16777216`, and the checksum must match the
   successful workflow run's summary.

2. Before flashing, back up the stock recovery. On this device, the tested
   read-only method uses rooted Android ADB:

   ```sh
   adb exec-out su -c 'dd if=/dev/block/platform/soc/11120000.mmc/by-name/recovery bs=4096' > stock-recovery.img
   stat -c '%s' stock-recovery.img
   sha256sum stock-recovery.img
   ```

   The expected partition size is `16777216` bytes. Keep the backup and its
   checksum somewhere safe. This device's tested Fastboot does not support
   `fastboot fetch`; if you cannot make and verify a backup, do not flash.

3. Enter Fastboot (from Android, run `adb reboot bootloader`; otherwise use
   the device's startup menu). Confirm that this is the correct device and
   that its bootloader is unlocked:

   ```sh
   fastboot devices
   fastboot getvar product
   fastboot getvar unlocked
   ```

   Continue only if the product is `AC70HELLO` and `unlocked` is `yes`.

4. Flash **only** the recovery partition:

   ```sh
   fastboot flash recovery recovery.img
   ```

   Do not flash this image to `boot`, `system`, or `userdata`.

5. Reboot, then select **Recovery** from the device's startup menu:

   ```sh
   fastboot reboot
   ```

   As the tablet restarts, hold **Volume Up + Power** to open its startup menu
   and select **Recovery**. Confirm that the TWRP interface appears; a
   successful flash message alone is not a boot test. For the first test,
   choose **Keep Read Only** unless you intentionally need to modify system
   partitions.

If recovery does not start, return to Fastboot and restore the saved stock
image:

```sh
fastboot flash recovery stock-recovery.img
fastboot reboot
```

## Repository contents

- `device/archos/ac70hello/` - device configuration, kernel, and recovery
  ramdisk, including Keymaster startup for Android 8.1 FDE.
- `patches/bootable/recovery/standalone-decrypt.patch` - recovery changes
  required for the standalone device setup.
- `scripts/build-twrp.sh` - source checkout and build script used by Actions.
- `.github/workflows/build.yml` - GitHub Actions build and artifact upload.
- `.github/docker/Dockerfile` - Ubuntu 18.04 build environment.

The configured lunch target is `omni_ac70hello-eng`. The built image is
`/out/target/product/ac70hello/recovery.img`.
