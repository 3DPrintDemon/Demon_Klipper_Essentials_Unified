#!/bin/sh

# 3DPrintDemon Klipper Essentials Unified Klipper Version Tracker Script v1.0.4
# https://github.com/3DPrintDemon/Demon_Klipper_Essentials_Unified

# Define
U="$USER"
HDIR="/home/$U"
KLDIR="/home/$U/printer_data/logs/klippy.log"
KLIP="klipper"
KVER="13"
KNUM="623"

######## KLIPPER VERIONS TRACKER ########

var0=$(echo | tac $KLDIR | grep -m1 "Tracked URL:")
var1=$(echo | tac $KLDIR | grep -m1 "Git version:")

echo $var0
echo $var1

trim_var0="${var0##*/}"
trim_var00="${trim_var0%.*}"

# Accept release tags and git-describe versions in the Klipper v0.x series.
version=$(printf '%s\n' "$var1" | sed -n \
    "s/^Git version:[[:space:]]*'v0\.\([0-9][0-9]*\)\.\([0-9][0-9]*\)\(-\([0-9][0-9]*\)-g[0-9a-f][0-9a-f]*\)\{0,1\}\(-dirty\)\{0,1\}'[[:space:]]*$/\1 \2 \4/p")
IFS=' ' read -r minor patch commits <<EOF
$version
EOF

if [ "$trim_var0" = "$KLIP" ] || [ "$trim_var0" = "$KLIP.git" ]; then
    echo Firmware Type: "$trim_var0"

    if [ "$trim_var0" = "$KLIP.git" ]; then
        echo Non-standard Tracked Klipper URL detected
    fi  

    echo "SET_GCODE_VARIABLE MACRO=_CORE_VARS VARIABLE=is_klipper VALUE=True" >~/printer_data/comms/klippy.serial
    echo Requesting Klipper set variable is klipper to True  

    # The newer probe API first appeared at v0.13.0-623.
    if [ -z "$minor" ]; then
        legacy=True
    elif [ "$minor" -gt "$KVER" ] ||
        { [ "$minor" -eq "$KVER" ] &&
          { [ "$patch" -gt 0 ] || [ "${commits:-0}" -ge "$KNUM" ]; }; }; then
        legacy=False
    else
        legacy=True
    fi
    if [ "$legacy" = False ]; then
        echo Legacy Mode: OFF
    else
        echo Legacy Mode: ON
    fi
    echo "SET_GCODE_VARIABLE MACRO=_CORE_VARS VARIABLE=legacy_klipper VALUE=$legacy" >~/printer_data/comms/klippy.serial

else
    echo Firmware type: "$trim_var0"
    echo "SET_GCODE_VARIABLE MACRO=_CORE_VARS VARIABLE=is_klipper VALUE=False" >~/printer_data/comms/klippy.serial
    echo Requesting Klipper set variable is klipper to False
fi









