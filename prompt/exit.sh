#!/usr/bin/env bash
# Exit code segment: quiet on success, prints the code on failure.

prompt_exit_segment() {
    local code=${1:-0}
    if [ "$code" -eq 0 ]; then
        return 0
    fi
    local glyph
    glyph=$(prompt_config_value "fail_glyph" "x")
    prompt_color "38;5;203" "${glyph}${code}"
}
