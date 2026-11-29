#!/usr/bin/env bash
# ==============================================================================
# Resume Antigravity Arch Hyprland Chat Session
# Conversation ID: cf1aa0fa-7f08-4a97-b267-71be08ca9cb9
# Topic: Arch Linux & Hyprland Configuration
# ==============================================================================

CONVERSATION_ID="cf1aa0fa-7f08-4a97-b267-71be08ca9cb9"
WORKSPACE_DIR="/home/yeaish/repos/arch-config"

# Ensure we are in the arch-config project root
cd "$WORKSPACE_DIR" || exit 1

echo "=========================================================="
echo " Resuming Antigravity Arch Hyprland Session"
echo " ID: $CONVERSATION_ID"
echo " Workspace: $WORKSPACE_DIR"
echo "=========================================================="

exec agy --conversation "$CONVERSATION_ID" "$@"
