#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
updater="$script_dir/../update-repository-visibility.sh"
temp_dir="$(mktemp -d)"
trap 'rm -f -- "$temp_dir/gh" "$temp_dir/readme" "$temp_dir/expected" "$temp_dir/stdout" "$temp_dir/stderr"; rmdir -- "$temp_dir"' EXIT

cat > "$temp_dir/gh" <<'EOF'
#!/usr/bin/env bash
case "$GH_SCENARIO:$2" in
  success:repos/ministryofjustice/a) echo public ;;
  success:repos/ministryofjustice/b) echo internal ;;
  failure:repos/ministryofjustice/a) echo private ;;
  failure:repos/ministryofjustice/b) echo "not found" >&2; exit 1 ;;
  failure:repos/ministryofjustice/c) echo unexpected ;;
  all:repos/ministryofjustice/*) echo internal ;;
  *) echo "unexpected repository: $2" >&2; exit 1 ;;
esac
EOF
chmod +x "$temp_dir/gh"
export PATH="$temp_dir:$PATH"

cat > "$temp_dir/readme" <<'EOF'
# Test
## Other useful repositories
| Name | Description | Visibility | Compliant |
| [a](https://github.com/ministryofjustice/a) | A | Unknown | ok |
| [b](https://github.com/ministryofjustice/b) | B | Public | ok |
[Standards Link]: example
| [ignored](https://github.com/ministryofjustice/ignored) | C | Unknown | ok |
EOF
chmod 644 "$temp_dir/readme"
cp "$temp_dir/readme" "$temp_dir/expected"
printf 'a\nb\n' > "$temp_dir/stdout"
GH_SCENARIO=unused bash "$updater" "$temp_dir/readme" --list > "$temp_dir/stderr"
cmp "$temp_dir/stdout" "$temp_dir/stderr"
cmp "$temp_dir/expected" "$temp_dir/readme"

cat > "$temp_dir/expected" <<'EOF'
# Test
## Other useful repositories
| Name | Description | Visibility | Compliant |
| [a](https://github.com/ministryofjustice/a) | A | Public | ok |
| [b](https://github.com/ministryofjustice/b) | B | Internal | ok |
[Standards Link]: example
| [ignored](https://github.com/ministryofjustice/ignored) | C | Unknown | ok |
EOF
GH_SCENARIO=success bash "$updater" "$temp_dir/readme"
cmp "$temp_dir/expected" "$temp_dir/readme"
[[ -n "$(find "$temp_dir/readme" -perm 644 -print)" ]]

cat > "$temp_dir/readme" <<'EOF'
## Other useful repositories
| [a](https://github.com/ministryofjustice/a) | A | Public | ok |
| [b](https://github.com/ministryofjustice/b) | B | Internal | ok |
| [c](https://github.com/ministryofjustice/c) | C | Unknown | ok |
EOF
cat > "$temp_dir/expected" <<'EOF'
## Other useful repositories
| [a](https://github.com/ministryofjustice/a) | A | Private | ok |
| [b](https://github.com/ministryofjustice/b) | B | Internal | ok |
| [c](https://github.com/ministryofjustice/c) | C | Unknown | ok |
EOF
if GH_SCENARIO=failure bash "$updater" "$temp_dir/readme" > "$temp_dir/stdout" 2> "$temp_dir/stderr"; then
  echo "Expected failed lookups to fail the updater" >&2
  exit 1
fi
cmp "$temp_dir/expected" "$temp_dir/readme"
grep -Fq "Could not determine visibility for ministryofjustice/b" "$temp_dir/stderr"
grep -Fq "Unexpected visibility for ministryofjustice/c" "$temp_dir/stderr"

printf '## Other useful repositories\nNo rows\n' > "$temp_dir/readme"
cp "$temp_dir/readme" "$temp_dir/expected"
if GH_SCENARIO=success bash "$updater" "$temp_dir/readme" > "$temp_dir/stdout" 2> "$temp_dir/stderr"; then
  echo "Expected missing rows to fail the updater" >&2
  exit 1
fi
cmp "$temp_dir/expected" "$temp_dir/readme"
grep -Fq "No repository rows found" "$temp_dir/stderr"
if GH_SCENARIO=unused bash "$updater" "$temp_dir/readme" --list > "$temp_dir/stdout" 2> "$temp_dir/stderr"; then
  echo "Expected listing missing rows to fail" >&2
  exit 1
fi
cmp "$temp_dir/expected" "$temp_dir/readme"

cat > "$temp_dir/readme" <<'EOF'
## Other useful repositories
| [a](https://github.com/ministryofjustice/a) | A | Public | ok |
| [invalid](https://example.com/repo) | B | Unknown | ok |
EOF
cp "$temp_dir/readme" "$temp_dir/expected"
if GH_SCENARIO=unused bash "$updater" "$temp_dir/readme" --list > "$temp_dir/stdout" 2> "$temp_dir/stderr"; then
  echo "Expected listing invalid rows to fail" >&2
  exit 1
fi
cmp "$temp_dir/expected" "$temp_dir/readme"
grep -Fq "Invalid repository row" "$temp_dir/stderr"

cp "$script_dir/../../README.md" "$temp_dir/readme"
grep -q '^| \[.*https://github.com/ministryofjustice/' "$temp_dir/readme"
sed -E 's#^(\| \[.*https://github.com/ministryofjustice/[^)]*\)[^|]*\|[^|]*\|) [^|]* (\|)#\1 Internal \2#' \
  "$temp_dir/readme" > "$temp_dir/expected"
GH_SCENARIO=all bash "$updater" "$temp_dir/readme"
cmp "$temp_dir/expected" "$temp_dir/readme"

echo "Repository visibility updater tests passed."
