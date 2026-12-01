#!/bin/bash
p=$1
url=$(curl -s https://pub.dev/api/packages/$p | python3 -c "import json,sys;print(json.load(sys.stdin)['latest']['archive_url'])")
list=$(curl -sL "$url" | tar tzf - 2>/dev/null)
n=$(echo "$list" | grep -cE '^(\./)?skills/[^/]+/SKILL\.md$')
echo "$p $n"
