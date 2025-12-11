from launch import LaunchDescription
from launch.substitutions import PathJoinSubstitution
from launch_ros.actions import Node


def generate_launch_description():
    urdf_path = "/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ceshi_gaoyuxuan_jiqigou_one/gaoyuxun_jiqigou_one_exo/urdf/gaoyuxun_jiqigou_one_exo.urdf"
    meshes_base = "file:///mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ceshi_gaoyuxuan_jiqigou_one/gaoyuxun_jiqigou_one_exo/meshes/"

    # 读取URDF并将package://资源替换为本地文件路径，保证RViz可正常加载网格
    with open(urdf_path, "r", encoding="utf-8") as f:
        urdf_content = f.read()
    urdf_content = urdf_content.replace(
        "package://gaoyuxun_jiqigou_one_exo/meshes/",
        meshes_base,
    )

    robot_state_publisher = Node(
        package="robot_state_publisher",
        executable="robot_state_publisher",
        output="both",
        parameters=[{"robot_description": urdf_content}],
    )

    joint_state_publisher_gui = Node(
        package="joint_state_publisher_gui",
        executable="joint_state_publisher_gui",
        output="screen",
    )

    rviz2 = Node(
        package="rviz2",
        executable="rviz2",
        output="screen",
        arguments=["-d", "/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ceshi_gaoyuxuan_jiqigou_one/gaoyuxun_jiqigou_one_exo/urdf.rviz"],
    )

    # 发布静态TF：map -> 模型根链接，避免RViz Fixed Frame报错
    static_tf = Node(
        package="tf2_ros",
        executable="static_transform_publisher",
        name="map_to_robot_root",
        output="screen",
        arguments=[
            "0", "0", "0", "0", "0", "0",
            "map", "gaoyuxuan_jiqigou_link",
        ],
    )

    return LaunchDescription([
        static_tf,
        joint_state_publisher_gui,
        robot_state_publisher,
        rviz2,
    ])
