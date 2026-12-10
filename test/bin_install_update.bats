#!/usr/bin/env bats
# Tests of bin_install_update on darwin, with stubs of uname and brew that record the brew calls.

setup() {
  local stub_path="${BATS_TEST_TMPDIR}/bin"

  mkdir -p "${stub_path}" "${BATS_TEST_TMPDIR}/home"
  cat >"${stub_path}/uname" <<'STUB'
#!/usr/bin/env bash
echo "Darwin"
STUB
  cat >"${stub_path}/brew" <<'STUB'
#!/usr/bin/env bash
echo "$*" >>"${BREW_CALLS}"
[[ "$1" != "update" ]]
STUB
  chmod +x "${stub_path}/uname" "${stub_path}/brew"
  export BREW_CALLS="${BATS_TEST_TMPDIR}/brew_calls"
  # the script writes in HOME: keep the real HOME safe
  export HOME="${BATS_TEST_TMPDIR}/home"
  export PATH="${stub_path}:${PATH}"
}

@test "when brew update fails, it stops before brew upgrade" {
  run "${BATS_TEST_DIRNAME}/../bin_install_update"

  [ "${status}" -ne 0 ]
  [ "$(cat "${BREW_CALLS}")" = "update" ]
}
