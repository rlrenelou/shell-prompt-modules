#!/usr/bin/env bash
# Git segment: branch name plus a dirty marker.

prompt_git_segment() {
    command -v git >/dev/null 2>&1 || return 0
    local branch mark="" glyph
    branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null)
    if [ -z "$branch" ]; then
        branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0
    fi
    [ -n "$branch" ] || return 0
    if [ -n "$(git status --porcelain --ignore-submodules 2>/dev/null | head -n1)" ]; then
        mark=$(prompt_config_value "dirty_mark" "*")
    fi
    glyph=$(prompt_config_value "branch_glyph" "on")
    prompt_color "38;5;114" "${glyph} ${branch}${mark}"
}
