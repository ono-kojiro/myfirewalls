#!/bin/sh

num=$(cat category.yml | yq '.categories | length')

echo "1..$num"

cat category.yml | yq -c '
  .categories[]
  | {
      name,
      color
    }
  ' | \
  while read -r item; do
    name=$(echo "$item" | jq -r '.name')
    color=$(echo "$item" | jq -r '.color')
    echo "INFO: create category, name=$name, color=$color"
    cmd="opncli firewall category add_item name='$name' color='$color'"
    eval "$cmd"
    if [ "$?" -eq 0 ]; then
        echo "ok - $cmd"
    else
        echo "not ok - $cmd"
    fi
  done


