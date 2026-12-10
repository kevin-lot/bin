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
  export DOCKER_CALLS="${BATS_TEST_TMPDIR}/docker_calls"
  export PATH="${stub_path}:${PATH}"
}

@test "with no container, it does not call docker rm and prunes the images, then the system" {
  run "${BATS_TEST_DIRNAME}/../docker_clean"

  [ "${status}" -eq 0 ]
  [ "$(cat "${DOCKER_CALLS}")" = $'ps --all --quiet\nimage prune --all --force\nsystem prune --force' ]
}

@test "with containers, it removes each container before the prune" {
  export DOCKER_CONTAINERS=$'a1\nb2'

  run "${BATS_TEST_DIRNAME}/../docker_clean"

  [ "${status}" -eq 0 ]
  [ "$(cat "${DOCKER_CALLS}")" = $'ps --all --quiet\nrm --force a1 b2\nimage prune --all --force\nsystem prune --force' ]
}
