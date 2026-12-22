#!/usr/bin/env bash
# Human-in-the-loop reproduction loop.
# Copy this file, edit the steps below, and run it.
# The agent edits the copy; the user runs it in their own interactive terminal
# (on Windows, Git Bash) and follows the prompts.
#
# Usage:
#   bash hitl-loop.template.sh
#
# Helpers:
#   step "<instruction>"            → show instruction, wait for Enter
#   capture VAR "<question>"        → read a one-line typed answer into VAR
#   capture_lines VAR "<question>"  → read pasted text into VAR, until a line
#                                     containing only END
#
# Use `capture_lines` for anything pasted. `capture` takes one line, so the rest
# of a paste would answer later prompts, or reach the user's shell as commands.
#
# At the end, the verdict and captured values are printed for the user to paste
# back to the agent. Exit code: 1 = RED (bug reproduced), 0 = GREEN, 2 = UNCLEAR.
#
# Captured values end up in front of the agent, so never capture secrets:
# capture observations, and leave signing in to the user as a `step`.

set -euo pipefail

step() {
  printf '\n>>> %s\n' "$1"
  read -r -p "    [Enter when done] " _
}

capture() {
  local var="$1" question="$2" answer
  printf '\n>>> %s\n' "$question"
  read -r -p "    > " answer
  printf -v "$var" '%s' "$answer"
}

capture_lines() {
  local var="$1" question="$2" line text="" ended=""
  printf '\n>>> %s\n' "$question"
  printf '    [Paste, press Enter, then type END on its own line]\n'
  while IFS= read -r line; do
    line="${line%$'\r'}"
    if [[ "$line" == "END" ]]; then ended=1; break; fi
    text+="$line"$'\n'
  done
  if [[ -z "$ended" ]]; then
    printf 'Input ended before END; aborting.\n' >&2
    exit 2
  fi
  printf -v "$var" '%s' "${text%$'\n'}"
}

# --- edit below ---------------------------------------------------------

step "Open the app at http://localhost:3000 and sign in."

# Ask about the user's exact symptom, so a different failure isn't a RED.
capture REPRODUCED "Click 'Export'. Did it show 'Export failed'? (y/n)"

capture_lines ERROR_MSG "Paste the error message, secrets removed (or just END if none):"

case "$REPRODUCED" in
  [yY]*) VERDICT=RED; STATUS=1 ;;
  [nN]*) VERDICT=GREEN; STATUS=0 ;;
  *) VERDICT=UNCLEAR; STATUS=2 ;;
esac

printf '\nBefore pasting this back, replace any token, password or cookie with <REDACTED>.\n'
printf '\n--- Captured ---\n'
printf 'VERDICT=%s\n' "$VERDICT"
printf 'REPRODUCED=%s\n' "$REPRODUCED"
printf 'ERROR_MSG:\n%s\n' "$ERROR_MSG"
printf -- '--- End ---\n'

# --- edit above ---------------------------------------------------------

exit "$STATUS"
