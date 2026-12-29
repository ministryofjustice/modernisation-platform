#!/bin/bash

set -e

# This script runs terraform init with input set to false and no color outputs, suitable for running as part of a CI/CD pipeline.
# You need to pass through a Terraform directory as an argument, e.g.
# sh terraform-init.sh terraform/environments
# If MODULE_TOKEN (a GitHub App token with contents:read) is set, it is used to authenticate git clones of private modules.

if [ -z "$1" ]; then
  echo "Unsure where to run terraform, exiting"
  exit 1
else
  if [ -n "${MODULE_TOKEN:-}" ]; then
    auth=$(printf 'x-access-token:%s' "$MODULE_TOKEN" | base64 | tr -d '\n')
    echo "::add-mask::$auth"
    export GIT_CONFIG_COUNT=1
    export GIT_CONFIG_KEY_0=http.https://github.com/ministryofjustice/.extraheader
    export GIT_CONFIG_VALUE_0="AUTHORIZATION: basic $auth"
  fi
  terraform -chdir="$1" init -input=false -no-color
fi
