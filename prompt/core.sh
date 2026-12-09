#!/usr/bin/env bash
# Segment engine: turns PROMPT_SEGMENTS into PS1 on every prompt tick.

PROMPT_DIR=${PROMPT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}
PROMPT_CONFIG=${PROMPT_CONFIG:-$PROMPT_DIR/../config/prompt.json}

PROMPT_SEGMENTS=(exit git path)
PROMPT_SEP=${PROMPT_SEP:-" "}
PROMPT_ACCENT=${PROMPT_ACCENT:-"38;5;110"}
PROMPT_PATH_DEPTH=${PROMPT_PATH_DEPTH:-3}
PROMPT_VERBOSE=${PROMPT_VERBOSE:-0}

# Read one flat string key from the JSON config. Nested values are ignored.
prompt_config_value() {
    local key=$1 fallback=$2 raw=""
    if [ -r "$PROMPT_CONFIG" ]; then
        raw=$(grep -o '"'"$key"'"[[:space:]]*:[[:space:]]*"[^"]*"' "$PROMPT_CONFIG" | head -n1)
        raw=${raw#*:}
        raw=$(printf '%s' "$raw" | sed 's/^[[:space:]]*"//; s/"$//')
    fi
    printf '%s' "${raw:-$fallback}"
}

# Wrap text in an ANSI colour, marked non-printing so readline stays aligned.
prompt_color() {
    local code=$1 text=$2
    printf '\001\033[%sm\002%s\001\033[0m\002' "$code" "$text"
}

# Shorten $PWD to the last PROMPT_PATH_DEPTH components.
prompt_path_segment() {
    local dir=${PWD/#$HOME/\~}
    local max=${PROMPT_PATH_DEPTH:-3} out="" part i
    local -a parts=()
    local IFS=/
    read -r -a parts <<< "$dir"
    local total=${#parts[@]} start=0
    if [ "$total" -gt "$max" ]; then
        start=$((total - max))
        out="..."
    fi
    for ((i = start; i < total; i++)); do
        part=${parts[i]}
        [ -n "$part" ] || continue
        out="${out:+$out/}$part"
    done
    [ -n "$out" ] || out="/"
    prompt_color "$PROMPT_ACCENT" "$out"
}

# Rebuild PS1. Runs as the PROMPT_COMMAND hook, so $? is the last status.
prompt_render() {
    local code=$? segment fn piece out=""
    for segment in "${PROMPT_SEGMENTS[@]}"; do
        fn="prompt_${segment}_segment"
        declare -F "$fn" >/dev/null 2>&1 || continue
        piece=$("$fn" "$code")
        [ -n "$piece" ] || continue
        out="${out:+$out$PROMPT_SEP}$piece"
    done
    PS1="${out}${PROMPT_SEP}\$ "
    if [ "$PROMPT_VERBOSE" -eq 1 ]; then
        printf 'prompt: %s\n' "${PROMPT_SEGMENTS[*]}" >&2
    fi
    return 0
}

# Append the hook once; re-sourcing a module must not stack duplicates.
prompt_install() {
    case ";${PROMPT_COMMAND:-};" in
        *";prompt_render;"*) return 0 ;;
    esac
    PROMPT_COMMAND="prompt_render${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
}
