#!/bin/bash
set -euo pipefail

LOGFILE="/tmp/long_job.log"
PLAYBOOK="site.yml"

# Clear old log
: > "$LOGFILE"

# Start ansible-playbook (launches the job asynchronously)
ansible-playbook "$PLAYBOOK"

# Wait for the job to exist and tail its log
echo "Tailing log: $LOGFILE"
tail -n +1 -f "$LOGFILE" &
TAIL_PID=$!

# Wait until the long job finishes
while pgrep -f "long_job.sh" >/dev/null; do
    sleep 1
done

# Stop tailing
kill $TAIL_PID
echo "Long job finished."
