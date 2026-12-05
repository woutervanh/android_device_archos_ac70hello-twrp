# Archos Hello 7 recovery journal

## 2026-12-03

- Continued the Android 8.1-compatible TWRP build for the AC70HELLO (MT8167). No partitions have been flashed or written.
- Kept gzip ramdisk compression and changed `device/archos/ac70hello/BoardConfig.mk` to exclude Bash and Nano. Removed the NTFS package inclusion, while retaining exFAT, FAT, ADB, encryption, core recovery features, and translations.
- CPIO size simulation estimated 14.14 MiB with Bash/Nano excluded, still above the 14 MiB target. Also excluding NTFS reduced the estimate to 13.91 MiB; excluding exFAT instead would remain slightly over the target at 14.04 MiB.
- Two build attempts (hardware-init and prior gzip outputs) failed during Soong regeneration because this checkout omits unrelated platform modules. The documented `ALLOW_MISSING_DEPENDENCIES=true` mode allowed the recovery target to build. Its first image remained oversized because incremental output retained stale Bash, Nano, and NTFS files; after removing only the generated recovery-root/ramdisk/image outputs and rebuilding, those stale files were gone.
- Final gzip image: `/home/gebruiker/twrp-aosp81/source-output-hwinit/target/product/ac70hello/recovery.img`, 14,534,656 bytes (13.861 MiB), SHA-256 `37edba02adc6f278eee0bc46e81486851853e11b6da801ab4d9f936475d9bd96`. Verified gzip ramdisk, `/init`, TWRP, ADB, English and Dutch translations, and exFAT; Bash, Nano, and NTFS entries are absent. No partition has been flashed or written; RAM boot has not yet been attempted with this image.
- USB check found only an ADB device reporting product `treble_arm64_avN` and model `Wonda_Seniorfoon`; no fastboot device was listed. This is not the AC70HELLO, so no reboot or boot command was issued.
- User confirmed that this GSI device is the AC70HELLO. Rebooted serial `PI183405124` from ADB to fastboot and verified `fastboot getvar product` returns `AC70HELLO`. No recovery image was booted or flashed.
- RAM-booted the gzip image using `fastboot boot` (not `flash`). Fastboot reported the 14,194 KB image sent and `Booting OKAY`; afterward the tablet disappeared from both ADB and fastboot and was absent from `lsusb` after 30 seconds. Recovery startup is therefore unconfirmed. Host `dmesg` access was denied; no partition was written.
- User reports the display still shows Fastboot and chose not to reconnect USB. Stopped further device interaction.
- User later requested a stock-recovery RAM-boot comparison and authorized reconnecting USB. The tablet reappeared in ADB as the same serial; rebooted it to fastboot and verified product `AC70HELLO`. `fastboot boot /home/gebruiker/twrp-aosp81/artifacts/recovery.img` sent the 12,347 KB stock image and returned `Booting OKAY`. After 15 seconds, no ADB, fastboot, or Archos USB device was visible. No partition was flashed or written; visible recovery startup remains unconfirmed.
- User confirms the display still shows Fastboot after the stock-image attempt, matching the TWRP attempt. The `Booting OKAY` response therefore confirms transfer/handoff acceptance only, not a successful recovery boot.
- User requested a read-only dump of the installed recovery partition followed by a RAM-boot test. Host `fastboot` supports `fetch`, but after the user authorized USB reconnection, the known serial did not return in `fastboot devices` within 45 seconds; ADB and USB enumeration were also empty. No partition dump or further boot attempt was made.
- User plans to repower the tablet. Advised against writing the recovery image to `system`: it would overwrite the GSI/system filesystem and is not a valid recovery test. Next safe check is to fetch the actual `recovery` partition read-only, then RAM-boot that dump if Fastboot supports it.
- After repower, Fastboot `fetch` proved unsupported. Rebooted to the GSI, enabled root ADB, and read `/dev/block/platform/soc/11120000.mmc/by-name/recovery` (`/dev/block/mmcblk0p10`, 16,777,216 bytes) to `/home/gebruiker/twrp-aosp81/artifacts/recovery-partition-dump.img`. The first 12,643,952 bytes exactly match the supplied stock recovery image; the remaining partition bytes are zero. Dump SHA-256: `3d5b74f651b99feb79a33859323117a50ccf8f3fd9e0fd97dc9cd5517a406999`.
- RAM-booted the exact 16 MiB partition dump; fastboot reported `Sending ... OKAY` and `Booting OKAY`. USB disappeared afterward, and the user confirms the screen remains Fastboot. No partition was written; stock recovery startup is still unconfirmed.
- RAM shortage remains a possible but unproven cause. Both stock and TWRP images fail through the same RAM-boot path, and there is no captured OOM/panic evidence for this latest test. The next distinguishing non-flashing test is booting the installed recovery partition via `adb reboot recovery` once Android/ADB is reachable.
- Advised against putting a recovery image on `userdata`/data: fastboot cannot boot an image from a file in that partition, and writing there risks the files being recovered. `fastboot boot` already streams the image to RAM; no data partition writes were made.
- User prefers a fixed boot location after repeated RAM-boot failures. The dedicated 16 MiB `recovery` partition is the only appropriate target; flashing it would overwrite stock recovery. A verified full stock-partition dump is saved at `/home/gebruiker/twrp-aosp81/artifacts/recovery-partition-dump.img`. No write has been made; awaiting explicit confirmation before any flash.
- Clarified that restoring the backup via Fastboot is not guaranteed: successful `fastboot boot` does not prove `fastboot flash` is permitted. Check bootloader write/unlock status before any flash; no flash has been authorized or performed.
- User explicitly authorized writing the best candidate to the fixed recovery partition. Verified fastboot product `AC70HELLO`, `unlocked: yes`, `secure: no`, 16 MiB recovery partition, and 13.86 MiB TWRP image (SHA-256 `37edba02adc6f278eee0bc46e81486851853e11b6da801ab4d9f936475d9bd96`). `fastboot flash recovery` returned `Writing OKAY`; then `fastboot reboot recovery` returned `OKAY`. After 15 seconds, no ADB/fastboot/Archos USB device was visible. Need user screen observation to determine whether TWRP started.
- User clarifies that selecting recovery now reaches a usable Fastboot mode (not the earlier stuck transfer screen). Host confirms serial `PI183405124` is available and fastboot product is `AC70HELLO`. Recovery still has not visibly started.
- User specifies this occurred from the startup menu opened with VOL+Power, not Android's reboot menu. Selecting Recovery from that menu also lands in usable Fastboot. This means the failure is present on the partition-boot path too; fastboot-download RAM pressure alone is not a sufficient explanation.
- Compared stock and flashed TWRP Android boot headers. Both use the same byte-identical kernel (7,652,838 bytes; same SHA-256), kernel address `0x40080000`, ramdisk address `0x55000000`, tags address `0x54000000`, and 2048-byte pages; both ramdisks are gzip. TWRP ramdisk is 6,877,800 bytes vs stock 4,984,588. The notable header mismatch is OS version: stock encodes Android `8.1.0`, TWRP encodes `16.1.0` from the build's `PLATFORM_VERSION`; both encode patch level 2018-11. TWRP cmdline also has an extra `buildvariant=eng` after the stock `buildvariant=user`. Second-stage size is zero in both, making their differing second-stage addresses irrelevant. These mismatches warrant correction but are not proven causes.
- Corrected `BOARD_MKBOOTIMG_ARGS` to override the tree's Omni `PLATFORM_VERSION=16.1.0` with Android boot-header OS version `8.1.0`. Rebuilt and validated the 13.861 MiB gzip image: header now encodes `8.1.0` with patch `2018-11`; kernel, `/init`, TWRP, ADB, exFAT, and optional feature exclusions are verified. SHA-256 `2ac60149ec81619c1b3c5c35766232672d71332806c5686f4a6f568d02f34de4`.
- With explicit prior authorization, reflashed the corrected image to `recovery`; Fastboot returned `Writing OKAY`. `fastboot reboot recovery` returned `OKAY`, but after 15 seconds the host saw no ADB/fastboot/Archos USB device. Awaiting screen observation to confirm whether recovery started.
- User reports the corrected image's `fastboot reboot recovery` attempt is currently booting the Android system; user will try selecting Recovery manually from the VOL+Power startup menu.
- After Android started, read back the 16 MiB recovery partition through root ADB. Its first 14,534,656 bytes match the corrected TWRP image exactly (SHA-256 `2ac60149ec81619c1b3c5c35766232672d71332806c5686f4a6f568d02f34de4`); remaining bytes are zero. Readback header encodes Android `8.1.0`. Partition dump SHA-256 `614e61f514f3ca015b0d81ecab058f1475f4036572b7fb0886986f0176b0adca`.
- User manually selected Recovery from the VOL+Power startup menu again; device returned to usable Fastboot. Host confirms `PI183405124` in fastboot and no ADB device. Corrected recovery bytes remain verified; TWRP still does not start.
- Concluded that this TWRP image is not operational on the device as tested: it flashes and verifies correctly but manual recovery boot falls back to Fastboot. Stock recovery backup remains available; no userdata/system writes were made.

