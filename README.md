# shell-prompt-modules

A modular bash prompt. Each segment is a small function, and `PROMPT_COMMAND`
rebuilds `PS1` from whichever modules are loaded. No framework, no daemon, no
subshells beyond the git calls you ask for.

## Quick start

```sh
git clone https://github.com/rlrenelou/shell-prompt-modules ~/.config/shell-prompt
printf '%s\n' 'PROMPT_ROOT="$HOME/.config/shell-prompt"' 'source "$PROMPT_ROOT/.bashrc"' >> ~/.bashrc
exec bash -l
```

Inside a dirty repo, right after `false`:

```text
on main* ~/src/parser
$ false
x1 on main* ~/src/parser
$
```

The leading `x1` is the exit segment; it stays quiet while commands succeed.

## How it works

- `.bashrc` sources `prompt/core.sh`, `prompt/git.sh`, `prompt/exit.sh`, then installs the hook.
- `prompt_install` appends `prompt_render` to `PROMPT_COMMAND` and skips the add when it is already there.
- `prompt_render` grabs `$?` first, then calls `prompt_<name>_segment` for each entry in `PROMPT_SEGMENTS`.
- A module that is missing or prints nothing is skipped, so you can drop one and reload.
- Colour output is wrapped in `\001`/`\002` so readline keeps the cursor honest.

## Segments

| Segment | Function | Output |
| --- | --- | --- |
| `exit` | `prompt_exit_segment` | `x<code>` on failure, empty on success |
| `git` | `prompt_git_segment` | `on <branch>`, plus `*` for a dirty tree |
| `path` | `prompt_path_segment` | shortened `$PWD` with `~` collapsed |

## Configuration

`config/prompt.json` holds the glyphs. Flat string keys only: the reader is a
`grep`, so nested objects are ignored on purpose.

| Key | Default | Used by |
| --- | --- | --- |
| `branch_glyph` | `on` | git segment |
| `dirty_mark` | `*` | git segment |
| `fail_glyph` | `x` | exit segment |

Environment overrides: `PROMPT_SEGMENTS`, `PROMPT_SEP`, `PROMPT_PATH_DEPTH`,
`PROMPT_ACCENT`, `PROMPT_CONFIG`, and `PROMPT_VERBOSE=1` for stderr tracing.

## Tests

```sh
bash tests/run.sh
```

The harness sources the modules, strips ANSI codes with `sed`, and compares
plain text. It needs `git` on `PATH`; those checks are skipped without it.

## Caveats

- `PROMPT_COMMAND` ordering matters: this hook runs after anything you prepend.
- The git segment shells out twice per prompt when the tree is dirty.
- `path` keeps three trailing components by default; raise `PROMPT_PATH_DEPTH` for deeper trees.
- bash 4.3+ only, since it leans on `BASH_SOURCE` and array slicing.
