from pathlib import Path

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, OpaqueFunction
from launch.substitutions import LaunchConfiguration, TextSubstitution

from launch_ros.actions import Node

from moveit_configs_utils import MoveItConfigsBuilder


def generate_launch_description():
    ur_type = LaunchConfiguration("ur_type")
    tf_prefix = LaunchConfiguration("tf_prefix")

    ld = LaunchDescription(
        [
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
            ),
            DeclareLaunchArgument(
                "tf_prefix",
                default_value="",
                description="Optional tf prefix; leave empty to keep joint names unprefixed.",
            ),
        ]
    )

    def build_nodes(context):
        resolved_type = ur_type.perform(context)
        user_prefix = tf_prefix.perform(context)
        effective_prefix = user_prefix if user_prefix else (resolved_type + "_")

        moveit_config = (
            MoveItConfigsBuilder("ur", package_name="ur_gripper_moveit_config")
            .robot_description(mappings={"ur_type": ur_type, "tf_prefix": TextSubstitution(text=effective_prefix)})
            .robot_description_semantic(
                Path("config") / "my_robot_cell.srdf.xacro",
                mappings={"ur_type": ur_type, "prefix": TextSubstitution(text=effective_prefix)},
            )
            .to_moveit_configs()
        )

        return [
            # Publie le robot_description pour RViz et la TF basique
            Node(
                package="robot_state_publisher",
                executable="robot_state_publisher",
                output="both",
                parameters=[moveit_config.robot_description],
            ),
            # RViz avec les params MoveIt et le robot_description chargé localement
            Node(
                package="rviz2",
                executable="rviz2",
                name="rviz2_moveit",
                output="log",
                arguments=["-d", str(moveit_config.package_path / "config/moveit.rviz")],
                parameters=[
                    moveit_config.robot_description,
                    moveit_config.robot_description_semantic,
                    moveit_config.robot_description_kinematics,
                    moveit_config.joint_limits,
                    moveit_config.planning_pipelines,
                ],
            ),
        ]

    ld.add_action(OpaqueFunction(function=build_nodes))

    return ld
