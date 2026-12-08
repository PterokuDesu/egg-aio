#!/bin/bash
cd /home/container || exit 1

STARTUP_CMD=$(echo "${STARTUP:-aio-start}" | sed -e 's/{{/${/g' -e 's/}}/}/g')
echo ":/home/container$ ${STARTUP_CMD}"

eval "exec ${STARTUP_CMD}"
