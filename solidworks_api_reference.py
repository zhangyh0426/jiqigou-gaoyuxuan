#!/usr/bin/env python3
"""
SolidWorks API 常用操作参考手册
适用于Python/pywin32自动化控制
"""

import win32com.client
import math

class SolidWorksAPIReference:
    """SolidWorks API操作参考类"""
    
    def __init__(self):
        self.swApp = None
        self.model = None
    
    def connect_to_solidworks(self):
        """连接到SolidWorks应用程序"""
        try:
            self.swApp = win32com.client.Dispatch("SldWorks.Application")
            self.swApp.Visible = True
            print("✅ 已连接到SolidWorks")
            return True
        except Exception as e:
            print(f"❌ 连接失败: {e}")
            return False
    
    # ==================== 基础操作 ====================
    
    def create_new_part(self):
        """创建新零件"""
        part = self.swApp.NewPart()
        self.model = part
        return part
    
    def create_new_assembly(self):
        """创建新装配体"""
        assembly = self.swApp.NewAssembly()
        self.model = assembly
        return assembly
    
    def open_existing_file(self, file_path):
        """打开现有文件"""
        errors = win32com.client.VARIANT(pythoncom.VT_BYREF | pythoncom.VT_I4, 0)
        warnings = win32com.client.VARIANT(pythoncom.VT_BYREF | pythoncom.VT_I4, 0)
        
        model = self.swApp.OpenDoc6(
            file_path, 1, 1, "", errors, warnings
        )
        self.model = model
        return model
    
    def save_current_document(self, file_path):
        """保存当前文档"""
        return self.model.SaveAs3(file_path, 0, 8)
    
    # ==================== 草图操作 ====================
    
    def select_plane(self, plane_name="前视基准面"):
        """选择基准面"""
        return self.model.Extension.SelectByID2(
            plane_name, "PLANE", 0, 0, 0, False, 0, None, 0
        )
    
    def start_sketch(self):
        """开始新草图"""
        return self.model.SketchManager.InsertSketch(True)
    
    def exit_sketch(self):
        """退出草图"""
        return self.model.SketchManager.InsertSketch(True)
    
    def create_rectangle(self, x1, y1, x2, y2):
        """创建矩形"""
        return self.model.SketchManager.CreateCornerRectangle(x1, y1, 0, x2, y2, 0)
    
    def create_circle(self, center_x, center_y, radius):
        """创建圆"""
        return self.model.SketchManager.CreateCircle(
            center_x, center_y, 0, center_x + radius, center_y, 0
        )
    
    def create_line(self, x1, y1, x2, y2):
        """创建直线"""
        return self.model.SketchManager.CreateLine(x1, y1, 0, x2, y2, 0)
    
    def create_arc(self, center_x, center_y, radius, start_angle, end_angle):
        """创建圆弧"""
        start_x = center_x + radius * math.cos(math.radians(start_angle))
        start_y = center_y + radius * math.sin(math.radians(start_angle))
        end_x = center_x + radius * math.cos(math.radians(end_angle))
        end_y = center_y + radius * math.sin(math.radians(end_angle))
        
        return self.model.SketchManager.CreateArc(
            center_x, center_y, 0, start_x, start_y, 0, end_x, end_y, 0, 1
        )
    
    # ==================== 特征操作 ====================
    
    def extrude_feature(self, depth, direction=1):
        """拉伸特征"""
        return self.model.FeatureManager.FeatureExtrusion2(
            True, False, False, direction, 0, depth/1000, 0.01, 
            False, False, False, False, 0, 0, False, False, False, 
            False, True, True, True, 0, 0, False
        )
    
    def revolve_feature(self, angle=360):
        """旋转特征"""
        return self.model.FeatureManager.FeatureRevolution2(
            True, True, False, False, False, False, 0, 0, 
            angle * math.pi / 180, 0, False, False, 0.01, 0, 0, 0, 0
        )
    
    def add_fillet(self, radius, edges=None):
        """添加圆角"""
        if edges:
            # 选择指定的边
            for edge in edges:
                self.model.Extension.SelectByID2(edge, "EDGE", 0, 0, 0, True, 0, None, 0)
        
        return self.model.FeatureManager.InsertFillet(radius/1000, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    
    def add_chamfer(self, distance, angle=45):
        """添加倒角"""
        return self.model.FeatureManager.InsertChamfer(
            4, 0, distance/1000, angle * math.pi / 180, 0, 0, 0, 0, 0, 0
        )
    
    def create_hole(self, diameter, depth, x, y, z):
        """创建孔"""
        # 选择面
        self.model.Extension.SelectByID2("", "FACE", x, y, z, False, 0, None, 0)
        
        # 创建孔
        return self.model.FeatureManager.HoleWizard5(
            0, 1, 1, "", 0, diameter/1000, depth/1000, 0.01, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        )
    
    # ==================== 装配体操作 ====================
    
    def add_component(self, file_path, x=0, y=0, z=0):
        """添加组件到装配体"""
        return self.model.AddComponent5(file_path, 0, "", True, "", x/1000, y/1000, z/1000)
    
    def add_mate(self, component1, component2, mate_type="COINCIDENT"):
        """添加配合关系"""
        mate_group = self.model.FeatureManager.CreateMateGroup()
        
        # 这里简化处理，实际使用时需要选择具体的几何元素
        mate = self.model.FeatureManager.AddMate3(
            0, 0, False, 0, 0, 0, 0, 0, 0, 0, "", False, False
        )
        
        return mate
    
    # ==================== 视图操作 ====================
    
    def zoom_to_fit(self):
        """缩放到合适大小"""
        return self.swApp.RunCommand(1157, "")
    
    def change_view(self, view_name):
        """改变视图方向"""
        view_map = {
            "front": 1,
            "back": 2,
            "left": 3,
            "right": 4,
            "top": 5,
            "bottom": 6,
            "iso": 7,
            "trimetric": 8,
            "dimetric": 9
        }
        
        if view_name.lower() in view_map:
            return self.model.ShowNamedView2(view_name, view_map[view_name.lower()])
    
    # ==================== 实用工具 ====================
    
    def get_document_info(self):
        """获取文档信息"""
        info = {
            "name": self.model.GetTitle(),
            "path": self.model.GetPathName(),
            "type": self.model.GetType(),
            "material": self.model.GetMaterialPropertyName(),
            "mass": self.model.GetMassProperties(0, 0),
        }
        return info
    
    def set_material(self, material_name):
        """设置材料"""
        return self.model.SetMaterialPropertyName("", material_name)
    
    def rebuild_model(self):
        """重建模型"""
        return self.model.EditRebuild3()

def demo_basic_operations():
    """基础操作演示"""
    print("🎯 SolidWorks API基础操作演示")
    print("="*50)
    
    api = SolidWorksAPIReference()
    
    if api.connect_to_solidworks():
        # 创建新零件
        api.create_new_part()
        
        # 创建基础几何体
        api.select_plane("前视基准面")
        api.start_sketch()
        api.create_rectangle(0, 0, 100, 50)
        api.exit_sketch()
        api.extrude_feature(25)
        
        # 添加圆角
        api.add_fillet(5)
        
        # 调整视图
        api.zoom_to_fit()
        api.change_view("iso")
        
        print("✅ 基础操作演示完成！")
        return api
    
    return None

if __name__ == "__main__":
    # 运行演示
    api = demo_basic_operations()
    
    if api:
        print("\n📚 您可以继续探索以下功能：")
        print("1. 创建圆柱体: api.create_cylinder()")
        print("2. 添加孔特征: api.create_hole()")
        print("3. 创建装配体: api.create_new_assembly()")
        print("4. 获取模型信息: api.get_document_info()")
        
        input("\n按Enter键继续...")