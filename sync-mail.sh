#!/bin/bash
set -euo pipefail

case "$#" in
    0) ;;
    1)
        case "$1" in
            --dry) ;;
            --version) exec imapsync --version ;;
            *) printf 'Usage: sync-mail [--dry | --version]\n' >&2; exit 2 ;;
        esac
        ;;
    *) printf 'Usage: sync-mail [--dry | --version]\n' >&2; exit 2 ;;
esac

credentials=/run/sync-mail
for file in ovh-user ovh-password gmail-user gmail-password; do
    if [[ ! -r "$credentials/$file" || ! -s "$credentials/$file" ]]; then
        printf 'Missing, empty or unreadable credential file: %s\n' "$credentials/$file" >&2
        exit 1
    fi
done

common=(
    --host1 ssl0.ovh.net --ssl1
    --user1 "$(<"$credentials/ovh-user")" --passfile1 "$credentials/ovh-password"
    --user2 "$(<"$credentials/gmail-user")" --passfile2 "$credentials/gmail-password"
    --gmail2 --noexpunge1 --nofoldersizes --nofoldersizesatend --nolog
)

imapsync "${common[@]}" \
    --f1f2 'Archive=[Gmail]/All Mail' --folderlast 'Archive' \
    --exclude '^Automatic mails$' --maxage 7 "$@"

exec imapsync "${common[@]}" --folder INBOX --delete2 --minage 1 "$@"
