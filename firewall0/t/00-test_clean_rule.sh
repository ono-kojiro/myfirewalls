#!/bin/sh

jsonfile=$(mktemp -t --suffix .json search_rule.XXXXXX)
echo "INFO: create temporary jsonfile, $jsonfile"

echo "1..2"

cmd="opncli firewall filter search_rule"
$cmd > $jsonfile
if [ "$?" -eq 0 ]; then
  echo "ok - passed, $cmd"
else
  echo "not ok - failed, $cmd"
fi

cat $jsonfile | jq -c '
  .rows[]
  | select(."%categories" == "test")
  | {
      uuid,
      enabled,
      categories,
      "%categories",
      description
    }
  ' | \
  while read -r item; do
    uuid=$(echo "$item" | jq -r '.uuid')
    enabled=$(echo "$item" | jq -r '.enabled')
    descr=$(echo "$item" | jq -r '.description')
    category=$(echo "$item" | jq -r '."%categories"')
    echo "INFO: remove, descr=$descr"
    cmd="opncli firewall filter del_rule --descr='$descr'"
    echo "CMD: $cmd"
    eval "$cmd"
  done

# count rules in the test category
num=$(opncli firewall filter search_rule | jq -c '[.rows[] | select(."%categories" == "test") | { description }] | length')

if [ "$num" -eq 0 ]; then
    echo "ok - all rule in test category removed"
else
    echo "not ok - remaining rule(s) in test category"
fi

echo "INFO: remove temporary jsonfile, $jsonfile"
rm -f $jsonfile

