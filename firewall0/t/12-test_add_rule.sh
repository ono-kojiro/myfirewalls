#!/bin/sh

. ./common.shrc

cat_name="test"

num=$(cat rule.yml | yq -c '.rules | length')

echo "1..$num"

cat rule.yml | yq -c '
  .rules[]
  | {
      enabled,
      action,
      interface,
      direction,
      ipprotocol,
      protocol,
      source_net,
      destination_net,
      description,
      quick,
      statetype,
      categories,
      sequence 
    }
  ' | \
  while read -r item; do
      enabled=$(echo "$item" | jq -r '.enabled')
      action=$(echo "$item" | jq -r '.action')
      iface=$(echo "$item" | jq -r '.interface')
      direction=$(echo "$item" | jq -r '.direction')
      ipprotocol=$(echo "$item" | jq -r '.ipprotocol')
      protocol=$(echo "$item" | jq -r '.protocol')
      source_net=$(echo "$item" | jq -r '.source_net')
      dest_net=$(echo "$item" | jq -r '.destination_net')
      descr=$(echo "$item" | jq -r '.description')
      quick=$(echo "$item" | jq -r '.quick')
      statetype=$(echo "$item" | jq -r '.statetype')
      categories=$(echo "$item" | jq -r '.categories')
      sequence=$(echo "$item" | jq -r '.sequence')
      echo "DEBUG: $descr"
      cmd="opncli firewall filter add_rule"
      cmd="$cmd enabled='$enabled'"
      cmd="$cmd action='$action'"
      cmd="$cmd interface='$iface'"
      cmd="$cmd direction='$direction'"
      cmd="$cmd ipprotocol='$ipprotocol'"
      cmd="$cmd protocol='$protocol'"
      cmd="$cmd source_net='$source_net'"
      cmd="$cmd destination_net='$dest_net'"
      cmd="$cmd description='$descr'"
      cmd="$cmd quick='$quick'"
      cmd="$cmd statetype='$statetype'"
      cmd="$cmd categories='$categories'"
      cmd="$cmd sequence='$sequence'"
      echo $cmd

      eval "$cmd"
      if [ "$?" -eq 0 ]; then
          echo "ok - add_rule, $cmd"
      else
          echo "not ok - add_rule, $cmd"
      fi
  done

