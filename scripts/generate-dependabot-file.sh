#!/usr/bin/env bash

set -euo pipefail

dependabot_file=".github/dependabot.yml"

# Dependabot cooldown configuration (applies to version updates only)
# Docs: https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference#cooldown-
dependabot_cooldown_default_days="${DEPENDABOT_COOLDOWN_DEFAULT_DAYS:-7}"

if ! [[ "$dependabot_cooldown_default_days" =~ ^[0-9]+$ ]]; then
  echo "ERROR: DEPENDABOT_COOLDOWN_DEFAULT_DAYS must be an integer (days), got: '$dependabot_cooldown_default_days'" >&2
  exit 1
fi

if ((${#dependabot_cooldown_default_days} > 2)) ||
  ((10#$dependabot_cooldown_default_days < 1 || 10#$dependabot_cooldown_default_days > 90)); then
  echo "ERROR: DEPENDABOT_COOLDOWN_DEFAULT_DAYS must be between 1 and 90 (inclusive), got: '$dependabot_cooldown_default_days'" >&2
  exit 1
fi

dependabot_cooldown_default_days=$((10#$dependabot_cooldown_default_days))

echo "Generating dependabot.yml..."

temp_dir="$(mktemp -d)"
output_file=""
cleanup() {
  rm -f -- "$temp_dir/files" "$temp_dir/ecosystems" "$temp_dir/sorted"
  if [[ -n "$output_file" ]]; then
    rm -f -- "$output_file"
  fi
  rmdir -- "$temp_dir"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

record_ecosystem() {
  local ecosystem="$1"
  local directory="$2"

  case "$directory" in
    *$'\n'*|*$'\r'*|*$'\t'*|*'*'*|*'?'*|*'['*)
      printf 'ERROR: Unsupported control or glob character in manifest directory: %q\n' "$directory" >&2
      exit 1
      ;;
  esac

  printf '%s\t%s\n' "$ecosystem" "$directory" >> "$temp_dir/ecosystems"
}

has_uv_lock() {
  local directory="$1"
  while true; do
    if [[ -f "$directory/uv.lock" ]]; then
      return 0
    fi
    if [[ "$directory" == "." ]]; then
      return 1
    fi
    if [[ "$directory" == */* ]]; then
      directory="${directory%/*}"
    else
      directory="."
    fi
  done
}

# Prune dependency and generated directories before inspecting manifest names.
find . -type d \( \
  -name .git -o -name node_modules -o -name vendor -o \
  -name .venv -o -name venv -o -name .tox -o -name .nox -o \
  -name __pycache__ -o -name .terraform -o -name .gradle -o \
  -name .build -o -name .dart_tool -o -name .yarn -o \
  -name .next -o -name target -o -name dist -o -name Pods \
  \) -prune -o -type f -print0 > "$temp_dir/files"

: > "$temp_dir/ecosystems"
while IFS= read -r -d '' file; do
  file="${file#./}"
  filename="${file##*/}"
  directory="."
  if [[ "$file" == */* ]]; then
    directory="${file%/*}"
  fi

  case "$file" in
    .github/workflows/*.yml|.github/workflows/*.yaml|action.yml|action.yaml)
      record_ecosystem github-actions .
      ;;
    .devcontainer.json|.devcontainer/devcontainer.json)
      record_ecosystem devcontainers .
      ;;
    .devcontainer/*/devcontainer.json)
      if [[ "${directory%/*}" == ".devcontainer" ]]; then
        record_ecosystem devcontainers .
      fi
      ;;
    gradle/libs.versions.toml|*/gradle/libs.versions.toml)
      if [[ "$directory" == "gradle" ]]; then
        record_ecosystem gradle .
      else
        record_ecosystem gradle "${directory%/gradle}"
      fi
      ;;
  esac

  case "$filename" in
    Gemfile|gems.rb) record_ecosystem bundler "$directory" ;;
    Dockerfile|Dockerfile.*|*.Dockerfile) record_ecosystem docker "$directory" ;;
    compose.yml|compose.yaml|compose.*.yml|compose.*.yaml|compose-*.yml|compose-*.yaml|\
      docker-compose.yml|docker-compose.yaml|docker-compose.*.yml|docker-compose.*.yaml|\
      docker-compose-*.yml|docker-compose-*.yaml)
      record_ecosystem docker-compose "$directory"
      ;;
    *.tf|*.tf.json) record_ecosystem terraform "$directory" ;;
    go.mod) record_ecosystem gomod "$directory" ;;
    uv.lock) record_ecosystem uv "$directory" ;;
    pyproject.toml)
      # A uv workspace lockfile also owns the pyproject files below it.
      if ! has_uv_lock "$directory"; then
        record_ecosystem pip "$directory"
      fi
      ;;
    requirements*.txt|requirements*.in|Pipfile|setup.py|setup.cfg)
      record_ecosystem pip "$directory"
      ;;
    package.json) record_ecosystem npm "$directory" ;;
    pom.xml) record_ecosystem maven "$directory" ;;
    build.gradle|build.gradle.kts|settings.gradle|settings.gradle.kts)
      record_ecosystem gradle "$directory"
      ;;
    *.csproj|*.fsproj|*.vbproj|packages.config|Directory.Packages.props)
      record_ecosystem nuget "$directory"
      ;;
    Cargo.toml) record_ecosystem cargo "$directory" ;;
    composer.json) record_ecosystem composer "$directory" ;;
    Chart.yaml) record_ecosystem helm "$directory" ;;
    Package.swift) record_ecosystem swift "$directory" ;;
    pubspec.yaml) record_ecosystem pub "$directory" ;;
    mix.exs) record_ecosystem mix "$directory" ;;
  esac