## Diagnosis test
- Found stock recovery.img has a 3696-byte MTK `cert1` signature trailer (magic 88168858, "cert1", DER cert) after the page-aligned ramdisk; TWRP image has none.
- Flashed stock recovery.img back to recovery partition to test whether stock boots from the startup-menu Recovery entry (discriminates signature issue vs boot-path issue).
- Stock recovery booted from menu. Flashed twrp-cert.img (TWRP + stock cert1 trailer) to test signature theory.
- twrp-cert.img: menu Recovery -> black screen then back to fastboot (differs from earlier instant fallback).
- ROOT CAUSE (from /sys/fs/pstore/console-ramoops after twrp-cert attempt, saved ramoops.txt): TWRP kernel boots, init (32-bit) panics 'Couldn't open /sys/fs/selinux/null' because ramdisk lacks /proc /sys /dev /mnt dirs so first-stage mounts fail. Stock ramdisk has them (and a 64-bit init). Fix: add dirs to device recovery/root, rebuild.
- Rebuilt in docker (aosp81-builder, /aosp=/home/gebruiker/twrp-aosp81/source, /out=output-hwinit; script build-in-container.sh) with root dirs; twrp-dirs.img sha 44b08bd3... flashed to recovery.
- twrp-dirs.img: boots; stuck on orange-state boot logo, but adb shows 'recovery' state => TWRP running, screen not drawing.
- Found /sbin/recovery (main TWRP binary) was never in earlier images (recoveryimage target skipped it; helper /sbin/twrp only). Init therefore ran GSI /system init (is_recovery check needs /sbin/recovery). Built 'make recovery' + recoveryimage with TW_EXCLUDE_PYTHON (python3 3.4MB): twrp-full.img 15638528 B.
- twrp-full.img boots into TWRP UI (user confirmed 21:51). Advised Keep Read Only.
- userdata (mmcblk0p24) is NOT mountable: random from sector 0; metadata partition (mmcblk0p21) holds Android FDE footer (magic c4b1b5d0, v1.3, aes-cbc-essiv). So /data is full-disk-encrypted; current TWRP build lacks crypto (no TW_INCLUDE_CRYPTO) so no decrypt prompt. Next: rebuild with TW_INCLUDE_CRYPTO and need lock PIN/pattern (or default_password).
- Built twrp-crypto.img (TW_INCLUDE_CRYPTO, fstab encryptable=metadata, no python) 16596992 B; flashing.
- twrp-crypto.img had stale recovery binary (packed before install). Repacked twrp-crypto2.img (16609280 B), flashing.
- FDE: vendor fstab.mt8167 has forcefdeorfbe=metadata => stock firmware also encrypts /data (not the GSI). TWRP says 'encrypted with default password' but fde needs keymaster; no keystore module in 32-bit recovery. System/vendor HALs are 64-bit; running them in recovery fails (/sbin 32-bit libs). Manual chroot attempt hung/rebooted device (back in TWRP). Next option: TW_CRYPTO_USE_SYSTEM_VOLD build.
- Built arm64 TWRP (BoardConfig arch -> arm64; fixed prebuilt/Android.mk linker for arm64; out dir /home/gebruiker/twrp-aosp81/source-output-arm64): twrp-arm64.img 16283648 B, crypto enabled (no system vold yet). 32-bit config saved BoardConfig.arm32.mk. Flashing.
- 64-bit TWRP (twrp-arm64.img) boots & asks password. Running GSI hwservicemanager+vendor keymaster@3.0 by hand with LD_LIBRARY_PATH=/system/lib64:/vendor/lib64 got TWRP to reach keymaster: error -33 (invalid key blob) in decrypt. Then killing stale service pids made device drop off USB (rebooted/off?).
- SUCCESS 22:3x: /data decrypted+mounted (dm-0). Recipe: mount /system,/vendor ro; start GSI hwservicemanager + vendor keymaster@3.0-service with LD_LIBRARY_PATH=/system/lib64:/vendor/lib64(/hw); start logd; setprop ro.build.version.release 8.1.0 + ro.build.version.security_patch 2018-11-05 BEFORE keymaster (MTEE configure fails otherwise); then 'twrp decrypt default_password'.
- Pulled /data/media/0 (73 files, 9 MB incl WhatsApp media) to ~/archos-recovery/media0. /data/data 454M, /data/app 301M still on device.
- Added auto-decrypt (mount system/vendor ro, hwservicemanager + keymaster, version props) to init.recovery.mt8167.rc; built twrp-autodecrypt.img

