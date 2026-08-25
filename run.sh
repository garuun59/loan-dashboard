#!/usr/bin/env bash

# Exit immediately if a command fails
set -e

# Get the directory where this script lives
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$SCRIPT_DIR"

echo "Starting Node server..."

# Start node in background
node server.js &
NODE_PID=$!

# Wait a moment to allow server to initialize
sleep 2

# Check if node is still running
if ! ps -p $NODE_PID > /dev/null; then
    echo "Error: Node server failed to start."
    exit 1
fi

echo "Opening index.html in default browser..."

# Open index.html using default system browser (Fedora uses xdg-open)
xdg-open "$SCRIPT_DIR/index.html" > /dev/null 2>&1 &

echo "Server is running (PID: $NODE_PID)"
echo "Press Ctrl+C to stop."

# Trap Ctrl+C to gracefully stop node
trap "echo 'Stopping server...'; kill $NODE_PID; exit 0" INT

# Keep script alive while node runs
wait $NODE_PID
