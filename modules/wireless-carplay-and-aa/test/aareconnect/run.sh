#!/bin/sh
# Host test of AaReconnect: AP state, phone storage, reflection and the broadcast trigger.
set -eu
HERE=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
PAY=$HERE/../../payload/src/hmgapi/mods/wireless
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/src/hmgapi/mods/wireless" "$T/out"
cp "$PAY/AaReconnect.java.src" "$T/src/hmgapi/mods/wireless/AaReconnect.java"
javac -source 7 -target 7 -Xlint:-options -d "$T/out" \
    $(find "$HERE/stubs" "$HERE/test" -name '*.java') "$T/src/hmgapi/mods/wireless/AaReconnect.java"
java -cp "$T/out" hmgapi.mods.wireless.AaReconnectTest "$T"
