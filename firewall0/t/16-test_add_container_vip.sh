#!/bin/sh

num=$(cat container_vip.yml | yq ".container_vips | length")

echo "1..$num"
cat_name="test"

cat container_vip.yml | yq -c '.container_vips[]' |
    while read -r item; do
        container=$(echo "$item" | jq -r '.container')
        local=$(echo "$item" | jq -r '.local')
        prefixlen=$(echo "$item" | jq -r '.prefixlen')
        label=$(echo "$item" | jq -r '.label')
        res=$(docker exec $container ip -j addr | jq -r ".[] | .ifname as \$if | .addr_info[] | select(.local == \"$local\") | \$if")
        if [ "$res" = "$label" ]; then
          echo "ok - SKIP: already assigned"
          continue
        fi

        cmd="docker exec $container ip addr add $local/$prefixlen dev $label"
        eval "$cmd"
        if [ "$?" -eq 0 ]; then
            echo "ok - $cmd"
        else
            echo "not ok - $cmd"
        fi

    done



