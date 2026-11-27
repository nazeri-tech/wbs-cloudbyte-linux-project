#!/bin/bash
set -eo pipefail

case "$1" in
    a|e|i|o|u)
        echo "vowel"
        ;;
    [a-z])
        echo "consonant"
        ;;
    *)
        echo "not a letter"
        ;;
esac

# bash ~/scratch-case.sh a        # vowel
# bash ~/scratch-case.sh b        # consonant
# bash ~/scratch-case.sh 7        # not a letter
# bash ~/scratch-case.sh hello    # not a letter
# bash ~/scratch-case.sh          # not a letter
