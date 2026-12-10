#!/usr/bin/env bats
# Tests of btrfs_subvolume_diff, with a btrfs stub that gives the output of find-new.

setup() {
  local stub_path="${BATS_TEST_TMPDIR}/bin"
  local tool

  # btrfs and the GNU long options of cut exist only on Linux: the BSD cut of macOS rejects them.
  [[ "$(uname -s)" == "Linux" ]] || skip "btrfs runs only on Linux"
  mkdir -p "${stub_path}" "${BATS_TEST_TMPDIR}/old" "${BATS_TEST_TMPDIR}/new"
  cat >"${stub_path}/btrfs" <<'STUB'
#!/usr/bin/env bash
# btrfs subvolume find-new <path> <transid>
[[ "$3" == *"/new" ]] || {
  echo "transid marker was ${OLD_TRANSID}"
  exit 0
}
echo "inode 257 file offset 0 len 4096 disk start 0 offset 0 gen 12 flags NONE b/file"
echo "inode 258 file offset 0 len 4096 disk start 0 offset 0 gen 12 flags NONE a/file"
echo "inode 258 file offset 4096 len 4096 disk start 0 offset 0 gen 12 flags NONE a/file"
echo "transid marker was 12"
STUB
  chmod +x "${stub_path}/btrfs"
  # The script gets only the stubs and the tools of its pipeline: any other command is not found.
  for tool in bash cut sed sort; do
    ln -s "$(command -v "${tool}")" "${stub_path}/${tool}"
  done
  STUB_PATH="${stub_path}"
}

@test "it lists each changed file one time, in order" {
  run env PATH="${STUB_PATH}" OLD_TRANSID=10 "${BATS_TEST_DIRNAME}/../btrfs_subvolume_diff" "${BATS_TEST_TMPDIR}/old" "${BATS_TEST_TMPDIR}/new"

  [ "${status}" -eq 0 ]
  [ "${output}" = $'a/file\nb/file' ]
}

@test "when the old snapshot has no generation, the error names the old snapshot" {
  run env PATH="${STUB_PATH}" OLD_TRANSID=0 "${BATS_TEST_DIRNAME}/../btrfs_subvolume_diff" "${BATS_TEST_TMPDIR}/old" "${BATS_TEST_TMPDIR}/new"

  [ "${status}" -eq 1 ]
  [ "${lines[0]}" = "Failed to find generation for ${BATS_TEST_TMPDIR}/old" ]
}

@test "with one argument, it shows the usage" {
  run env PATH="${STUB_PATH}" "${BATS_TEST_DIRNAME}/../btrfs_subvolume_diff" "${BATS_TEST_TMPDIR}/old"

  [ "${status}" -eq 1 ]
  [ "${lines[0]}" = "Incorrect invocation" ]
}
