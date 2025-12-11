## 清理目标

* 仅针对本次会话新增/修改的文件进行整理，不影响已有工程文件

* 删除冗余/临时/不再需要的文件；保留有实际用途的文件

* 建立清晰的目录结构并给出保留文件的分类依据报告

## 影响范围（本次新增/修改）

* 新增：

  1. `ros2_ws/scripts/open_model.sh`（WSL一键构建与启动模型显示）
  2. `ros2_ws/src/jiqigou_ceshi_four_exo/rviz/robot_view.rviz`（Fixed Frame=pigu\_link）
  3. `ros2_ws/src/jiqigou_ceshi_four_exo/rviz/map_view.rviz`（Fixed Frame=map）
  4. `ros2_ws/src/jiqigou_ceshi_four_exo/launch/rviz_map.launch.py`（静态TF + URDF + RViz）

* 修改：

  1. `ros2_ws/src/jiqigou_ceshi_four_exo/launch/display_model.launch.py`（加载 rviz 配置、添加静态TF pigu\_link→base\_link）
  2. `ros2_ws/src/jiqigou_ceshi_four_exo/CMakeLists.txt`（安装 rviz 目录）
  3. `ros2_ws/src/jiqigou_ceshi_four_exo/package.xml`（添加 tf2\_ros 依赖）

## 操作计划

1. 盘点与分类：按“脚本/启动/配置/包元数据”分类上述文件，判断用途与冗余
2. 删除策略：

   * 暂无冗余临时文件（以上均被当前工作流使用），不进行删除操作

   * 可选清理项（仅在你同意时执行）：

     * 清理构建产物目录：`ros2_ws/build/`、`ros2_ws/install/`、`ros2_ws/log/`（不删除源文件）
3. 目录结构规范：保留并维持现有 ROS2 约定结构

   * `scripts/`：运行脚本（open\_model.sh）

   * `launch/`：启动文件（display\_model.launch.py, rviz\_map.launch.py）

   * `rviz/`：RViz配置（robot\_view\.rviz, map\_view\.rviz）

   * `description/`：URDF与meshes（已存在）

   * `package.xml`、`CMakeLists.txt`：包元数据构建配置
4. 报告输出：

   * 列出保留文件清单与分类依据

   * 列出（若执行）删除项与理由

   * 给出最终目录结构树

## 交付内容

* 清理后的目录结构报告（包含保留文件及分类依据）

* 如获同意并执行可选清理：删除构建产物并再次构建验证

## 说明

* 不对非本次新增/修改的工程文件做变更

* 若你希望进一步精简（例如移除 `map_view.rviz` 与 `rviz_map.launch.py`），我可在你确认后执行并保留仅模型展示路径

