#!/bin/bash
set -ex

./bootstrap
rm -rf build-efi
mkdir build-efi
cd build-efi
../configure --with-platform=efi --target=arm64 --program-prefix= --disable-werror
make -j$(nproc)

./grub-mkimage \
  -O arm64-efi \
  -d grub-core \
  -o grubaa64_2.efi \
  -p /EFI/ubuntu \
  part_gpt part_msdos fat ext2 normal efi_gop `#efi_uga` \
  efifwsetup linux search search_fs_uuid search_label gfxterm gzio

sudo cp grubaa64_2.efi /boot/efi/EFI/ubuntu/grubaa64_2.efi
sudo efibootmgr -c -d /dev/sda -p 1 \
  -L "GRUB (upstream)" \
  -l '\EFI\ubuntu\grubaa64_2.efi'
