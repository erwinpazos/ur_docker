# UR Robot + Robotiq Gripper ROS2 Docker Environment

This repository provides a complete Docker-based development environment for working with Universal Robots (UR) manipulators equipped with Robotiq grippers using ROS2 Humble.

## Overview

The environment includes:
- **ROS2 Humble** with full desktop installation
- **MoveIt** motion planning framework
- **UR Robot Driver** for Universal Robots integration
- **Robotiq Gripper** support and control
- **VS Code** for development
- **Multi-terminal setup** with Terminator for efficient workflow

## System Requirements

- Docker installed and configured
- X11 forwarding support (Linux)
- Terminator terminal emulator
- At least 4GB RAM available for Docker
- 10GB+ free disk space

## Quick Start

### 1. Clone and Setup

```bash
# Clone this repository
git clone <repository-url>
cd ur_docker

# Make the run script executable
chmod +x run_isaac_ros.sh

# Run the environment
./run_isaac_ros.sh
```

### 2. First Launch

The script will:
1. Build the Docker image (first time only)
2. Create a persistent container
3. Launch 8 terminal windows with ROS2 environment pre-configured
4. Enable X11 forwarding for GUI applications

## Docker Configuration

### Dockerfile Features

The Docker environment includes:

**Base System:**
- Ubuntu 22.04 LTS
- Python 3.11 with development tools
- GCC 11 compiler toolchain
- VS Code editor

**ROS2 Packages:**
- `ros-humble-desktop` - Full ROS2 desktop installation
- `ros-humble-moveit` - Motion planning framework
- `ros-humble-ur-moveit-config` - UR robot MoveIt configurations
- `ros-humble-ur-description` - UR robot URDF descriptions
- `ros-humble-ur-robot-driver` - UR robot hardware interface
- `ros-humble-robotiq-description` - Robotiq gripper descriptions
- `ros-humble-ros2-control` - ROS2 control framework
- `ros-humble-ros2-controllers` - Standard controllers
- `ros-humble-joint-state-publisher` - Joint state management
- `ros-humble-robot-state-publisher` - Robot state broadcasting
- `ros-humble-xacro` - XML macro processing
- `ros-humble-rviz2` - 3D visualization tool

**Development Tools:**
- Colcon build system
- Git with LFS support
- CMake and build essentials

### Container Persistence

The container maintains persistence between sessions:
- User configurations and settings
- Built ROS2 packages
- Development files in `/home/ur/ros2_ws`
- Shared directory mounted from host

## Package Structure

### ur_gripper_moveit_config

Located in `share/ur_gripper_moveit_config/`, this package provides:

**Configuration Files:**
- `config/moveit.rviz` - RViz configuration for visualization
- `config/kinematics.yaml` - Kinematics solver configuration
- `config/joint_limits.yaml` - Joint limits and constraints
- `config/moveit_controllers.yaml` - MoveIt controller configuration
- `config/ompl_planning.yaml` - OMPL planner settings

**Launch Files:**
- `launch/demo.launch.py` - Complete demo with mock hardware
- `launch/start_robot.launch.py` - Robot bringup (real or mock)
- `launch/move_group.launch.py` - MoveIt move_group node
- `launch/moveit_rviz.launch.py` - RViz with MoveIt interface

**URDF/Xacro Files:**
- `urdf/ur_robot.urdf.xacro` - Main robot description
- `urdf/ur_robot_macro.xacro` - Robot macro definitions

### ros2_robotiq_gripper

Located in `share/ros2_robotiq_gripper/`, this package provides:
- Robotiq gripper drivers and controllers
- Hardware interface for Robotiq grippers
- Description files for various Robotiq models
- Support for 2F-85 and other Robotiq grippers

## Usage Instructions

### Setting Up Your Workspace

1. **Copy packages to ROS2 workspace:**
```bash
# Inside the container
cd /home/ur/ros2_ws/src

# Copy the packages from shared directory
cp -r /home/ur/share/ur_gripper_moveit_config .
cp -r /home/ur/share/ros2_robotiq_gripper .
```

2. **Build the workspace:**
```bash
cd /home/ur/ros2_ws
colcon build --symlink-install
source install/setup.bash
```

### Running the Demo

**Terminal 1 - Launch the demo:**
```bash
ros2 launch ur_gripper_moveit_config demo.launch.py ur_type:=ur20
```

**Terminal 2 - Check available topics:**
```bash
ros2 topic list
```

