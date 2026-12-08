#!/bin/bash
cd /home/container || exit 1
STARTUP_CMD=$(echo "${STARTUP:-aio-start}" | sed -e 's/{{/${/g' -e 's/}}/}/g')
eval "exec ${STARTUP_CMD}"