Moved TWRP workspace to ~/twrp-aosp81 on do 03 dec 2026 22:42:34 CET

## 2026-12-03 22:44 — Automatic decrypt verification
- Flashed and booted `~/twrp-aosp81/artifacts/twrp-autodecrypt.img` in recovery mode.
- Verified via ADB that `/system` (mmcblk0p22) and `/vendor` (mmcblk0p14) are mounted read-only.
- Verified `/data` is mounted read-write on `/dev/block/dm-0` automatically, with no password prompt.
- Verified processes: `android.hardware.keymaster@3.0-service` and `hwservicemanager`.
- Verified properties: `ro.build.version.release=8.1.0`, `ro.build.version.security_patch=2018-11-05`, `ro.crypto.state=encrypted`, `ro.crypto.type=block`.
- Recovery decrypted `/data` successfully; no system or userdata writes were performed.

## 2026-12-03 23:06 — Recovery verification concern
- The flashed recovery was built from `~/twrp-aosp81/artifacts/twrp-autodecrypt.img` (SHA-256 `4b92bac84df815945655327290dadaf7471d53bb2026f011c0dc091708eb45de`).
- This same image hash is the source of `/tmp/ac70-update/twrp-autodecrypt.img` and the build output recovery.img.
- A successful first boot was verified: keymaster and hwservicemanager started, `/data` mounted on `/dev/block/dm-0`, and no password prompt appeared.
- A later boot had keymaster running but TWRP could not decrypt `/data`; it reported keymaster signing failure `-33` and no `/data` mount.
- No physical SD card is required: Android `/sdcard` is normally internal emulated userdata storage, while TWRP's sideload mode can receive an OTA ZIP directly over USB.
- No OTA ZIP was flashed during this verification attempt.

