#!/usr/bin/env bash

# Temporary file to hold the generated NeoMutt keystroke commands
CMD_FILE="/tmp/neomutt_attach_cmds_${USER}"
# Temporary file for Ranger to write its selected paths into
RANGER_SEL=$(mktemp)

# Clear out any old commands
> "$CMD_FILE"

# Launch Ranger and tell it to output the paths of selected files
ranger --choosefiles="$RANGER_SEL"

# If the user actually selected files, generate the NeoMutt commands
if [ -s "$RANGER_SEL" ]; then
    while IFS= read -r filepath; do
        # Escape backslashes and double quotes so we don't break NeoMutt's syntax
        escaped="${filepath//\\/\\\\}"
        escaped="${escaped//\"/\\\"}"
        
        # Write the exact keystrokes NeoMutt needs to attach the file
        echo "push \"<attach-file>${escaped}<enter>\"" >> "$CMD_FILE"
    done < "$RANGER_SEL"
fi

# Clean up Ranger's temporary file
rm -f "$RANGER_SEL"
