#!/bin/bash
set -e

executable="${1}"
keybuf="${2}"

emulatordir="$(realpath --relative-to="$PWD" "$(dirname "${BASH_SOURCE[0]}")")"
basedir="$(realpath --relative-to="$PWD" "${emulatordir}/..")"
cbmfilesdir="${basedir}/cbmfiles"
# x16script="${basedir}/tmp/x16script"
d81img="${emulatordir}/mega65files.d81"

c1541 -format mega65files,vf d81 "${d81img}"
# mformat -i "${sdcard}" -F
for filename in  $(cd "${cbmfilesdir}" && ls)
do
  # Convert filename to PETSCII, remove trailing CR.
  # petsciifile="$(echo ${asciifile} | ascii2petscii - |tr -d '\r')"
  # mcopy -i "${sdcard}" "${cbmfilesdir}/$asciifile" "::${petsciifile}"
  # c1541 -attach "${d81img}" -write "${cbmfilesdir}/$asciifile" "${petsciifile}"
  if [[ "${filename}" == *.fth || "${filename}" == *.fr ]]; then
    c1541 -attach "${d81img}" -write "${cbmfilesdir}/${filename}" "${filename},s"
  else
    c1541 -attach "${d81img}" -write "${cbmfilesdir}/${filename}" "${filename},p"
  fi
done

autostart=""
if [ -n "${executable}" ]
then
  # autostart="-prg ${cbmfilesdir}/${executable} -run"
  touch "${cbmfilesdir}/notdone"
fi

script=""
warp=""
scale=""
debug=""

# The -keybuf flag is added in https://github.com/pzembrod/x16-emulator
xmega65 \
  -skipconfigfile \
  -config /dev/null \
  -rom "${emulatordir}/mega65.rom" \
  -sdimg "${emulatordir}/mega65.img" \
  -8 "${d81img}" \
  -besure \
  -fastboot \
  -prg "${cbmfilesdir}/${executable}" \
  &

#  -sleepless \

# extract outfiles from d81

  # -sound none

# adapt, script is not yet a thing here
if [ -n "$script" ]
then
  while [ -f "${basedir}/cbmfiles/notdone" ]
    do sleep 1
  done
  sleep 0.5

  kill9log="${basedir}/kill-9.log"
  xmega65pid="$(jobs -p %1)"
  kill %1
  (sleep 20; ps -q "${xmega65pid}" -f --no-headers && \
      (kill -9 "${xmega65pid}" ; date)) >> "${kill9log}" 2>&1 &
fi

wait %1 || echo "xmega65 returned $?"