## 2026-12-03 23:12 — USB sideload attempt
- TWRP live init contains the automatic keymaster init rules.
- `/data` showed encrypted/block and remained locked; keymaster and hwservicemanager processes were running.
- Trying USB sideload so `/sdcard` is not required.

## 2026-12-03 23:12 — USB sideload instability
- Live TWRP entered the `sideload` ADB state.
- `adb sideload ~/aosp81-gsi/aosp81-system-test.zip` started but reached only ~0% and reported `failed to read command: Success`.
- The device then returned to `recovery` or repeatedly required re-entry to sideload.
- No OTA package was confirmed transferred or flashed.

## 2026-12-03 23:20 — Keymaster startup ordering fix
- Changed recovery init ordering: mount `/system` and `/vendor` during `fs`, then set the Android 8.1 release/patch properties and wait for `/dev/trustzone` at `boot`.
- TWRP's recovery service is now disabled from generic class startup and is started only after `lshal` sees `android.hardware.keymaster@3.0::IKeymasterDevice/default` (30-second bounded wait; recovery still starts on timeout for diagnosis).
- Built `recovery` and `recoveryimage` successfully. Image size 16,283,648 bytes (under the 16 MiB recovery partition); SHA-256 `f33054e6f626c9eadd09a295b4ea562d06b7dbb3e80a7a6d4ef66361775b970f`.
- Image saved as `~/twrp-aosp81/artifacts/twrp-autodecrypt-kmready.img`.
- Not flashed or runtime-tested yet: tablet was not visible to ADB or Fastboot when the build finished.

