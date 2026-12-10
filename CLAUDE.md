# ~/bin: notes for Claude

Personal shell scripts on `$PATH`, one executable per file, no extension.

- Follow the [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html).
  The rules below only add to it.
- `bin_install_update` installs and updates two machines only: the professional MacBook
  (`darwin`) and the personal Fedora PC (`fedora`). Each step starts with `_draw_title "<step>"`.
- Before a commit, make sure that `mise run check` passes (shellcheck, then `shfmt --diff`).
  `mise run format` formats the scripts with the options of `.editorconfig`.
- Add each new script to the shellcheck list of the `check` task in `mise.toml`.
- `docker_clean` is destructive. Read it before you run it, and ask the user first.
- Take the tool versions from `mise.toml` only. After a version change, run
  `mise lock --platform linux-x64,macos-arm64`.
- With `errexit`, put each command that must stop the script on its own line, not on the left
  side of `&&`: `errexit` ignores a failure there (`brew update && brew upgrade` goes on when
  `brew update` fails). For the same reason, do not call a function on the left of `&&` or
  `||`, after `!`, or in an `if` or `while` condition: `errexit` is off in all its body there.

@.memory/MEMORY.md
