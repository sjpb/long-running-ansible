#!/bin/bash
set -euo pipefail

LOGFILE="/tmp/long_job.log"
PIDFILE="/tmp/long_job.pid"
PLAYBOOK="site.yml"

# Clear old log
: > "$LOGFILE"

# Start ansible-playbook in background
ansible-playbook "$PLAYBOOK" &
ANSIBLE_PID=$!

# Function to clean up on Ctrl+C
cleanup() {
    echo "Caught SIGINT, killing ansible-playbook and tail..."
    kill $ANSIBLE_PID 2>/dev/null || true
    kill $TAIL_PID 2>/dev/null || true
    if [ -f "$PIDFILE" ]; then
        JOB_PID=$(cat "$PIDFILE")
        kill $JOB_PID 2>/dev/null || true
    fi
    exit 1
}
trap cleanup SIGINT

# Wait for PID file
while [ ! -f "$PIDFILE" ]; do
    sleep 0.5
done

JOB_PID=$(cat "$PIDFILE")
echo "Long job started with PID $JOB_PID"

# Tail the logfile in the background
tail -n +1 -f "$LOGFILE" &
TAIL_PID=$!

# Wait for either the long job or ansible-playbook to finish
while kill -0 "$JOB_PID" 2>/dev/null || kill -0 "$ANSIBLE_PID" 2>/dev/null; do
    sleep 0.5
done

# Stop tailing
kill $TAIL_PID 2>/dev/null || true
echo "Long job finished. Wrapper exiting."