**Terminal 3 - Monitor joint states:**
```bash
ros2 topic echo /joint_states
```

### Supported UR Robot Types

The configuration supports all major UR robot models:
- `ur3`, `ur3e` - Compact 3kg payload robots
- `ur5`, `ur5e` - Medium 5kg payload robots  
- `ur10`, `ur10e` - Large 10kg payload robots
- `ur16e` - Extra large 16kg payload robot
- `ur20` - Heavy duty 20kg payload robot (default)
- `ur30` - Industrial 30kg payload robot

### Launch Arguments

**demo.launch.py:**
- `ur_type` - Robot model (default: ur20)

**start_robot.launch.py:**
- `ur_type` - Robot model (default: ur20)
- `robot_ip` - Robot IP address (default: 192.168.56.101)
- `use_mock_hardware` - Use simulation (default: false)
- `launch_rviz` - Launch RViz (default: true)
- `tf_prefix` - TF frame prefix (optional)

### Working with Real Hardware

To connect to a real UR robot:

1. **Configure network connection:**
```bash
# Set your robot's IP address
ros2 launch ur_gripper_moveit_config start_robot.launch.py \
    ur_type:=ur20 \
    robot_ip:=<YOUR_ROBOT_IP> \
    use_mock_hardware:=false
```

2. **Enable external control on UR teach pendant:**
   - Load the External Control URCap program
   - Set the correct IP address of your computer
   - Run the program on the robot

### Development Workflow

1. **Edit source code:**
   - Use VS Code: `code .` in any terminal
   - Files are automatically synced with host system

2. **Build and test:**
```bash
cd /home/ur/ros2_ws
colcon build --packages-select ur_gripper_moveit_config
source install/setup.bash
```

3. **Run tests:**
```bash
colcon test --packages-select ur_gripper_moveit_config
colcon test-result --verbose
```

### Debugging and Troubleshooting

**Check ROS2 environment:**
```bash
printenv | grep ROS
ros2 doctor
```

**Verify package installation:**
```bash
ros2 pkg list | grep ur
ros2 pkg list | grep robotiq
ros2 pkg list | grep moveit
```

**Monitor system resources:**
```bash
htop
ros2 node list
ros2 topic list
```

**RViz not starting:**
- Ensure X11 forwarding is working: `echo $DISPLAY`
- Test with simple GUI: `xeyes` or `xclock`
- Check container X11 permissions

## File Sharing

The `share/` directory is mounted from the host system at `$HOME/ur_docker/share/`. This allows:
- Persistent file storage between container restarts
- Easy file transfer between host and container
- Backup and version control of your work

## Container Management

**Stop the environment:**
- Close all Terminator windows or press Enter in the launch terminal

**Restart the environment:**
```bash
./run_isaac_ros.sh
```

**Clean restart (rebuild image):**
```bash
docker stop ur_ros2
docker rm ur_ros2
docker rmi ur-moveit:local
./run_isaac_ros.sh
```

**Access container manually:**
```bash
docker exec -it ur_ros2 bash
```

## Network Configuration

The container uses host networking mode for:
- Easy ROS2 node discovery
- Direct access to robot hardware
- Simplified port management

Default ports:
- ROS2 DDS: Various (automatic discovery)
- Robot communication: 30001-30004
- Dashboard server: 29999

## Performance Optimization

**For better performance:**
- Allocate more CPU cores to Docker
- Increase Docker memory limit to 8GB+
- Use SSD storage for Docker volumes
- Close unnecessary applications on host

**Monitor resource usage:**
```bash
docker stats ur_ros2
```

## Contributing

When contributing to this environment:

1. Test changes with both mock and real hardware
2. Verify all supported UR robot types work
3. Update documentation for any new features
4. Follow ROS2 and MoveIt best practices

## License

This project follows the licensing of its components:
- ROS2 packages: Apache 2.0
- UR packages: BSD-3-Clause
- Robotiq packages: BSD-3-Clause

## Support

For issues related to:
- **UR Robot Driver**: [Universal Robots ROS2 Driver](https://github.com/UniversalRobots/Universal_Robots_ROS2_Driver)
- **Robotiq Gripper**: [ROS2 Robotiq Gripper](https://github.com/PickNikRobotics/ros2_robotiq_gripper)
- **MoveIt**: [MoveIt2 Documentation](https://moveit.picknik.ai/)
- **ROS2**: [ROS2 Documentation](https://docs.ros.org/en/humble/)