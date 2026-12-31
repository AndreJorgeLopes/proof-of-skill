#!/usr/bin/env bats
setup() { . "${BATS_TEST_DIRNAME}/../functions/extract_repo_group.sh"; }

@test "ssh nested group" { run extract_repo_group "git@gitlab.com:acme/platform/widgets.git"; [ "$status" -eq 0 ]; [ "$output" = "acme/platform" ]; }
@test "https single group" { run extract_repo_group "https://github.com/acme-org/gadget.git"; [ "$status" -eq 0 ]; [ "$output" = "acme-org" ]; }
@test "empty errors" { run extract_repo_group ""; [ "$status" -eq 1 ]; }
