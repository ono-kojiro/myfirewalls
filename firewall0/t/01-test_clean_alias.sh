#!/bin/sh

echo "1..2"

jsonfile=$(mktemp -t --suffix .json search_alias.XXXXXX)
echo "INFO: create temporary jsonfile, $jsonfile"

cmd="opncli firewall alias search_item"
$cmd > $jsonfile
if [ "$?" -eq 0 ]; then
  echo "ok - $cmd"
else
  echo "not ok - $cmd"
fi

cat $jsonfile | jq -c '
  .rows[]
  | select(."%categories" == "test")
  | {
      uuid,
      enabled,
      name,
      categories,
      "%categories",
      description
    }
  ' | \
  while read -r item; do
    name=$(echo "$item" | jq -r '.name')
    echo "INFO: remove alias, name=$name"
    cmd="opncli firewall alias del_item --name='$name'"
    eval "$cmd"
  done

# count rules in the test category
num=$(opncli firewall alias search_item | jq -c '[.rows[] | select(."%categories" == "test") | { name }] | length')

if [ "$num" -eq 0 ]; then
    echo "ok - all rule in test category removed"
else
    echo "not ok - remaining rule(s) in test category"
fi

echo "INFO: remove temporary jsonfile, $jsonfile"
rm -f $jsonfile

