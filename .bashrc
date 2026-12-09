# shellcheck shell=bash
# Entry point: load the segment modules, then install the PROMPT_COMMAND hook.

PROMPT_ROOT="${PROMPT_ROOT:-$HOME/.config/shell-prompt}"

for module in core git exit; do
    file="$PROMPT_ROOT/prompt/$module.sh"
    if [ -r "$file" ]; then
        # shellcheck source=/dev/null
        . "$file"
    else
        printf 'prompt: missing module %s\n' "$file" >&2
    fi
done

if declare -F prompt_install >/dev/null 2>&1; then
    prompt_install
fi
