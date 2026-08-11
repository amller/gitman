#!/usr/bin/env bash

gitman() {
    local GITIGNORE=~/.gitignore
    local HEADER_LINES=8

	local GITIGNORE_ROOT
    GITIGNORE_ROOT="$(dirname "$(realpath "$GITIGNORE")")"

    local ABSOLUTE_PATH
    ABSOLUTE_PATH=$(realpath --no-symlinks "$1" 2>/dev/null) || {
        echo "Error: Cannot resolve path $1" >&2
        return 1
    }

    test "${ABSOLUTE_PATH#"$GITIGNORE_ROOT"/}" = "$ABSOLUTE_PATH" && {
      echo "Error: $1 is not under gitman root"
      return 2
    }

	local RELATIVE_PATH
	RELATIVE_PATH="${ABSOLUTE_PATH#"$GITIGNORE_ROOT"/}"

    IFS="/" read -ra PARTS <<< "$RELATIVE_PATH"
    local DIR=""
    for PART in "${PARTS[@]}"; do
        [[ "$PART" == "${PARTS[-1]}" ]] && break
        DIR="$DIR$PART/"
            if ! grep --quiet --line-regexp --fixed-strings "!$DIR" "$GITIGNORE" 2>/dev/null; then
                echo "!$DIR" >> "$GITIGNORE"
            fi
    done

    if grep --quiet --line-regexp --fixed-strings "!$RELATIVE_PATH" "$GITIGNORE" 2>/dev/null; then
        echo "Warn: $1 already exists in gitman-gitignore. No changes made"
        return 0
    fi

    echo "!$RELATIVE_PATH" >> "$GITIGNORE"
    local HEADER
    HEADER=$(head --lines=$HEADER_LINES $GITIGNORE)
    local BODY
    BODY=$(tail --lines=+$((HEADER_LINES + 1)) "$GITIGNORE" | sort)
    echo -e "$HEADER\n$BODY" > "$GITIGNORE"
    echo "Added $RELATIVE_PATH to gitman-gitignore"
}
