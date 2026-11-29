#!/bin/sh

num=$(cat alias.yml | yq ".aliases | length")

echo "1..$num"
cat_name="test"

cat alias.yml | yq -c '.aliases[]' |
    while read -r item; do
        name=$(echo "$item" | jq -r '.name')
        tname=$(echo "$item" | jq -r '.type')
        content=$(echo "$item" | jq -r '.content')
        enabled=$(echo "$item" | jq -r '.enabled')
        description=$(echo "$item" | jq -r '.description')

        cmd="opncli firewall alias add_item"
        cmd="$cmd name='$name' type='$tname'"
        cmd="$cmd content='$content' enabled='$enabled'"
        cmd="$cmd description='$description'"
        cmd="$cmd categories='$cat_name'"

        echo "CMD: $cmd"
        eval "$cmd" > result.json
        if [ "$?" -eq 0 ]; then
            echo "ok - passed, $cmd"
        else
            echo "not ok - failed, $cmd"
        fi
    done


