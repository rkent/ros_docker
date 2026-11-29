#!/bin/bash
# Workspace-specific config files live in ./config_docker (falls back to ./)
CONFIG_DIR=config_docker
if [ ! -d "$CONFIG_DIR" ]; then CONFIG_DIR=.; fi
if [ -f $CONFIG_DIR/extra_build.bash ]; then source $CONFIG_DIR/extra_build.bash; fi

set -x
SCRIPT_DIR=`dirname $( readlink -m $( type -p $0 ))`

# Parameter #1: base variant to load.
DISTRO="${1:-jazzy}"
VARIANT="${2:-ros-base}"
GITCONFIG="$(cat ~/.gitconfig || '')"
PIP_REQUIREMENTS="$(cat $CONFIG_DIR/pip_requirements.txt 2>/dev/null)"
APT_REQUIREMENTS="$(cat $CONFIG_DIR/apt_requirements.txt 2>/dev/null)"
BASHRC="$(cat $SCRIPT_DIR/image/bashrc || '')"
if [ -f $CONFIG_DIR/extra_bashrc.bash ]; then
  EXTRA_BASHRC="$(cat $CONFIG_DIR/extra_bashrc.bash)"
else
  EXTRA_BASHRC=""
fi
BASHRC="${BASHRC}\n${EXTRA_BASHRC}"
ROSENTRYPOINT="$(cat $SCRIPT_DIR/image/ros_entrypoint.sh || '')"

# copy the workspace files so that build can install them.
# Exclude any package.xml under a build/install/log directory (colcon
# output can live nested inside a source repo, not just at the workspace
# root), otherwise rosdep sees both the source and installed copy of a
# package and errors out on the "duplicate" name.
rm -rf .packages
mkdir -p .packages
_PACKAGES=$(find -L . -name "package.xml" -not -path "*/build/*" -not -path "*/install/*" -not -path "*/log/*")
if [ -z "$_PACKAGES" ]; then
  echo "No packages found, skipping copy."
else
  cp --parents $_PACKAGES .packages/
  rm -rf .packages/install
fi

PIP_FIX="--break-system-packages"
if [[ $DISTRO == "humble" ]]; then
  PIP_FIX=""
fi
docker build -f $SCRIPT_DIR/image/Dockerfile \
  --build-arg DISTRO=${DISTRO} \
  --build-arg USERNAME=$(whoami) \
  --build-arg UID=$(id -u) --build-arg GID=$(id -g) \
  --build-arg VARIANT=${VARIANT} -t ros-local:${DISTRO}-${VARIANT} \
  --build-arg PIP_REQUIREMENTS="${PIP_REQUIREMENTS}" \
  --build-arg APT_REQUIREMENTS="${APT_REQUIREMENTS}" \
  --build-arg GITCONFIG="${GITCONFIG}" \
  --build-arg BASHRC="${BASHRC}" \
  --build-arg ROSENTRYPOINT="${ROSENTRYPOINT}" \
  --build-arg EARLY_BUILD_RUN="${EARLY_BUILD_RUN:-}" \
  --build-arg LATE_BUILD_RUN="${LATE_BUILD_RUN:-}" \
  --build-arg PIP_FIX="${PIP_FIX}" \
  --build-arg CACHEBUST=$(date +%s) \
  --progress=plain \
  ${EXTRA_BUILD_ARGS:-} \
  .
#rm -rf .packages
