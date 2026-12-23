ARG DISTRO="rolling"
ARG VARIANT="ros-base"

FROM ros:${DISTRO}-${VARIANT}
ARG DISTRO="rolling"
ARG VARIANT="ros-base"
ARG USERNAME=ros
ARG UID=1000
ARG GID=1000
ARG USER_UID=${UID}
ARG USER_GID=${GID}
ARG GPIO_ID
# ARG BASHRC
ARG ROSENTRYPOINT
ARG PIP_FIX="--break-system-packages"

ARG EARLY_BUILD_RUN=""
RUN echo "#!/bin/bash" > early_build_run.sh
RUN echo "${EARLY_BUILD_RUN}" >> early_build_run.sh
RUN chmod +x early_build_run.sh
RUN ./early_build_run.sh

RUN echo DISTRO:$DISTRO VARIANT:$VARIANT
ENV DEBIAN_FRONTEND=noninteractive

ARG APT_REQUIREMENTS=""
RUN apt update && apt install -y \
less git nano sudo python-is-python3 python3-venv iproute2 iputils-ping python3-pip \
${APT_REQUIREMENTS}
RUN apt upgrade -y 

# Install pip packages, pyyaml is a dummy to prevent errors.
ARG PIP_REQUIREMENTS=""
RUN pip install --no-cache-dir ${PIP_FIX} pyyaml ${PIP_REQUIREMENTS}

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

ARG ROSENTRYPOINT
RUN echo "${ROSENTRYPOINT}" > /ros_entrypoint.sh

USER ${USERNAME}

ARG GIT_USER_NAME=""
ARG GIT_USER_EMAIL=""
RUN if [ -n "${GIT_USER_NAME}" ]; then git config --global user.name "${GIT_USER_NAME}"; fi
RUN if [ -n "${GIT_USER_EMAIL}" ]; then git config --global user.email "${GIT_USER_EMAIL}"; fi
# Get rid of of opening sudo message.
RUN touch ~/.sudo_as_admin_successful

# Install ros workspace dependencies from a copied package.xml. Refresh the apt index in the same
# step: the one from the apt layer above may be cached from an earlier build, and apt then asks
# for package versions the mirrors no longer have.
RUN rosdep update
# Where PEP 668 applies, rosdep refuses to install pip keys unless pip may install into the system
# Python, so allow that in pip's global configuration, as PIP_FIX does for the pip step above.
# rosdep reads it from the [install] section of /etc/pip.conf. Unlike setting
# PIP_BREAK_SYSTEM_PACKAGES for this step, it also holds for rosdep run later in the container
# (the rd alias). Without it, rosdep install fails and leaves dependencies missing.
RUN if [ -n "${PIP_FIX}" ]; then sudo pip config --global set install.break-system-packages true; fi
COPY --chown=$USER_UID:$USER_GID .packages/ /tmp/packages/
RUN --mount=type=bind,source=.packages/,target=/tmp/packages sudo apt-get update \
  && rosdep install -y --from-paths /tmp/packages --ignore-src --rosdistro ${DISTRO} \
  || echo "WARNING: rosdep install failed (see error above); continuing build with dependencies possibly missing."

ARG BASHRC
RUN echo "${BASHRC}" > /home/${USERNAME}/.bashrc

USER root
ARG LATE_BUILD_RUN=""
RUN echo "#!/bin/bash" > late_build_run.sh
RUN echo "${LATE_BUILD_RUN}" >> late_build_run.sh
RUN chmod +x late_build_run.sh
RUN ./late_build_run.sh

USER ${USERNAME}
WORKDIR /workspace
ENTRYPOINT ["/ros_entrypoint.sh"]
CMD ["bash"]
