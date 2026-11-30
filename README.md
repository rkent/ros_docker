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
