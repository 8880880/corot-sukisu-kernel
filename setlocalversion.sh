#!/bin/sh
# Minimal replacement for scripts/setlocalversion (5.15).
# Emits: localversion* files + CONFIG_LOCALVERSION (+ LOCALVERSION env if set).
# The stock script appends "+" (not at an annotated tag -- inevitable on a
# blobless shallow CI clone) or "-dirty"; vendor modules' vermagic has neither,
# so the whole scm part is dropped. Output must be exactly the LOCALVERSION
# suffix the vendor modules were built with.
srctree=.
if test $# -gt 0; then srctree=$1; fi

collect() {
	local f res=
	for f; do
		case "$f" in
		*\~*) continue ;;
		esac
		if test -e "$f"; then res="$res$(cat "$f")"; fi
	done
	echo "$res"
}

if test -e include/config/auto.conf; then
	. include/config/auto.conf
elif test -e "$srctree/include/config/auto.conf"; then
	. "$srctree/include/config/auto.conf"
else
	echo "Error: kernelrelease not valid - run 'make prepare' to update it" >&2
	exit 1
fi

res="$(collect localversion*)"
if test ! "$srctree" -ef .; then
	res="$res$(collect "$srctree"/localversion*)"
fi

echo "${res}${CONFIG_LOCALVERSION}${LOCALVERSION}"
exit 0
