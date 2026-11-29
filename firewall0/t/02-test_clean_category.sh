#!/bin/sh

echo "1..2"

jsonfile=$(mktemp -t --suffix .json search_category.XXXXXX)
echo "INFO: create temporary jsonfile, $jsonfile"

cmd="opncli firewall category search_item"
$cmd > $jsonfile
if [ "$?" -eq 0 ]; then
  echo "ok - $cmd"
else
  echo "not ok - $cmd"
fi

cat $jsonfile | jq -c '
  .rows[]
  | {
      uuid,
      name
    }
  ' | \
  while read -r item; do
    name=$(echo "$item" | jq -r '.name')
    echo "INFO: remove category, name=$name"
    opncli firewall category del_item --name="$name"
  done

rm -f $jsonfile

# count category
num=$(opncli firewall category search_item | jq -c '[.rows[] | { name }] | length')

if [ "$num" -eq 0 ]; then
    echo "ok - all category removed"
else
    echo "not ok - remaining some categories"
fi

