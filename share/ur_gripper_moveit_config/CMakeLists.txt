cmake_minimum_required(VERSION 3.22)
project(ur_gripper_moveit_config)

find_package(ament_cmake REQUIRED)

# --- AJOUTE CES LIGNES ---
install(DIRECTORY launch config urdf meshes
  DESTINATION share/${PROJECT_NAME}
)

# Install .setup_assistant file
install(FILES .setup_assistant
  DESTINATION share/${PROJECT_NAME}
)

# Indique à ROS 2 que ce package existe dans l'index
ament_package()