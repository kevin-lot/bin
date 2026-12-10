#!/usr/bin/env bats
# Tests of docker_clean, with a docker stub that records its calls.

setup() {
  local stub_path="${BATS_TEST_TMPDIR}/bin"

  mkdir -p "${stub_path}"
  cat >"${stub_path}/docker" <<'STUB'
#!/usr/bin/env bash
echo "$*" >>"${DOCKER_CALLS}"
[[ "$*" == "ps --all --quiet" ]] || exit 0
printf '%s' "${DOCKER_CONTAINERS:-}"
STUB
  chmod +x "${stub_path}/docker"
  # The script gets only the stubs and bash: any other command is not found and never runs on the machine.
  ln -s "$(command -v bash)" "${stub_path}/bash"
  STUB_PATH="${stub_path}"
  export DOCKER_CALLS="${BATS_TEST_TMPDIR}/docker_calls"
}

@test "with no container, it does not call docker rm and prunes the images, then the system" {
  run env PATH="${STUB_PATH}" "${BATS_TEST_DIRNAME}/../docker_clean"

  [ "${status}" -eq 0 ]
  [ "$(cat "${DOCKER_CALLS}")" = $'ps --all --quiet\nimage prune --all --force\nsystem prune --force' ]
}

@test "with containers, it removes each container before the prune" {
  run env PATH="${STUB_PATH}" DOCKER_CONTAINERS=$'a1\nb2' "${BATS_TEST_DIRNAME}/../docker_clean"

  [ "${status}" -eq 0 ]
  [ "$(cat "${DOCKER_CALLS}")" = $'ps --all --quiet\nrm --force a1 b2\nimage prune --all --force\nsystem prune --force' ]
}
