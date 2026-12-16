#!/usr/bin/env bash

# Tests that this action gets its Kosli CLI, and with kosli_service_account
# named its Kosli credentials, from cyber-dojo/setup-kosli-cli, which owns the
# OIDC exchange for every cyber-dojo job. With none named, KOSLI_API_TOKEN is
# left to the caller.
#
# These tests read the YAML only. Whether Kosli accepts the exchange is shown
# by a real run of a calling repository's workflow.

readonly my_dir="$(cd "$(dirname "${0}")" && pwd)"
# shellcheck source=../bin/lib-yq.sh
source "${my_dir}/../bin/lib-yq.sh"

readonly ACTION='action.yml'

test_the_action_takes_an_optional_service_account_input()
{
  assertEquals \
    '{"required":false,"default":""}' \
    "$(query "${ACTION}" '.inputs.kosli_service_account | {required, default}')"
}

test_the_action_first_sets_up_the_cli_and_credentials_through_setup_kosli_cli()
{
  local -r expected="$(jq --null-input --compact-output '{
    if: "${{ github.ref == '"'refs/heads/main'"' }}",
    uses: "cyber-dojo/setup-kosli-cli@main",
    with: {
      version: "${{ inputs.cli_version }}",
      kosli_service_account: "${{ inputs.kosli_service_account }}"
    }
  }')"
  assertEquals \
    "${expected}" \
    "$(query "${ACTION}" '.runs.steps[0] | {if, uses, with}')"
}

test_no_other_step_installs_the_cli_or_exchanges_for_a_token()
{
  assertEquals \
    '["cyber-dojo/setup-kosli-cli@main"]' \
    "$(query "${ACTION}" '[.runs.steps[] | .uses // empty]')"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

# Prints, as compact JSON, the result of the jq filter $2 run over the YAML
# file $1, a path from the repository root.
query()
{
  _yq --output-format=json "${W}/${1}" | jq --compact-output "${2}"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

echo "::${0##*/}"
. ${my_dir}/shunit2_helpers.sh
. ${my_dir}/shunit2
