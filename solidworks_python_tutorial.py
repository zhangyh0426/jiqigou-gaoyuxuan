#!/usr/bin/env python3
"""
SolidWorks Python自动化控制教程
适用于建模新手
"""

import win32com.client
import pythoncom
import time
import os

class SolidWorksTutorial:
    def __init__(self):
        """初始化SolidWorks连接"""
        try:
            print("正在连接SolidWorks...")
            self.swApp = win32com.client.Dispatch("SldWorks.Application")
            self.swApp.Visible = True  # 确保SolidWorks可见
            print("✅ SolidWorks连接成功！")
        except Exception as e:
            print(f"❌ 连接SolidWorks失败: {e}")
            print("请确保SolidWorks已安装并可以正常运行")
            exit()
    
    def create_new_part(self):
        """创建新零件"""
        print("\n📝 创建新零件...")
        self.part = self.swApp.NewPart()
        self.model = self.part
        print("✅ 新零件创建成功！")
        return self.part
    
    def create_cube(self, length=100, width=50, height=30):
        """创建立方体 - 最基础的3D建模"""
        print(f"\n📦 创建立方体: {length}x{width}x{height}mm")
        
        # 选择前视基准面
        front_plane = self.model.FeatureManager.FeatureByName("前视基准面")
        self.model.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
        
        # 创建草图
        sketch = self.model.SketchManager.InsertSketch(True)
        
        # 创建矩形
        center_x, center_y = 0, 0
        point1 = [center_x - length/2, center_y - width/2]
        point2 = [center_x + length/2, center_y + width/2]
        
        self.model.SketchManager.CreateCornerRectangle(point1[0], point1[1], 0, point2[0], point2[1], 0)
        
        # 退出草图
        self.model.SketchManager.InsertSketch(True)
        
        # 创建拉伸特征
        feature = self.model.FeatureManager.FeatureExtrusion2(
            True, False, False, 0, 0, height/1000, 0.01, False, False, False,
            False, 0, 0, False, False, False, False, True, True, True, 0, 0, False
        )
        
        print("✅ 立方体创建完成！")
        return feature
    
    def create_cylinder(self, diameter=50, height=100):
        """创建圆柱体"""
        print(f"\n🔩 创建圆柱体: 直径{diameter}mm, 高度{height}mm")
        
        # 选择前视基准面
        self.model.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
        
        # 创建草图
        sketch = self.model.SketchManager.InsertSketch(True)
        
        # 创建圆
        center = [0, 0]
        radius = diameter/2
        self.model.SketchManager.CreateCircle(center[0], center[1], 0, center[0] + radius, center[1], 0)
        
        # 退出草图
        self.model.SketchManager.InsertSketch(True)
        
        # 创建拉伸特征
        feature = self.model.FeatureManager.FeatureExtrusion2(
            True, False, False, 0, 0, height/1000, 0.01, False, False, False,
            False, 0, 0, False, False, False, False, True, True, True, 0, 0, False
        )
        
        print("✅ 圆柱体创建完成！")
        return feature
    
    def add_fillet(self, radius=5):
        """添加圆角特征"""
        print(f"\n✨ 添加圆角: 半径{radius}mm")
        
        # 选择边（这里选择第一条边作为示例）
        self.model.Extension.SelectByID2("", "EDGE", 0, 0, 0, False, 0, None, 0)
        
        # 创建圆角特征
        fillet_feature = self.model.FeatureManager.InsertFillet(radius/1000, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        
        print("✅ 圆角添加完成！")
        return fillet_feature
    
    def save_part(self, filename="tutorial_part.SLDPRT"):
        """保存零件"""
        print(f"\n💾 保存零件: {filename}")
        
        # 获取桌面路径
        desktop_path = os.path.join(os.path.expanduser("~"), "Desktop")
        full_path = os.path.join(desktop_path, filename)
        
        # 保存文件
        success = self.model.SaveAs3(full_path, 0, 8)
        
        if success:
            print(f"✅ 零件已保存到: {full_path}")
        else:
            print("❌ 保存失败")
        
        return success
    
    def close_solidworks(self):
        """关闭SolidWorks"""
        print("\n🚪 关闭SolidWorks...")
        try:
            self.swApp.CloseAllDocuments(True)
            self.swApp.ExitApp()
            print("✅ SolidWorks已关闭")
        except:
            print("SolidWorks关闭完成")

def main():
    """主教程函数"""
    print("="*50)
    print("🎓 SolidWorks Python自动化建模教程")
    print("="*50)
    
    try:
        # 创建教程实例
        tutorial = SolidWorksTutorial()
        
        # 步骤1: 创建新零件
        tutorial.create_new_part()
        
        # 步骤2: 创建立方体
        tutorial.create_cube(length=100, width=80, height=40)
        
        # 步骤3: 创建圆柱体（在另一个基准面上）
        # tutorial.create_cylinder(diameter=30, height=60)
        
        # 步骤4: 添加圆角特征
        # tutorial.add_fillet(radius=5)
        
        # 步骤5: 保存零件
        tutorial.save_part("my_first_solidworks_part.SLDPRT")
        
        print("\n🎉 恭喜！您的第一个SolidWorks自动化建模完成！")
        print("📖 您可以在桌面上找到保存的零件文件")
        
    except Exception as e:
        print(f"\n❌ 教程执行出错: {e}")
        print("💡 提示: 确保SolidWorks已正确安装并激活")
    
    finally:
        # 询问是否关闭SolidWorks
        response = input("\n是否关闭SolidWorks? (y/n): ").lower()
        if response == 'y':
            tutorial.close_solidworks()

if __name__ == "__main__":
    main()