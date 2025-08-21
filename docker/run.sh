#!/bin/bash
# Parameter #1: base variant to load.
if [ -f extra_run.bash ]; then source extra_run.bash; fi
DISTRO=${1:-rolling}
VARIANT=${2:-ros-base}

RANDOM_NUM=$(( (RANDOM) + 1 ))
HOSTNAME=${DISTRO}-${VARIANT}-${RANDOM_NUM}
docker run -it --rm --hostname ${HOSTNAME} --name ${HOSTNAME} \
  --volume ./:/workspace \
  --net=host --ipc=host --pid=host \
  -e COLUMNS=$COLUMNS -e LINES=$LINES \
  ${EXTRA_RUN_ARGS:-} \
  ros-local:${DISTRO}-${VARIANT}
