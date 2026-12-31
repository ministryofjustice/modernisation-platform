#!/usr/bin/env bash

set -euo pipefail

readme="${1:-README.md}"
output="$(mktemp "${readme}.XXXXXX")"
trap 'rm -f -- "$output"' EXIT
cp -p -- "$readme" "$output"
: > "$output"

in_repositories=false
failures=0
rows=0

while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ "$line" == "## Other useful repositories" ]]; then
    in_repositories=true
  elif [[ "$line" == "[Standards Link]:"* ]]; then
    in_repositories=false
  fi

  if $in_repositories && [[ "$line" == "| ["* ]]; then
    IFS='|' read -r _ name description visibility compliant extra <<< "$line"
    if [[ -n "${extra:-}" ]] || [[ ! "$name" =~ https://github.com/(ministryofjustice/[a-zA-Z0-9._-]+) ]]; then
      echo "Invalid repository row: $line" >&2
      failures=$((failures + 1))
    else
      repo="${BASH_REMATCH[1]}"
      rows=$((rows + 1))
      if result="$(gh api "repos/$repo" --jq .visibility)"; then
        case "$result" in
          public) visibility=" Public " ;;
          private) visibility=" Private " ;;
          internal) visibility=" Internal " ;;
          *)
            echo "Unexpected visibility for $repo: $result" >&2
            failures=$((failures + 1))
            printf '%s\n' "$line" >> "$output"
            continue
            ;;
        esac
        printf '|%s|%s|%s|%s|\n' "$name" "$description" "$visibility" "$compliant" >> "$output"
        continue
      else
        echo "Could not determine visibility for $repo; keeping its existing value." >&2
        failures=$((failures + 1))
      fi
    fi
  fi
  printf '%s\n' "$line" >> "$output"
done < "$readme"

if (( rows == 0 )); then
  echo "No repository rows found in $readme." >&2
  exit 1
fi

mv -- "$output" "$readme"
if (( failures > 0 )); then
  echo "Failed to update $failures repository row(s)." >&2
  exit 1
fi
