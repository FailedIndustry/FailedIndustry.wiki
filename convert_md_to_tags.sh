#!/bin/bash

phase_one="$(sed 's/\(> \)*\(#*\) \[\[\([^]]*\).*/\2<a href="..\/\3">\3<\/a>/g' _Sidebar.md)"
phase_one="$(echo "$phase_one" | sed 's/\(#*\)\ \[\([^]]*\)\](\([^)]*\)).*/\1<a href="\3">\2<\/a>/g')"
for i in {1..2}; do
    hashes="$(printf '#%.0s' $(seq 1 $i))"
    sedstring='s/^'"$hashes"'<\(.*\)/<\/details>\n<details>\n<summary><h'$i'><\1<\/h'$i'><\/summary>/'
    phase_one="$(echo "$phase_one" | sed "$sedstring")"
done

for i in {3..10}; do
    hashes="$(printf '#%.0s' $(seq 1 $i))"
    sedstring='s/^'"$hashes"'<\(.*\)/<h'$i'><\1<\/h'$i'>/'
    phase_one="$(echo "$phase_one" | sed "$sedstring")"
done
echo "$phase_one"

