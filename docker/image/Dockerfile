ARG DISTRO="rolling"
ARG VARIANT="ros-base"

FROM ros:${DISTRO}-${VARIANT}
ARG DISTRO="rolling"
ARG VARIANT="ros-base"
ARG PIP_REQUIREMENTS=""
ARG APT_REQUIREMENTS=""
ARG GITCONFIG=""
ARG USERNAME=ros
ARG UID=1000
ARG GID=1000
ARG USER_UID=${UID}
ARG USER_GID=${GID}
ARG GPIO_ID
ARG BASHRC
ARG ROSENTRYPOINT
ARG EXTRA_BUILD_RUN=""

RUN echo DISTRO:$DISTRO VARIANT:$VARIANT
RUN apt update && apt install -y \
  less git nano sudo python-is-python3 python3-venv iproute2 iputils-ping python3-pip \
  ${APT_REQUIREMENTS}
RUN apt upgrade -y 
# Install pip packages, pyyaml is a dummy to prevent errors.
RUN pip install --no-cache-dir --break-system-packages pyyaml ${PIP_REQUIREMENTS}

# This does not seem to be needed anymore, but leaving it here for now.
# RUN rosdep init

RUN userdel -r ubuntu || true
RUN groupadd --gid ${USER_GID} $USERNAME && useradd -s /bin/bash --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
&& usermod -aG sudo ${USERNAME} \
&& passwd -d ${USERNAME} || true

RUN mkdir /workspace
RUN chown $USER_UID:$USER_GID /workspace

# Create the gpio group, and add the user to it.
#RUN groupadd -g ${GPIO_ID} gpio
#RUN usermod -a -G gpio ${USERNAME}

RUN echo "${ROSENTRYPOINT}" > /ros_entrypoint.sh

RUN ${EXTRA_BUILD_RUN}

USER ${USERNAME}

RUN echo "${GITCONFIG}" > /home/${USERNAME}/.gitconfig
RUN echo "${BASHRC}" > /home/${USERNAME}/.bashrc
# Get rid of of opening sudo message.
RUN touch ~/.sudo_as_admin_successful

RUN rosdep update

# Install ros workspace dependencies from a copied package.xml
# COPY --chown=$USER_UID:$USER_GID .packages/ /tmp/packages/
RUN --mount=type=bind,source=.packages/,target=/tmp/packages rosdep install -y --from-paths /tmp/packages --ignore-src --rosdistro ${DISTRO} || true

# Remove the workspace files after installing dependencies
# RUN rm -rf /tmp/packages

# These are needed by RPi to determine Raspberry pi version
#ENV RPI_LGPIO_REVISION=0xd04170
#ENV RPI_LGPIO_CHIP=0

WORKDIR /workspace
ENTRYPOINT ["/ros_entrypoint.sh"]
CMD ["bash"]
