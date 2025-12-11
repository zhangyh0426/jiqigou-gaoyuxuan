from launch import LaunchDescription
from launch_ros.actions import Node
from ament_index_python.packages import get_package_share_directory
import os


def generate_launch_description():
    urdf_file_path = os.path.join(
        get_package_share_directory("jiqigou_ceshi_four_exo"),
        "description",
        "urdf",
        "pkg_jiqigou_ceshi_four_exo.urdf",
    )
    with open(urdf_file_path, "r") as infp:
        robot_desc = infp.read()

    robot_state_publisher_node = Node(
        package="robot_state_publisher",
        executable="robot_state_publisher",
        name="robot_state_publisher",
        output="screen",
        parameters=[{"robot_description": robot_desc}],
    )

    return LaunchDescription([
        robot_state_publisher_node,
    ])

