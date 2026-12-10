# ~/bin: notes for Claude

Personal shell scripts on `$PATH`, one executable per file, no extension.

- `bin_install_update` installs and updates two machines only: the professional MacBook
  (`darwin`) and the personal Fedora PC (`fedora`). Each step starts with `_draw_title "<step>"`.
- Before a commit, make sure that `mise run check` (shellcheck, then `shfmt --diff`) and
  `mise run test` pass.
  `mise run format` formats the scripts with the options of `.editorconfig`.
- Tests are in `test/` (bats, with stubs of the commands on `PATH`). Run them with `mise run test`.
  Add a test next to each change of behaviour.
- Scripts like `docker_clean` and `reset_jetbrains` are destructive. Read them before you run
  them, and ask the user first.
- Take the tool versions from `mise.toml` only. After a version change, run
  `mise lock --platform linux-x64,macos-arm64`.
- Variables: UPPERCASE for globals, lowercase for `local`.

@.memory/MEMORY.md
