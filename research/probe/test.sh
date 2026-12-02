#!/bin/bash
# Runs the probe inside the test host, which fakes the game's objects; checks the log. Run build.sh first.
# V0/V1 are the vtable words the host puts at model+0 and model+0x20.
cd "$(dirname "$0")"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
export TWPROBE_ANYHOST=1 TWPROBE_LOG="$T/tw.log" TWPROBE_WATCH="$T/watch.txt" TWPROBE_V0=0x1111222233334444 TWPROBE_V1=0x5555666677778888
DYLD_INSERT_LIBRARIES="$PWD/twprobe.dylib" ./testhost || exit 1
sleep 1
fail=0
for pat in 'S1=19STANCE_AMBUSH_STATE' 'S1=20STANCE_DEFAULT_STATE' 'c8f0=5MARCH' '^.* END cqi=777'; do
    grep -q -- "$pat" "$T/tw.log" || { echo "missing in log: $pat"; fail=1; }
done
rm -rf "$T"
[ $fail = 0 ] && echo "test.sh: ok"
exit $fail