## 2026-12-03 23:25 — Security patch override timing root cause
- New gated image was flashed and booted for diagnosis. Its `wait_keymaster` gate timed out; `/data` did not mount.
- Runtime showed `ro.build.version.release=8.1.0` but `ro.build.version.security_patch=2019-06-05`, despite an `on boot` attempt to set `2018-11-05`. The property was already read-only by then. Keymaster's MTEE configure request repeated, and no Keymaster HIDL instance registered.
- Corrected the source to set release and security patch in the early `on fs` action, before system properties load, while keeping HAL startup and TWRP startup delayed until boot/readiness.
- Rebuilt successfully: `twrp-autodecrypt-kmready.img`, 16,283,648 bytes, SHA-256 `f1465458983081f308bc15d10684ef0bcb822316f3899528ed8642f9cb812620`.
- The tablet disappeared from ADB, Fastboot, and USB after the failed diagnostic boot; this corrected build has not yet been flashed or verified. The currently flashed image is the earlier build with the late property override.

## 2026-12-03 23:26 — Corrected auto-decrypt verified
- Flashed the corrected image to `recovery` only; Fastboot reported `Writing OKAY`.
- The image sets the 8.1.0 / 2018-11-05 properties before system properties load, then waits for the Keymaster HIDL service before starting TWRP.
- Verified live values: `ro.build.version.release=8.1.0`, `ro.build.version.security_patch=2018-11-05`, `sys.twrp.keymaster=ready`.
- Verified registered `android.hardware.keymaster@3.0::IKeymasterDevice/default` and running `hwservicemanager`/keymaster processes.
- TWRP log confirms `Data successfully decrypted, new block device: /dev/block/dm-0`; `/data` mounted read-write on dm-0 without a password prompt.
- Corrected image SHA-256: `f1465458983081f308bc15d10684ef0bcb822316f3899528ed8642f9cb812620`.
- Only recovery was written; `/system`, `/vendor`, and `/data` were not written.
- Follow-up after a delayed Fastboot recovery reboot: tablet remained in TWRP with `sys.twrp.keymaster=ready`, patch level `2018-11-05`, and `/data` mounted read-write on `/dev/block/dm-0`.

