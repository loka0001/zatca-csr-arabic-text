#!/bin/sh
# Runs inside the container: generate and read the requests on both source trees, compare with expected/.
set -eu
for stage in before after; do
  for set in text spaces; do
    php /demo/requests.php "/src/$stage" "$set" | ruby /demo/read.rb > "/tmp/$stage-$set.txt"
    echo "== $stage the fix, $set"
    cat "/tmp/$stage-$set.txt"
    echo
    diff -u "/expected/$stage-$set.txt" "/tmp/$stage-$set.txt"
  done
done
echo "PASS: all runs match expected/"
