#!/bin/sh

num=$(cat rule.yml | yq -c '.rules | length')
num_test=$(expr 1 + $num \* 3)

echo "1..$num_test"

cat rule.yml | yq -c '
  .rules[]
  | {
      description
    }
  ' | \
  while read -r item; do
      descr=$(echo "$item" | jq -r '.description')
      cmd="opncli firewall filter set_rule enabled=0 --descr='$descr'"
      eval "$cmd"
      if [ "$?" -eq 0 ]; then
          echo "ok - $cmd"
      else
          echo "not ok - $cmd"
      fi
      
      cmd="opncli firewall filter apply"
      eval "$cmd"
      if [ "$?" -eq 0 ]; then
          echo "ok - $cmd"
      else
          echo "not ok - $cmd"
      fi
    done

cmd="opncli firewall filter search_rule"
eval "$cmd" > search_rule_after.json
if [ "$?" -eq 0 ]; then
  echo "ok - $cmd"
else
  echo "not ok - $cmd"
fi

cat search_rule_after.json | jq -c '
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
      echo "DEBUG: $category, $uuid, $enabled, $descr"
      if [ "$enabled" -eq 0 ]; then
          echo "ok - disable passed"
      else
          echo "not ok - disable failed"
      fi
  done