## 2026-12-03 23:30 — CPU temperature display fix
- Diagnosis: TWRP defaulted to `/sys/class/thermal/thermal_zone0/temp`, which on this device is `mtktswmt` and reports `-1000`. Parsing that negative value as unsigned produced the huge CPU temperature shown in the UI.
- Configured `TW_CUSTOM_CPU_TEMP_PATH` to `/sys/class/thermal/thermal_zone2/temp` (`mtktscpu`). Rebuilt and flashed the recovery-only image `twrp-autodecrypt-final.img`.
- Final image SHA-256: `67cef5406732e02d4a0a27d07f5c92bc647b711ee07ada8bfb7ad3b54be66e49` (16,283,648 bytes).
- After reboot, thermal zone 2 read 40,900 millidegrees; TWRP was running with Keymaster ready and `/data` automatically decrypted/mounted read-write on `/dev/block/dm-0`.

## 2026-12-03 23:45 — Correct CPU path included in flashed ramdisk
- The first temperature-configured build used parallel `make recovery recoveryimage`; build log showed the image was packed before the new recovery executable was installed. The generated `recovery/root/sbin/recovery` had zone2, but the packaged image and live binary still had zone0.
- Rebuilt sequentially (`recovery`, then forced `recoveryimage`), parsed the image ramdisk, and verified embedded `/sbin/recovery` contains `/sys/class/thermal/thermal_zone2/temp` and no zone0 path.
- Flashed the repacked image to recovery and rebooted. Verified the live `/sbin/recovery` has the zone2 path, sensor currently reads 42,200 millidegrees, Keymaster is ready, and `/data` auto-decrypts/mounts on dm-0.
- Final image SHA-256: `f32159dafda8a127cfac40c0b0682e6287940e344c3e8c47985a55855df1833a`.

## 2026-12-03 23:59 — TWRP ZIP system install test
- Corrected the test ZIP installer to extract into decrypted `/data/local/tmp` (not undersized `/tmp`) and use TWRP's `simg2img` sparse-image path to `/dev/block/platform/bootdevice/by-name/system` (not the MTD-only `flash_image`). ZIP integrity verified before install.
- First install attempt safely stopped before running the installer because `/system` was busy. Added a TWRP decrypt-complete init action to stop the recovery-only hwservicemanager and keymaster helpers after successful decryption; this allows `/system` to be unmounted for package installs.
- Reflashed recovery-only and confirmed helper services stopped after decrypt. Retried `twrp install /sdcard/ota-test/aosp81-system-test-fixed.zip`; installer completed successfully.
- Verified `/system` mounts read-only and reports fingerprint `Android/treble_arm64_avN/phhgsi_arm64_a:8.1.0/OPM8.190605/11302247:userdebug/test-keys`. `/data` remains mounted on dm-0, `/vendor` remains the existing partition, and the installer reports no writes to either.
- Android has not yet been rebooted after this system install; the ZIP is a custom test package, not a real LineageOS OTA.

## 2026-12-04 00:25 — Standalone Keymaster recovery attempt
- Changed recovery init to leave `/system` unmounted, start the ramdisk-bundled `/sbin/hwservicemanager`, and use `/sbin/lshal` with recovery-side shared libraries for readiness checks. Vendor remains mounted read-only for the MTK Keymaster HAL.
- Added `lshal` and `liblshal.so` to the recovery ramdisk. The recovery image built successfully and was verified at 16,379,904 bytes (under the 16 MiB partition limit); SHA-256 `564f29d49dfb20d512b8862866de08e6bcf2cecef66afa784e5c06561f26343e`.
- Flashed only the recovery partition. The tablet remained at the boot logo without ADB/Fastboot enumeration. User recovered Fastboot via the startup menu.
- Restored the previously verified `twrp-autodecrypt-final.img` to the recovery partition (SHA-256 `7490070564ddaa2cdf4247ddbf60d3b0e890aa06a79a48c827856c25b9b3803a`). `fastboot reboot recovery` returned to Android rather than TWRP; Android is running with `/data` mounted on `/dev/block/dm-1`.
- The standalone image did not reach a state where automatic decryption could be verified. No system or userdata partitions were flashed during this attempt.

