from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterFile
from launch_ros.substitutions import FindPackageShare

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription, OpaqueFunction
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.conditions import IfCondition
from launch.substitutions import (
    Command,
    FindExecutable,
    LaunchConfiguration,
    PathJoinSubstitution,
    PythonExpression,
    TextSubstitution,
)


def generate_launch_description():
    ur_type = LaunchConfiguration("ur_type")
    robot_ip = LaunchConfiguration("robot_ip")
    use_mock_hardware = LaunchConfiguration("use_mock_hardware")
    tf_prefix = LaunchConfiguration("tf_prefix")
    declared_arguments = []
    declared_arguments.append(
        DeclareLaunchArgument(
            "ur_type",
            description="Type/series of used UR robot.",
            choices=[
                "ur3",
                "ur3e",
                "ur5",
                "ur5e",
                "ur10",
                "ur10e",
                "ur16e",
                "ur20",
                "ur30",
            ],
            default_value="ur20",
        )
    )
    declared_arguments.append(
        DeclareLaunchArgument(
            "robot_ip",
            default_value="192.168.56.101",  # put your robot's IP address here
            description="IP address by which the robot can be reached.",
        )
    )
    declared_arguments.append(
        DeclareLaunchArgument(
            "tf_prefix",
            default_value="",
            description="Optional tf prefix; leave empty to avoid prefixed joints/links.",
        )
    )
    declared_arguments.append(
        DeclareLaunchArgument("launch_rviz", default_value="true", description="Launch RViz?")
    )
    declared_arguments.append(
        DeclareLaunchArgument(
            "use_mock_hardware",
            default_value="false",
            description="Start robot with mock hardware mirroring command to its states.",
        )
    )

    def build_with_prefix(context):
        resolved_type = ur_type.perform(context)
        user_prefix = tf_prefix.perform(context)
        effective_prefix = user_prefix if user_prefix else (resolved_type + "_")

        robot_description_content = Command(
            [
                PathJoinSubstitution([FindExecutable(name="xacro")]),
                " ",
                PathJoinSubstitution(
                    [
                        FindPackageShare("ur_gripper_moveit_config"),
                        "urdf",
                        "ur_robot.urdf.xacro",
                    ]
                ),
                " ",
                "robot_ip:=0.0.0.0",
                " ",
                "ur_type:=",
                ur_type,
                " ",
                "use_fake_hardware:=",
                use_mock_hardware,
                " ",
                "mock_sensor_commands:=false",
                " ",
                "headless_mode:=false",
                " ",
                "tf_prefix:=",
                TextSubstitution(text=effective_prefix),
            ]
        )
        robot_description = {"robot_description": robot_description_content}

        return [
            Node(
                package="robot_state_publisher",
                executable="robot_state_publisher",
                output="both",
                parameters=[robot_description],
            ),
            IncludeLaunchDescription(
                PythonLaunchDescriptionSource(
                    [
                        PathJoinSubstitution(
                            [
                                FindPackageShare("ur_robot_driver"),
                                "launch",
                                "ur_control.launch.py",
                            ]
                        )
                    ]
                ),
                launch_arguments={
                    "ur_type": ur_type,
                    "robot_ip": robot_ip,
                    "use_fake_hardware": use_mock_hardware,
                    "tf_prefix": TextSubstitution(text=effective_prefix),
                    "rviz_config_file": PathJoinSubstitution(
                        [
                            FindPackageShare("ur_gripper_moveit_config"),
                            "config",
                            "moveit.rviz",
                        ]
                    ),
                    "launch_rviz": LaunchConfiguration("launch_rviz"),
                }.items(),
            ),
        ]

    return LaunchDescription(
        declared_arguments
        + [
            OpaqueFunction(function=build_with_prefix),
        ]
    )
