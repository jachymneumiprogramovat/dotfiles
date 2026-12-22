#!/usr/bin/env bash

OAUTH_SCRIPT="$HOME/.config/neomutt/mutt_oauth2.py"
TOKEN_PATH="$HOME/.password-store/mail/cuni-oauth.gpg"
EMAIL="31860163@o365.cuni.cz"
CACHE_FILE="/tmp/cuni_unread_count"

check_mail() {
    local ACCESS_TOKEN UNREAD_COUNT PREV_COUNT NEW_MAILS
    ACCESS_TOKEN=$("$OAUTH_SCRIPT" "$TOKEN_PATH" 2>/dev/null)

    if [ -n "$ACCESS_TOKEN" ]; then
        UNREAD_COUNT=$(python3 - "$EMAIL" "$ACCESS_TOKEN" <<'EOF'
import imaplib, re, sys
user, token = sys.argv[1], sys.argv[2]
auth_string = f"user={user}\x01auth=Bearer {token}\x01\x01".encode()
try:
    with imaplib.IMAP4_SSL("outlook.office365.com", 993) as M:
        M.authenticate("XOAUTH2", lambda _: auth_string)
        status, data = M.status("INBOX", "(UNSEEN)")
        if status == "OK":
            match = re.search(r"UNSEEN (\d+)", data[0].decode())
            print(match.group(1) if match else 0)
except Exception:
    pass
EOF
)
        if [ -n "$UNREAD_COUNT" ]; then
            PREV_COUNT=0
            [ -f "$CACHE_FILE" ] && PREV_COUNT=$(cat "$CACHE_FILE")

            if [ "$UNREAD_COUNT" -gt "$PREV_COUNT" ] 2>/dev/null; then
                NEW_MAILS=$((UNREAD_COUNT - PREV_COUNT))
                notify-send -u normal -i mail-unread "Charles University Mail" "You have $NEW_MAILS new message(s) ($UNREAD_COUNT unread total)."
            fi

            echo "$UNREAD_COUNT" > "$CACHE_FILE"
        fi
    fi
}

if [ "$1" = "--once" ]; then
    check_mail
    exit 0
fi

while true; do
    check_mail
    sleep 300
done
