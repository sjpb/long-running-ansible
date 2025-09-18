#!/bin/bash
set -euo pipefail

LOGFILE="/tmp/long_job.log"
PIDFILE="/tmp/long_job.pid"
PLAYBOOK="site.yml"

# Clear old log
: > "$LOGFILE"

# Start ansible-playbook (launches the job asynchronously)
ansible-playbook "$PLAYBOOK"

# Wait for PID file to appear
echo "Waiting for long job to start..."
while [ ! -f "$PIDFILE" ]; do
    sleep 0.5
done

# Read the PID
JOB_PID=$(cat "$PIDFILE")
echo "Long job started with PID $JOB_PID"

# Tail the log in the background
tail -n +1 -f "$LOGFILE" &
TAIL_PID=$!

# Wait for the job itself to finish
while kill -0 "$JOB_PID" 2>/dev/null; do
    sleep 0.5
done

# Stop tailing
kill $TAIL_PID
echo "Long job finished."
