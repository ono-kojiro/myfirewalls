#!/bin/sh

num=$(cat vip.yml | yq ".vips | length")

echo "1..$num"
cat_name="test"

cat vip.yml | yq -c '.vips[]' |
    while read -r item; do
        descr=$(echo "$item" | jq -r '.descr')
        iface=$(echo "$item" | jq -r '.interface')
        nw=$(echo "$item" | jq -r '.network')

        cmd="opncli interfaces vip_settings add_item"
        cmd="$cmd interface='$iface'"
        cmd="$cmd network='$nw'"
        cmd="$cmd descr='$descr'"

        echo "CMD: $cmd"
        eval "$cmd" > result.json
        if [ "$?" -eq 0 ]; then
            echo "ok - passed, $cmd"
        else
            echo "not ok - failed, $cmd"
        fi
    done

