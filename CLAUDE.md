# ~/bin: notes for Claude

Personal shell scripts on `$PATH`, one executable per file, no extension.

- Follow the [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html).
  The rules below only add to it.
- `bin_install_update` installs and updates two machines only: the professional MacBook
  (`darwin`) and the personal Fedora PC (`fedora`). Each step starts with `_draw_title "<step>"`.
- Before a commit, make sure that `mise run check` passes (shellcheck, then `shfmt --diff`).
  `mise run format` formats the scripts with the options of `.editorconfig`.
- Add each new script to the shellcheck list of the `check` task in `mise.toml`.
- Scripts like `docker_clean` and `reset_jetbrains` are destructive. Read them before you run
  them, and ask the user first.
- Take the tool versions from `mise.toml` only. After a version change, run
  `mise lock --platform linux-x64,macos-arm64`.
- With `errexit`, put each command that must stop the script on its own line, not on the left
  side of `&&`: `errexit` ignores a failure there (`brew update && brew upgrade` goes on when
  `brew update` fails). Call a function with `if`, not on the right of `&&` or `||`: `errexit`
  is off in its body there.

@.memory/MEMORY.md
