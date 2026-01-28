# Build-time argument for ROS distro (default to humble)
ARG ROS_DISTRO=humble
FROM tiryoh/ros2-desktop-vnc:${ROS_DISTRO}

# Switch to root for installation
USER root
SHELL ["/bin/bash", "-c"]

# Fix keyring and update apt
RUN rm /usr/share/keyrings/ros-archive-keyring.gpg \
    && curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
    -o /usr/share/keyrings/ros-archive-keyring.gpg \
    && apt update

# Install additional ROS2 packages
RUN apt-get install -y \
    ros-${ROS_DISTRO}-rosbridge-suite \
    ros-${ROS_DISTRO}-joint-state-publisher* \
    ros-${ROS_DISTRO}-robot-state-publisher* \
    ros-${ROS_DISTRO}-controller-manager \
    ros-${ROS_DISTRO}-ros2-control \
    ros-${ROS_DISTRO}-moveit \
    ros-${ROS_DISTRO}-moveit-core \
    ros-${ROS_DISTRO}-moveit-ros \
    ros-${ROS_DISTRO}-moveit-ros-planning \
    ros-${ROS_DISTRO}-moveit-ros-planning-interface \
    ros-${ROS_DISTRO}-moveit-ros-visualization \
    ros-${ROS_DISTRO}-moveit-ros-perception \
    && rm -rf /var/lib/apt/lists/*


# Set ROSBRIDGE port env
ENV ROSBRIDGE_PORT=9090

# Expose rosbridge websocket port
EXPOSE ${ROSBRIDGE_PORT}

RUN mkdir -p /home/ubuntu/ros2_ws/src
WORKDIR /home/ubuntu/ros2_ws/src
RUN git clone https://github.com/Jshulgach/yumi_ros2.git

# Copy entrypoint script
COPY docker-entrypoint.sh /opt/ros_entrypoint.sh
RUN chmod +x /opt/ros_entrypoint.sh

# Set entrypoint
ENTRYPOINT ["/opt/ros_entrypoint.sh"]
CMD ["ros2", "launch", "rosbridge_server", "rosbridge_websocket_launch.xml"]
