# docker_ros
Usage of docker under ros

## Customizations
EXTRA_BUILD_ARGS: extra arguments added to the docker build command
EXTRA_RUN_ARGS: extra arguments added to the docker run command
extra_ros.bash: a bash file sourced into the run command, typically to define EXTRA_RUN_ARGS
extra_build.bash: a bash file sourced into the build command, typically to define EXTRA_BUILD_ARGS
extra_bashrc.bash: a bash file containing additions to .bashrc for the container.