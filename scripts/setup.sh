#!/bin/bash

set -e

if [ "$EUID" -eq 0 ]; then
    echo "Error: Do not run setup.sh as root/sudo."
    echo "Run it as your normal user: ./scripts/setup.sh"
    echo "The script will invoke sudo when needed."
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$SCRIPT_DIR/install.sh"
"$SCRIPT_DIR/link.sh"
"$SCRIPT_DIR/services.sh"
"$SCRIPT_DIR/finish.sh"
