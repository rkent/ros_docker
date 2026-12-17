#!/bin/bash
# Parameter #1: distro name (default: jazzy)
# Parameters #2+: command to execute (optional, defaults to interactive shell)
# Environment: VARIANT - variant to use (default: ros-base)
#              NETWORK - docker network mode (default: host; e.g. none to isolate)
#              PID_MODE - host (default) or private (the container's own PID namespace)
#              WORKSPACE_MOUNT - docker --volume spec for the workspace (default: ./:/workspace;
#                e.g. /path/to/ws:/workspace:ro to mount another folder read-only)
set -x
# Workspace-specific config files live in ./config_docker (falls back to ./)
CONFIG_DIR=config_docker
if [ ! -d "$CONFIG_DIR" ]; then CONFIG_DIR=.; fi
if [ -f $CONFIG_DIR/extra_run.bash ]; then source $CONFIG_DIR/extra_run.bash; fi

# Pass the variables in the workspace's .env (lines like "export NAME=value") into the
# container. Tracing is off while it is read, so set -x does not print the values.
ENV_ARGS=()
if [ -f .env ]; then
  { set +x; } 2>/dev/null
  set -a; source ./.env; set +a
  for name in $(sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*)=.*/\2/p' .env); do
    ENV_ARGS+=(-e "$name")
  done
  set -x
fi

DISTRO=${1:-jazzy}
VARIANT=${VARIANT:-ros-base}
ROS_DOMAIN_ID=${ROS_DOMAIN_ID:-0}
NETWORK=${NETWORK:-host}
PID_MODE=${PID_MODE:-host}
PID_ARGS=""
if [ "$PID_MODE" != "private" ]; then PID_ARGS="--pid=${PID_MODE}"; fi

# Shift to get the command arguments (everything after distro name)
shift

# Allocate a TTY only when there is one (scripts, CI and agents run without one,
# and "docker run -t" then fails with "the input device is not a TTY").
TTY_ARGS="-i"
if [ -t 0 ] && [ -t 1 ]; then TTY_ARGS="-it"; fi

RANDOM_NUM=$(( (RANDOM) + 1 ))
HOSTNAME=${DISTRO}-${VARIANT}-${RANDOM_NUM}
docker run ${TTY_ARGS} --rm --hostname ${HOSTNAME} --name ${HOSTNAME} \
  --volume "${WORKSPACE_MOUNT:-./:/workspace}" \
  --volume /home/$(whoami)/.ros:/home/$(whoami)/.ros \
  --volume /dev/shm:/dev/shm \
  --net=${NETWORK} --ipc=host ${PID_ARGS} \
  --cap-add=SYS_PTRACE --security-opt seccomp=unconfined \
  -e COLUMNS=$COLUMNS -e LINES=$LINES \
  -e ROS_DOMAIN_ID=${ROS_DOMAIN_ID} \
  ${EXTRA_RUN_ARGS:-} \
  "${ENV_ARGS[@]}" \
  ros-local:${DISTRO}-${VARIANT} \
  "$@"
