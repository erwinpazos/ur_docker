from pathlib import Path

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, OpaqueFunction
from launch.substitutions import LaunchConfiguration, TextSubstitution
from launch_ros.actions import Node

from moveit_configs_utils import MoveItConfigsBuilder
from moveit_configs_utils.launches import generate_move_group_launch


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

    def build_actions(context):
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
            .planning_pipelines(default_planning_pipeline="ompl")
            .to_moveit_configs()
        )

        # Ajuste la liste des joints du contrôleur selon le préfixe effectif
        ctrl = moveit_config.trajectory_execution.get(
            "moveit_simple_controller_manager", {}
        )
        scaled = ctrl.get("scaled_joint_trajectory_controller", {})
        if isinstance(scaled, dict):
            base_joints = [
                "shoulder_pan_joint",
                "shoulder_lift_joint",
                "elbow_joint",
                "wrist_1_joint",
                "wrist_2_joint",
                "wrist_3_joint",
            ]
            if effective_prefix:
                scaled["joints"] = [effective_prefix + j for j in base_joints]
            else:
                scaled["joints"] = base_joints

        return [
            generate_move_group_launch(moveit_config),
            # Publie robot_description pour que la TF existe quand move_group tourne seul
            Node(
                package="robot_state_publisher",
                executable="robot_state_publisher",
                output="both",
                parameters=[moveit_config.robot_description],
            ),
        ]

    ld.add_action(OpaqueFunction(function=build_actions))

    return ld