## 2026-12-04 07:55 — Standalone (system-independent) decryption working
- Root causes of the earlier boot-logo hang/failures: `lshal` blocks forever if hwservicemanager is down (now bounded per call and killed); the ramdisk hwservicemanager aborted for lack of SELinux hwservice context files (now bundled as `/plat_hwservice_contexts` from AOSP sepolicy and `/nonplat_hwservice_contexts` copied from the device vendor); the vendor Keymaster interpreter is `/system/bin/linker64`, present in the working offline ramdisk as a symlink to `/sbin/linker64`.
- Recovery no longer mounts `/system` at all. It uses ramdisk `/sbin/hwservicemanager`, `/sbin/lshal`, HIDL libs, with only the vendor Keymaster HAL and TEE libs from `/vendor`.
- Image: `artifacts/twrp-standalone-v4.img`, 16,381,952 bytes (fits 16 MiB), SHA-256 `41f98af6aa00219819de3855b7b789ce67370b7b89c6fe148ac3174a33399423`. Flashed to recovery only.
- Verified over two recovery boots: `sys.twrp.keymaster=ready`, `/data` auto-decrypted on dm-0, `/system` not mounted, helpers stopped after decrypt. No system/vendor/data writes.

## 2026-12-04 08:30 — WondaStore OS OTA
Added manifest `os` block handling (UpdateManager.startOsUpdate): compares ro.build.date.utc, downloads+SHA-256 verifies ota.zip, writes /cache/recovery/command (--update_package) and reboots to recovery. Server: ~/wonda-store/publish_os.sh. Untested end to end.

## 2026-12-04 12:38 — Updated GSI system image build completed
- Docker build produced system.img and the WondaStore platform-signed privileged APK.
- Build target: WITH_DEXPREOPT=false treble_arm64_avN.
## 2026-12-04 14:16 — Direct OTA test started
- Rebuilt WondaStore APK installed; data-location/download fix active.
- OTA ZIP pushed to /data/local/tmp/ota.zip and SHA-256 verified.
- /cache/recovery/command set to --update_package=/data/local/tmp/ota.zip.


## 2026-12-04 14:26 — OTA test stopped at Fastboot
- Direct test ZIP SHA-256 verified on-device and pushed to /data/local/tmp/ota.zip.
- /cache/recovery/command was prepared with --update_package=/data/local/tmp/ota.zip.
- adb reboot recovery returned to Android, so standalone recovery was temporarily booted with fastboot boot.
- Fastboot accepted the temporary TWRP image, then the tablet left USB/ADB visibility and showed Fastboot.
- TWRP did not reach ADB, and no ZIP-install result was confirmed. The recovery partition was not reflashed by this test.


## 2026-12-04 14:28 — OTA test confirmed successful
- Correction: adb reboot recovery did enter TWRP, install /data/local/tmp/ota.zip, and reboot back to Android.
- The tablet is reachable in Android: model Wonda-Seniorfoon.
- Pre-OTA ro.build.date.utc: 1796078842; post-OTA: 1796372402.
- Post-OTA fingerprint: Android/treble_arm64_avN/phhgsi_arm64_a:8.1.0/OPM8.190605/12040820:userdebug/test-keys.
- The later Fastboot attempt was unnecessary: I had incorrectly interpreted the recovery-to-Android return as a fallback and temporarily booted TWRP.
- No TWRP reflash was performed.

