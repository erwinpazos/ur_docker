# MoveIt uses this configuration for controller management

moveit_controller_manager: moveit_simple_controller_manager/MoveItSimpleControllerManager

moveit_simple_controller_manager:
  controller_names:
    - scaled_joint_trajectory_controller

  scaled_joint_trajectory_controller:
    type: FollowJointTrajectory
    joints:
      - ${ur_type}_shoulder_pan_joint
      - ${ur_type}_shoulder_lift_joint
      - ${ur_type}_elbow_joint
      - ${ur_type}_wrist_1_joint
      - ${ur_type}_wrist_2_joint
      - ${ur_type}_wrist_3_joint
    action_ns: follow_joint_trajectory
    default: true
