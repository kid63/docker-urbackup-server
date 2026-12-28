#!/bin/sh
set -eu
cd "$(mktemp -d)"
mkdir mnt
truncate -s 96M disk.raw
mkfs.ext4 -q -F disk.raw
guestmount --ro --format=raw -a disk.raw -m /dev/sda mnt
trap 'guestunmount mnt' EXIT
test -d mnt/lost+found
echo "Read-only ext4 mount OK"
