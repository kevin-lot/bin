#!/usr/bin/env bats
# Tests of bin_install_update on darwin, with stubs of uname and brew that record the brew calls.

setup() {
  local stub_path="${BATS_TEST_TMPDIR}/bin"
  local tool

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
  # The script gets only the stubs and the tools it needs before brew: any other command
  # (colima, plutil, git, mise...) is not found and stops it, and never runs on the machine.
  for tool in bash tr; do
    ln -s "$(command -v "${tool}")" "${stub_path}/${tool}"
  done
  STUB_PATH="${stub_path}"
  export BREW_CALLS="${BATS_TEST_TMPDIR}/brew_calls"
  # the script writes in HOME: keep the real HOME safe
  export HOME="${BATS_TEST_TMPDIR}/home"
}

@test "when brew update fails, it stops before brew upgrade" {
  run env PATH="${STUB_PATH}" "${BATS_TEST_DIRNAME}/../bin_install_update"

  [ "${status}" -ne 0 ]
  [ "$(cat "${BREW_CALLS}")" = "update" ]
}
