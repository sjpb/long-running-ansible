#!/bin/bash
LOGFILE="/tmp/long_job.log"
PIDFILE="/tmp/long_job.pid"

# Save our PID
echo $$ > "$PIDFILE"

echo "Starting long job at $(date)" >> "$LOGFILE"

for i in {1..20}; do
    echo "Step $i/20: doing work..." >> "$LOGFILE"
    sleep 1
done

echo "Job completed at $(date)" >> "$LOGFILE"

# Remove PID file when done
rm -f "$PIDFILE"
