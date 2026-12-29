#!/usr/bin/env bash

set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export FIXTURE_ROOT
FIXTURE_ROOT="$(mktemp -d)"
export TRACE_FILE="${FIXTURE_ROOT}/trace"

cleanup() {
  rm -f "${FIXTURE_ROOT}/environments/example.json" "${TRACE_FILE}" "${FIXTURE_ROOT}/output"
  rm -f "${FIXTURE_ROOT}/scripts"
  if [ -d "${FIXTURE_ROOT}/.state_cache" ]; then
    rm -f "${FIXTURE_ROOT}/.state_cache/bootstrap_state_files.txt"
    rmdir "${FIXTURE_ROOT}/.state_cache"
  fi
  rmdir "${FIXTURE_ROOT}/environments" "${FIXTURE_ROOT}"
}
trap cleanup EXIT

mkdir "${FIXTURE_ROOT}/environments"
ln -s "${repository_root}/scripts" "${FIXTURE_ROOT}/scripts"
printf '%s\n' '{"environments":[{"name":"development"}]}' > "${FIXTURE_ROOT}/environments/example.json"

git() {
  printf '%s\n' "${FIXTURE_ROOT}"
}

aws() {
  return 0
}

terraform() {
  case "$2" in
    init)
      if [[ "${EXPECT_TOKEN:-0}" == 1 ]]; then
        local auth
        auth="$(printf 'x-access-token:%s' 'test-token' | base64 | tr -d '\n')"
        [[ "${GIT_CONFIG_COUNT:-}" == 1 ]]
        [[ "${GIT_CONFIG_KEY_0:-}" == 'http.https://github.com/ministryofjustice/.extraheader' ]]
        [[ "${GIT_CONFIG_VALUE_0:-}" == "AUTHORIZATION: basic ${auth}" ]]
      else
        [[ -z "${GIT_CONFIG_COUNT:-}" ]]
      fi
      printf 'init\n' >> "${TRACE_FILE}"
      [[ "${FAIL_INIT:-0}" != 1 ]]
      ;;
    workspace)
      [[ -z "${GIT_CONFIG_COUNT:-}" ]]
      printf 'workspace\n' >> "${TRACE_FILE}"
      [[ "${FAIL_WORKSPACE:-0}" != 1 ]]
      ;;
    *)
      echo "Unexpected Terraform command: $*" >&2
      return 1
      ;;
  esac
}
export -f git aws terraform

EXPECT_TOKEN=1 MODULE_TOKEN=test-token bash "${repository_root}/scripts/provision-terraform-workspaces.sh" bootstrap > "${FIXTURE_ROOT}/output"
[[ "$(grep -c '^init$' "${TRACE_FILE}")" == 4 ]]
[[ "$(grep -c '^workspace$' "${TRACE_FILE}")" == 4 ]]
[[ "$(grep -c '^::add-mask::' "${FIXTURE_ROOT}/output")" == 4 ]]

: > "${TRACE_FILE}"
MODULE_TOKEN='' bash "${repository_root}/scripts/provision-terraform-workspaces.sh" bootstrap > "${FIXTURE_ROOT}/output"
[[ "$(grep -c '^init$' "${TRACE_FILE}")" == 4 ]]
[[ "$(grep -c '^workspace$' "${TRACE_FILE}")" == 4 ]]

: > "${TRACE_FILE}"
if EXPECT_TOKEN=1 MODULE_TOKEN=test-token FAIL_INIT=1 bash "${repository_root}/scripts/provision-terraform-workspaces.sh" bootstrap > "${FIXTURE_ROOT}/output" 2>&1; then
  echo "Provisioning succeeded after Terraform initialization failed" >&2
  exit 1
fi
[[ "$(grep -c '^init$' "${TRACE_FILE}")" == 1 ]]
if grep -q '^workspace$' "${TRACE_FILE}"; then
  echo "Provisioning created a workspace after initialization failed" >&2
  exit 1
fi

: > "${TRACE_FILE}"
if EXPECT_TOKEN=1 MODULE_TOKEN=test-token FAIL_WORKSPACE=1 bash "${repository_root}/scripts/provision-terraform-workspaces.sh" bootstrap > "${FIXTURE_ROOT}/output" 2>&1; then
  echo "Provisioning succeeded after workspace creation failed" >&2
  exit 1
fi
[[ "$(grep -c '^init$' "${TRACE_FILE}")" == 1 ]]
[[ "$(grep -c '^workspace$' "${TRACE_FILE}")" == 1 ]]

echo "Bootstrap workspace provisioning tests passed"
