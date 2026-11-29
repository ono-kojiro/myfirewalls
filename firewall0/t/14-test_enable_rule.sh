#!/bin/sh

. ./common.shrc

opncli firewall category search_item > search_category.json
cat_uuid=$(cat search_category.json | jq -r -c '.rows[] | select(.name == "test") | .uuid')
cat_name=$(cat search_category.json | jq -r -c '.rows[] | select(.name == "test") | .name')


num=$(cat rule.yml | yq -c '.rules | length')
num_test=$(expr 2 + $num \* 3)

echo "1..$num_test"

cmd="$opncli firewall filter search_rule"
eval "$cmd" > search_rule_before.json
if [ "$?" -eq 0 ]; then
  echo "ok - search_rule passed"
else
  echo "not ok - search_rule failed"
fi

cat search_rule_before.json | jq -c '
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

      $opncli firewall filter set_rule enabled=1 --descr="$descr"
      if [ "$?" -eq 0 ]; then
          echo "ok - set_rule enable=1 passed"
      else
          echo "not ok - set_rule enable=1 failed"
      fi

      $opncli firewall filter apply
      if [ "$?" -eq 0 ]; then
          echo "ok - apply passed"
      else
          echo "not ok - apply failed"
      fi
  done

cmd="$opncli firewall filter search_rule"
eval "$cmd" > search_rule_after.json
if [ "$?" -eq 0 ]; then
  echo "ok - search_rule passed"
else
  echo "not ok - search_rule failed"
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
      if [ "$enabled" -eq 1 ]; then
          echo "ok - check enabled=1 passed"
      else
          echo "not ok - check enabled=1 failed"
      fi

  done


