# Archos Hello 7 TWRP recovery journal

## Device and build

- Target: Archos Hello 7 (`AC70HELLO`, MT8167), Android 8.1.0.
- Recovery partition: 16 MiB. `PI183405124` reported an unlocked bootloader.
- Keymaster needs `/vendor` mounted before startup and the ramdisk symlink `system/bin/linker64 -> /sbin/linker64`.
- Git does not retain empty ramdisk directories. `scripts/build-twrp.sh` creates the required `acct`, `cache`, `config`, `data`, `oem`, and `storage` directories.

## Tested image

- Tested GitHub Actions artifact, run `47533972380`: `recovery.img`, 16,381,952 bytes, SHA-256 `e59115e9f556e9cc4b3cda01ec2af52d36e059c7706d15b1dabd5f714fca6f7f`.

## Verified behavior

- `PI183405124`: the Actions image booted with Keymaster ready. `/data` mounted read-write as ext4 on `/dev/block/dm-0`.
