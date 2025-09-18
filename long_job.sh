#!/bin/bash
# long_job.sh - demo long-running job

LOGFILE="/tmp/long_job.log"

echo "Starting long job at $(date)" | tee -a "$LOGFILE"

for i in {1..20}; do
    echo "Step $i/20: doing work..." | tee -a "$LOGFILE"
    sleep 1
done

echo "Job completed at $(date)" | tee -a "$LOGFILE"