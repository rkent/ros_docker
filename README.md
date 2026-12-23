# docker_ros
Usage of docker under ros

## Customizations
Workspace-specific config files go in a `config_docker/` directory at the
workspace root (next to the `docker/` link). If `config_docker/` does not
exist, the files are looked for in the workspace root instead.

- pip_requirements.txt: pip packages to install in the image
- apt_requirements.txt: apt packages to install in the image
- extra_run.bash: a bash file sourced into the run command, typically to define EXTRA_RUN_ARGS
- extra_build.bash: a bash file sourced into the build command, typically to define EXTRA_BUILD_ARGS (also EARLY_BUILD_RUN, LATE_BUILD_RUN)
- extra_bashrc.bash: a bash file containing additions to .bashrc for the container.

Packages (directories containing a package.xml) may also have their own
pip_requirements.txt and apt_requirements.txt, for dependencies that rosdep
cannot install. These are merged with the workspace-wide files above. `#`
comments are allowed, and duplicate entries are installed once.

Environment variables:
- EXTRA_BUILD_ARGS: extra arguments added to the docker build command
- EXTRA_RUN_ARGS: extra arguments added to the docker run command

## The workspace's .env file
If the workspace root has a `.env` file, `run.sh` passes the variables it sets
(lines like `NAME=value` or `export NAME=value`) into the container. The file is
sourced by bash on the host, so any commands in it are run: check the `.env` of
a workspace you did not write. Keep `.env` out of git if it holds secrets.

## Isolation
The containers are meant for development, and are only loosely isolated from the
host. Do not rely on them to contain untrusted code. By default:

- they share the host's network, IPC and PID namespaces, and `/dev/shm`
- they run with `SYS_PTRACE` and without the seccomp filter, so that debuggers work
- the workspace and `~/.ros` are mounted from the host, writable
- the container user has your user name and UID, and can use sudo without a password

Environment variables for `run.sh` that tighten this:
- NETWORK: docker network mode, e.g. `none` (default: `host`)
- PID_MODE: `private` for the container's own PID namespace (default: `host`)
- WORKSPACE_MOUNT: docker volume spec for the workspace, e.g. `./:/workspace:ro`
  to mount it read-only (default: `./:/workspace`)