## 2026-12-04 15:09 — Server-side OTA test blocked by app download permission
- Live manifest and 994 MB OTA ZIP published successfully on wonda.be.
- Public manifest and ZIP HTTP 200/size/SHA-256 verified.
- WondaStore live-check UI reported: Update check failed: /data/local/tmp/ota.zip.part (Permission denied).
- Reverting to /data/local/tmp was tested with chmod 1777, but SELinux still denied the app process from creating the ZIP.
- The external-cache download/reboot variant reached OS_REBOOT, but direct TWRP testing did not produce a changed build, so it is not considered verified.
- Live manifest remains publicly published with the OS entry; complete server→download→install test is not yet passing.

## 2026-12-04 15:54 — Downloads-staging server test reached TWRP but ZIP was incomplete
- WondaStore staged to /data/media/0/Download/wonda-os.zip and wrote --update_package=/data/media/0/Download/wonda-os.zip.
- Standalone TWRP decrypted /data and successfully resolved the package path.
- TWRP reported "Zip file is corrupt"; on recovery the file was 872 MB (SHA-256 b386a759...); manifest expected 1,042,250,237 bytes and SHA-256 0cc80b11361411fabc05991a8e3753c92904ece857a850633a40b2bf7e541c24.
- This distinguishes staging/path success from download integrity failure: the app did not leave a complete verified package before TWRP ran.
- Download staging through Downloads is retained as the implementation approach; the app should not reboot until its final rename and SHA/size checks are complete.

## 2026-12-04 22:30 — WondaStore OS status UI added
- WondaStore now displays an explicit "Installed OS" row.
- Verified tablet display: Android 8.1.0, build ID OPM8.190605, UTC build date 2026-12-04 09:20:02, fingerprint .../12040820:userdebug/test-keys.
- The UI also shows the full build fingerprint for diagnosis.

## 2026-12-04 22:57 — WondaStore source synchronized into overlay
- Copied the complete live WondaStore source into aosp81-overlay/files/packages/apps/WondaStore.
- Overlay copy now includes OTA Downloads staging, live OS status row at the bottom, permissions, manifest handling, and the physical TWRP /data/media/0/Download path.
- Verified overlay and GSI WondaStore directories are byte-directory identical.

## 2026-12-05 10:41 — Rebuilt with corrected build wrapper
- recovery and recoveryimage completed successfully.
- Rebuilt image SHA-256: 8c3dc0d9440f23ddfce2d310d9d9c3bc6e78155c347cd41a6905e55bd85a59bb.
- Wrapper fixed stale recovery output cleanup so recovery and ramdisk outputs are removed correctly.

## 2026-12-05 — Actions image compared with working offline image
- Run #23 (commit `cd177e6`) boots TWRP and mounts `/vendor` read-only, but Keymaster times out. The init log reports `cannot execve('/vendor/bin/hw/android.hardware.keymaster@3.0-service'): No such file or directory`.
- Compared the ramdisks directly: offline `twrp-standalone-v4.img` contains `system/bin/linker64 -> /sbin/linker64`; the Actions image omitted `system/bin/linker64`. `readelf` confirms the vendor service requires `/system/bin/linker64` as its ELF interpreter.
- On the running device, creating that same symlink makes the Keymaster process run and HIDL register `IKeymasterDevice/default`. The timeout property was already set earlier in that boot, so automatic decryption is not confirmed.
- Added the offline symlink to the tracked recovery root at `device/archos/ac70hello/recovery/root/system/bin/linker64`; no init or helper-script changes were needed.
- Run #24 (commit `8e2529c`) image SHA-256 `617fb4616f5b904ff4051028c981ba60738e39fe51448974f24d0e187977e2e4`, 16,381,952 bytes. Flashed only recovery. TWRP reports `sys.twrp.keymaster=ready`, mounts `/vendor` read-only, registers `IKeymasterDevice/default`, and decrypts `/data` to `/dev/block/dm-0`; `/data` itself still does not mount.
- The full ramdisk comparison found the remaining exact layout difference: offline contains empty `acct`, `cache`, `config`, `data`, `oem`, and `storage` directories absent from Actions. Added these to the build copy step because Git does not preserve empty directories; rebuild and retest recovery-only.
