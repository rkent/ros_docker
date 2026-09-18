#!/bin/bash
# Parameter #1: distro name (default: rolling)
# Parameters #2+: command to execute (optional, defaults to interactive shell)
# Environment: VARIANT - variant to use (default: ros-base)
set -x
if [ -f extra_run.bash ]; then source extra_run.bash; fi
DISTRO=${1:-kilted}
VARIANT=${VARIANT:-ros-base}
ROS_DOMAIN_ID=${ROS_DOMAIN_ID:-0}

# Shift to get the command arguments (everything after distro name)
shift

RANDOM_NUM=$(( (RANDOM) + 1 ))
HOSTNAME=${DISTRO}-${VARIANT}-${RANDOM_NUM}
docker run -it --rm --hostname ${HOSTNAME} --name ${HOSTNAME} \
  --volume ./:/workspace \
  --volume /home/$(whoami)/.ros:/home/$(whoami)/.ros \
  --volume /dev/shm:/dev/shm \
  --net=host --ipc=host --pid=host \
  --cap-add=SYS_PTRACE --security-opt seccomp=unconfined \
  -e COLUMNS=$COLUMNS -e LINES=$LINES \
  -e ROS_DOMAIN_ID=${ROS_DOMAIN_ID} \
  ${EXTRA_RUN_ARGS:-} \
  ros-local:${DISTRO}-${VARIANT} \
  "$@"
