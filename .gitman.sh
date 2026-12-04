#!/usr/bin/env bash

gitman() {
  local GITIGNORE=~/.gitignore
  local HEADER_LINES=8

  if test "$#" -ne 1 -o -z "${1-}"; then
    echo "Usage: gitman <path>" >&2
    return 1
  fi

	local GITIGNORE_ROOT
  GITIGNORE_ROOT="$(dirname "$(realpath "$GITIGNORE")")"

  local ABSOLUTE_PATH
  ABSOLUTE_PATH=$(realpath --no-symlinks -- "$1" 2>/dev/null) || {
    echo "Error: Cannot resolve path $1" >&2
    return 2
  }

  if test "${ABSOLUTE_PATH#"$GITIGNORE_ROOT"/}" = "$ABSOLUTE_PATH"; then
    echo "Error: $1 is not under gitman root" >&2
    return 3
  fi

	local RELATIVE_PATH
	RELATIVE_PATH="${ABSOLUTE_PATH#"$GITIGNORE_ROOT"/}"

  if grep --quiet --line-regexp --fixed-strings -- "!$RELATIVE_PATH" "$GITIGNORE" 2>/dev/null; then
    echo "Warning: $1 already exists in gitman-gitignore" >&2
    return 0
  fi

  local -a PARTS
  IFS="/" read -ra PARTS <<< "$RELATIVE_PATH"

  local DIR=""
  local LAST_INDEX=$(( ${#PARTS[@]} - 1 ))
  local i

  for (( i = 0; i < LAST_INDEX; i++ )); do
    DIR="$DIR${PARTS[i]}/"
      if ! grep --quiet --line-regexp --fixed-strings -- "!$DIR" "$GITIGNORE" 2>/dev/null; then
        echo "!$DIR" >> "$GITIGNORE"
      fi
  done

  echo "!$RELATIVE_PATH" >> "$GITIGNORE"
  local HEADER
  HEADER=$(head --lines="$HEADER_LINES" "$GITIGNORE")
  local BODY
  BODY=$(tail --lines=+$((HEADER_LINES + 1)) "$GITIGNORE" | LC_ALL=C sort)
  printf '%s\n%s\n' "$HEADER" "$BODY" > "$GITIGNORE"
  echo "Added $RELATIVE_PATH to gitman-gitignore"
}
