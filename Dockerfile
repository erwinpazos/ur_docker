# ========================================================
# ROS 2 Humble + VS Code + Python 3.11 (Standard CPU)
# ========================================================
FROM ubuntu:22.04

# ==================== Variables d'environnement ====================
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    ROS_DISTRO=humble \
    RMW_IMPLEMENTATION=rmw_cyclonedds_cpp

# Arguments pour UID/GID
ARG USER_ID=1000
ARG GROUP_ID=1000

# ==================== Installation des dépendances système ====================
RUN apt update && apt install -y \
    # Outils de base (TREE ajouté ici)
    git git-lfs build-essential cmake curl wget lsb-release tree \
    python3 python3-pip python3-venv python3.11 python3.11-distutils python3.11-dev \
    sudo locales nano gnupg2 \
    # Dépendances pour gérer les dépôts externes
    software-properties-common apt-transport-https \
    # Dépendances GTK et accessibilité
    libcanberra-gtk-module libcanberra-gtk3-module at-spi2-core \
    # Bibliothèques de build
    libassimp-dev libopenal-dev libglfw3-dev libtbb-dev \
    libboost-all-dev libeigen3-dev libffi-dev libssl-dev \
    # GCC 11
    gcc-11 g++-11 \
    && rm -rf /var/lib/apt/lists/*

# ==================== Configuration Locale ====================
RUN locale-gen en_US en_US.UTF-8 && \
    update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8

# ==================== Configuration GCC 11 ====================
RUN update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-11 200 && \
    update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-11 200

# ==================== Installation VS Code ====================
RUN wget -q https://packages.microsoft.com/keys/microsoft.asc -O- | apt-key add - && \
    add-apt-repository "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main" && \
    apt update && apt install -y code && \
    rm -rf /var/lib/apt/lists/*

# ==================== Installation ROS 2 Humble ====================
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key | \
    gpg --dearmor -o /usr/share/keyrings/ros-archive-keyring.gpg && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu jammy main" > \
    /etc/apt/sources.list.d/ros2.list && \
    apt update && apt install -y \
    ros-humble-desktop \
    ros-humble-rmw-cyclonedds-cpp \
    ros-humble-moveit \
    ros-humble-ur-moveit-config \
    ros-humble-ur-description \
    ros-humble-ur-robot-driver \
    ros-humble-robotiq-description \
    ros-humble-compressed-image-transport \
    ros-humble-ros2-control \
    ros-humble-ros2-controllers \
    ros-humble-ros-testing \
    ros-humble-joint-state-publisher \
    ros-humble-joint-state-publisher-gui \
    ros-humble-robot-state-publisher \
    ros-humble-xacro \
    ros-humble-launch-ros \
    ros-humble-moveit-configs-utils \
    ros-humble-rviz2 \
    python3-colcon-common-extensions \
    && rm -rf /var/lib/apt/lists/* && \
    echo "source /opt/ros/humble/setup.bash" >> /etc/bash.bashrc

# ==================== Création utilisateur non-root ====================
RUN groupadd -g ${GROUP_ID} ur 2>/dev/null || groupmod -g ${GROUP_ID} ur && \
    useradd -ms /bin/bash -u ${USER_ID} -g ${GROUP_ID} ur 2>/dev/null || \
    usermod -u ${USER_ID} -g ${GROUP_ID} ur && \
    usermod -aG sudo ur && \
    echo "ur ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN touch /home/ur/.sudo_as_admin_successful && \
chown ur:ur /home/ur/.sudo_as_admin_successful

USER ur

RUN mkdir -p /home/ur/ros2_ws/src

WORKDIR /home/ur/ros2_ws
RUN /bin/bash -c "source /opt/ros/humble/setup.bash && \
    colcon build && \
    source install/setup.bash" && \
    echo "source /home/ur/ros2_ws/install/setup.bash" >> /home/ur/.bashrc

WORKDIR /home/ur
CMD ["/bin/bash"]