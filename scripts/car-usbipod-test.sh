#!/bin/sh
# Car test "the Apple entry from the USB" (original NBT, wired CarPlay): the head unit lists an iPod in iDrive only
# when the USB launcher announced a device on the USB. With $P/usbipod.on the launcher starts our stand-in driver
# instead of the stock iPod driver (accessory_window points /opt/share/bin/io-fs-media at $T/stub), the driver mounts
# the iPod place and answers the head unit with the data of the running session.
#
#   sh car-usbipod-test.sh status     the whole picture: entry, CarPlay, sound
#   sh car-usbipod-test.sh store      the media stores the media application knows
#   sh car-usbipod-test.sh logs       the driver's log (what the head unit asked)
#   sh car-usbipod-test.sh off        switch the mode off and remove the trial files
#
# Files: $P/usbipod.on (mode on), $P/usbipod.audio (sound into input_stereo_0), $P/iap.off (no sound FIFO).
# Everything in $T is gone after a restart of the head unit.
P=/var/opt/hmi/data/rw/NbtAndroidAutoRT
R=/fs/ram3/nbt-aa-native
T=/fs/ram3/aatool
case "$1" in
status)
  echo "--- mode"
  test -e $P/usbipod.on && echo "usbipod.on present" || echo "usbipod.on MISSING (the USB entry is not on)"
  test -e $P/usbipod.audio && echo "sound into input_stereo_0" || echo "sound route unchanged (FIFO / Bluetooth entry)"
  test -e $P/iap.off && echo "iap.off: no sound FIFO, the session writes to the amplifier itself"
  echo "--- our driver"
  pidin ar | grep -e 'nbt_aa_ipod' -e 'io-fs-media' | grep -v grep | cut -c1-140
  echo "--- mount point"
  ls /proc/mount/fs/ipod0 2>&1
  echo "--- the driver's description of itself"
  cat /fs/ipod0/.FS_info./info.xml 2>&1
  echo "--- what the launcher asked for"
  cat $T/stub.log 2>&1
  echo "--- service state"; cat /fs/ram3/nbt-aa-state 2>&1
  echo "--- media stores"; qdbc -d mme 'select msid,slotid,available,mssname,name,mountpath from mediastores;'
  echo "--- session log (last 15 lines)"
  for f in `ls -t $R/carplay-*.log 2>/dev/null | sed 1q`; do echo "== $f"; tail -15 $f; done
  echo "--- sound lines"
  for f in `ls -t $R/carplay-*.log 2>/dev/null | sed 1q`; do grep -e '^audio' $f | tail -6; done
  echo "--- markers"; sloginfo | grep -e 'MARKER HU_' -e ipod -e iPod -e a2i | grep -v -e WindowVisible | tail -12 | cut -c8-220
  ;;
store)
  qdbc -d mme 'select msid,slotid,available,mssname,name,mountpath from mediastores;'
  ;;
logs)
  echo "--- ipod.log"; tail -60 $T/ipod.log 2>&1
  echo "--- stub.log"; tail -20 $T/stub.log 2>&1
  ;;
off)
  rm -f $P/usbipod.on $P/usbipod.audio
  rm -f $T/stub $T/ipod-start.sh
  echo "mode off; restart the service to take it out (sh $P/restart.sh)"
  ;;
*)
  echo "usage: $0 status|store|logs|off"
  ;;
esac