done < "$temp_dir/files"

LC_ALL=C sort -u "$temp_dir/ecosystems" > "$temp_dir/sorted"

mkdir -p .github
output_file="$(mktemp .github/.dependabot.yml.XXXXXX)"
cat > "$output_file" <<'EOF'
---
# This file is auto-generated, do not manually amend.
# scripts/generate-dependabot-file.sh

version: 2

# Dependency management strategy:
# ministryofjustice/modernisation-platform#8211
#
# Major and minor/patch version updates are grouped separately, with both
# checked monthly to reduce routine Dependabot PR noise.
#
# Monthly is a compromise, not the ticket's proposed fortnightly major
# and six-monthly minor/patch cadence.
#
# Dependabot alerts and security updates must be enabled separately in
# repository/org settings; security updates do not wait for this schedule.

EOF

append_settings() {
  local ecosystem="$1"
  local group_prefix="$ecosystem"
  if [[ "$ecosystem" == "github-actions" ]]; then
    group_prefix="action"
  fi

  {
    echo "    schedule:"
    echo '      interval: "monthly"'
    echo "    cooldown:"
    echo "      default-days: $dependabot_cooldown_default_days"
    echo "    groups:"
    echo "      ${group_prefix}-major:"
    echo "        update-types:"
    echo '          - "major"'
    echo "      ${group_prefix}-minor-patch:"
    echo "        update-types:"
    echo '          - "minor"'
    echo '          - "patch"'
  } >> "$output_file"
}

if [[ -s "$temp_dir/sorted" ]]; then
  echo "updates:" >> "$output_file"
else
  echo "updates: []" >> "$output_file"
fi

current_ecosystem=""
while IFS=$'\t' read -r ecosystem directory; do
  if [[ "$ecosystem" != "$current_ecosystem" ]]; then
    if [[ -n "$current_ecosystem" ]]; then
      append_settings "$current_ecosystem"
    fi
    printf '\n  - package-ecosystem: "%s"\n' "$ecosystem" >> "$output_file"
    case "$ecosystem" in
      github-actions|devcontainers) echo '    directory: "/"' >> "$output_file" ;;
      *) echo "    directories:" >> "$output_file" ;;
    esac
    current_ecosystem="$ecosystem"
  fi

  case "$ecosystem" in
    github-actions|devcontainers) continue ;;
  esac
  if [[ "$directory" == "." ]]; then
    directory=""
  fi
  # YAML single-quoted strings escape apostrophes by doubling them.
  escaped_directory="$(printf '%s' "$directory" | sed "s/'/''/g")"
  printf "      - '/%s'\n" "$escaped_directory" >> "$output_file"
done < "$temp_dir/sorted"

if [[ -n "$current_ecosystem" ]]; then
  append_settings "$current_ecosystem"
fi

chmod 644 "$output_file"
mv -f -- "$output_file" "$dependabot_file"
echo "dependabot.yml has been generated at $dependabot_file"
