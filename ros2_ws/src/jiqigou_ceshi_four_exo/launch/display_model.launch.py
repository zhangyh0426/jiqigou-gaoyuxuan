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
    rviz_cfg_path = os.path.join(
        get_package_share_directory("jiqigou_ceshi_four_exo"),
        "rviz",
        "robot_view.rviz",
    )
    with open(urdf_file_path, "r") as infp:
        robot_desc = infp.read()

    static_base_alias = Node(
        package="tf2_ros",
        executable="static_transform_publisher",
        name="static_pigu_to_base_link",
        output="screen",
        arguments=[
            "0", "0", "0", "0", "0", "0", "pigu_link", "base_link"
        ],
    )

    rviz_node = Node(
        package="rviz2",
        executable="rviz2",
        name="rviz2",
        output="screen",
        arguments=["-d", rviz_cfg_path],
    )

    robot_state_publisher_node = Node(
        package="robot_state_publisher",
        executable="robot_state_publisher",
        name="robot_state_publisher",
        output="screen",
        parameters=[{"robot_description": robot_desc}],
    )

    joint_state_publisher_gui_node = Node(
        package="joint_state_publisher_gui",
        executable="joint_state_publisher_gui",
        name="joint_state_publisher_gui",
        output="screen",
    )

    return LaunchDescription([
        static_base_alias,
        rviz_node,
        robot_state_publisher_node,
        joint_state_publisher_gui_node,
    ])
