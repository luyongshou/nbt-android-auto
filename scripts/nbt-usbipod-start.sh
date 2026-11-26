#!/bin/sh
# Started by the stand-in driver (stub) when the USB launcher wants the iPod driver for the iPhone.
# $1 = the driver's argument string, e.g. "-dipod,transport=usb:busno=0:devno=4,mount=/fs/ipod0"
#
# Mounts our own iPod stand-in (nbt_aa_ipod) at the path the launcher waits for. The launcher then announces the
# device to the HMI, mme registers it as an iPod media store and iDrive lists it as an Apple source. Titles, cover,
# length and skip keys come from the running session's media.state / media.cover (written by nbt_carplay for
# CarPlay, by oneplus_native for Android Auto); key presses go into <run>/input.fifo.
#
# Upstream: JayJay3071/nbt-android-auto, experiments/ipod-usb-trials/nbt-aa-ipod-start.sh (iPod trial 2026-11-14).
# Differences to the upstream script:
#   - the research modes (forward / mirror / recorded answers) are gone; only the real driver is started
#   - no --usb <bus>:<dev>: that would make the driver reset the iPhone's USB port (nbt_usb_reset, not in the
#     package) so the media application sees the device come back. CarPlay re-enumerates the iPhone on its own
#     (vendor request 0x52) and a reset behind its back would kill the CarPlay session.
#   - --remount 2000 instead: the mount point is taken away and comes back two seconds later, which is what the
#     stock Bluetooth iPod driver does and what the media application expects after its message 0x80.
T=/fs/ram3/aatool
P=/var/opt/hmi/data/rw/NbtAndroidAutoRT
R=/fs/ram3/nbt-aa-native
M=`echo "$1" | sed -n 's/.*[,:]mount=\([^,]*\).*/\1/p'`
if test -z "$M"; then if test -e /fs/ipod0; then M=/fs/ipod1; else M=/fs/ipod0; fi; fi
echo "`date +%T` iPod driver asked for: mount $M" >> $T/stub.log
test -x $T/nbt_aa_ipod || cp $P/nbt_aa_ipod $T/nbt_aa_ipod
exec $T/nbt_aa_ipod --mount $M --run $R --remount 2000 --log $T/ipod.log --verbose 1
