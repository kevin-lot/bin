#!/usr/bin/env bats
# Tests of btrfs_subvolume_diff, with a btrfs stub that gives the output of find-new.

setup() {
  local stub_path="${BATS_TEST_TMPDIR}/bin"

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
  export PATH="${stub_path}:${PATH}"
}

@test "it lists each changed file one time, in order" {
  export OLD_TRANSID=10

  run "${BATS_TEST_DIRNAME}/../btrfs_subvolume_diff" "${BATS_TEST_TMPDIR}/old" "${BATS_TEST_TMPDIR}/new"

  [ "${status}" -eq 0 ]
  [ "${output}" = $'a/file\nb/file' ]
}

@test "when the old snapshot has no generation, the error names the old snapshot" {
  export OLD_TRANSID=0

  run "${BATS_TEST_DIRNAME}/../btrfs_subvolume_diff" "${BATS_TEST_TMPDIR}/old" "${BATS_TEST_TMPDIR}/new"

  [ "${status}" -eq 1 ]
  [ "${lines[0]}" = "Failed to find generation for ${BATS_TEST_TMPDIR}/old" ]
}

@test "with one argument, it shows the usage" {
  run "${BATS_TEST_DIRNAME}/../btrfs_subvolume_diff" "${BATS_TEST_TMPDIR}/old"

  [ "${status}" -eq 1 ]
  [ "${lines[0]}" = "Incorrect invocation" ]
}
