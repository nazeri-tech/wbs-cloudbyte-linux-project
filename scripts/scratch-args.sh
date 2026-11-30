#!/bin/bash
# Usage: bash scratch-args.sh --name <name>
# Usage: bash scratch-args.sh --name <name> --shout
set -eo pipefail

NAME=""
SHOUT=false

while [ $# -gt 0 ]; do
    case "$1" in
        --name)
            NAME="$2"
            shift 2
            ;;
        --shout)
            SHOUT=true
            shift
            ;;
        *)
            echo "Error: unknown argument '$1'."
            exit 1
            ;;
    esac
done

if [ -z "$NAME" ]; then
    echo "(no name set)"
    exit 0
fi

if [ "$SHOUT" = true ]; then
    echo "HELLO, ${NAME^^}"
else
    echo "Hello, $NAME"
fi

# bash ~/scratch-args.sh --name Asha            # Hello, Asha
# bash ~/scratch-args.sh --name Asha --shout    # HELLO, ASHA
# bash ~/scratch-args.sh --shout --name Asha    # HELLO, ASHA
# bash ~/scratch-args.sh --bogus                # Error: unknown argument '--bogus'.
