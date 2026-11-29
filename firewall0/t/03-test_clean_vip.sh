#!/bin/sh

echo "1..2"

jsonfile=$(mktemp -t --suffix .json search_vip.XXXXXX)
echo "INFO: create temporary jsonfile, $jsonfile"

cmd="opncli interfaces vip_settings search_item"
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
      descr
    }
  ' | \
  while read -r item; do
    descr=$(echo "$item" | jq -r '.descr')
    echo "INFO: remove vip, descr=$descr"
    cmd="opncli interfaces vip_settings del_item --descr='$descr'"
    eval "$cmd"
  done

# count vip
num=$(opncli interfaces vip_settings search_item | jq -c '[.rows[] | { descr }] | length')

if [ "$num" -eq 0 ]; then
    echo "ok - all vip removed"
else
    echo "not ok - remaining some vips"
fi

