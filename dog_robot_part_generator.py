#!/usr/bin/env python3
"""
机器狗零件自动化生成器
创建您的第一个SolidWorks Python自动化项目
"""

import win32com.client
import pythoncom
import math
import os

class DogRobotPartGenerator:
    def __init__(self):
        """初始化SolidWorks连接"""
        try:
            self.swApp = win32com.client.Dispatch("SldWorks.Application")
            self.swApp.Visible = True
            print("✅ 成功连接到SolidWorks")
        except Exception as e:
            print(f"❌ 连接失败: {e}")
            print("请确保SolidWorks已安装并正确注册COM接口")
            return None
    
    def create_dog_leg(self, length=200, width=30, height=25):
        """创建机器狗腿部零件"""
        print(f"🦴 创建机器狗腿部零件 (长度: {length}mm)")
        
        # 创建新零件
        part = self.swApp.NewPart()
        model = part
        
        # 设置单位（毫米）
        model.SetUserPreferenceIntegerValue(2, 1)  # swUnitsLinear = 2, swMM = 1
        
        # 选择前视基准面
        model.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
        
        # 开始草图
        model.SketchManager.InsertSketch(True)
        
        # 创建腿部轮廓（简化形状）
        # 主体部分
        model.SketchManager.CreateCornerRectangle(0, 0, 0, length/1000, width/1000, 0)
        
        # 添加圆角（关节位置）
        model.SketchManager.CreateArc(
            length/2000, width/2000, 0,  # 中心点
            length/2000, 0, 0,           # 起点
            length/2000, width/1000, 0,  # 终点
            1  # 逆时针
        )
        
        # 退出草图
        model.SketchManager.InsertSketch(True)
        
        # 拉伸特征
        feature = model.FeatureManager.FeatureExtrusion2(
            True, False, False,  # 方向1
            0, 0,  # 终止条件
            height/1000, 0.01,  # 拉伸深度，拔模角度
            False, False, False, False,  # 其他参数
            False, False, False, False,  # 薄壁特征
            False, 0, 0,  # 方向2
            False,  # 合并结果
            False,  # 反向
            False,  # 旋转
            0, 0, 0, 0, 0, 0  # 其他参数
        )
        
        # 添加圆角特征（边缘倒角）
        model.Extension.SelectByID2("", "EDGE", 0, 0, 0, False, 0, None, 0)
        model.FeatureManager.InsertFeatureFillet2(2, 0, 0.005, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        
        # 保存零件
        save_path = os.path.join(os.getcwd(), f"dog_leg_L{length}.SLDPRT")
        model.SaveAs3(save_path, 0, 0)
        
        print(f"✅ 腿部零件已保存: {save_path}")
        return model
    
    def create_dog_body(self, length=300, width=200, height=150):
        """创建机器狗身体零件"""
        print(f"🐕 创建机器狗身体零件 (尺寸: {length}x{width}x{height}mm)")
        
        # 创建新零件
        part = self.swApp.NewPart()
        model = part
        
        # 设置单位
        model.SetUserPreferenceIntegerValue(2, 1)  # swUnitsLinear = 2, swMM = 1
        
        # 选择前视基准面
        model.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
        
        # 开始草图
        model.SketchManager.InsertSketch(True)
        
        # 创建身体轮廓（椭圆形）
        center_x = length/2000
        center_y = width/2000
        radius_x = length/2000
        radius_y = width/2000
        
        # 创建椭圆
        model.SketchManager.CreateEllipse(
            center_x, center_y, 0,  # 中心点
            center_x + radius_x, center_y, 0,  # 长轴端点
            center_x, center_y + radius_y, 0   # 短轴端点
        )
        
        # 退出草图
        model.SketchManager.InsertSketch(True)
        
        # 拉伸特征
        feature = model.FeatureManager.FeatureExtrusion2(
            True, False, False,  # 方向1
            0, 0,  # 终止条件
            height/1000, 0.01,  # 拉伸深度，拔模角度
            False, False, False, False,  # 其他参数
            False, False, False, False,  # 薄壁特征
            False, 0, 0,  # 方向2
            False,  # 合并结果
            False,  # 反向
            False,  # 旋转
            0, 0, 0, 0, 0, 0  # 其他参数
        )
        
        # 添加一些装饰特征（模拟传感器安装孔）
        # 选择顶面
        model.Extension.SelectByID2("", "FACE", center_x, center_y, height/1000, False, 0, None, 0)
        
        # 开始新草图
        model.SketchManager.InsertSketch(True)
        
        # 创建圆（传感器孔）
        sensor_radius = 0.01  # 10mm
        model.SketchManager.CreateCircle(center_x, center_y, 0, center_x + sensor_radius, center_y, 0)
        
        # 退出草图
        model.SketchManager.InsertSketch(True)
        
        # 拉伸切除（创建孔）
        model.FeatureManager.FeatureCut4(
            True, False, False,  # 方向
            0, 0,  # 终止条件
            height/1000, 0.01,  # 切除深度
            False, False, False, False, False,  # 其他参数
            False, 0, 0,  # 方向2
            False,  # 反向
            False,  # 旋转
            0, 0, 0, 0, 0, 0,  # 其他参数
            False  # 合并结果
        )
        
        # 保存零件
        save_path = os.path.join(os.getcwd(), f"dog_body_{length}x{width}.SLDPRT")
        model.SaveAs3(save_path, 0, 0)
        
        print(f"✅ 身体零件已保存: {save_path}")
        return model
    
    def create_joint_connector(self, diameter=20, height=30):
        """创建关节连接器"""
        print(f"🔗 创建关节连接器 (直径: {diameter}mm, 高度: {height}mm)")
        
        # 创建新零件
        part = self.swApp.NewPart()
        model = part
        
        # 设置单位
        model.SetUserPreferenceIntegerValue(2, 1)  # swUnitsLinear = 2, swMM = 1
        
        # 选择前视基准面
        model.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
        
        # 开始草图
        model.SketchManager.InsertSketch(True)
        
        # 创建圆
        radius = diameter/2000  # 转换为米
        model.SketchManager.CreateCircle(0, 0, 0, radius, 0, 0)
        
        # 退出草图
        model.SketchManager.InsertSketch(True)
        
        # 拉伸特征
        feature = model.FeatureManager.FeatureExtrusion2(
            True, False, False,  # 方向1
            0, 0,  # 终止条件
            height/1000, 0.01,  # 拉伸深度，拔模角度
            False, False, False, False,  # 其他参数
            False, False, False, False,  # 薄壁特征
            False, 0, 0,  # 方向2
            False,  # 合并结果
            False,  # 反向
            False,  # 旋转
            0, 0, 0, 0, 0, 0  # 其他参数
        )
        
        # 添加中心孔
        model.Extension.SelectByID2("", "FACE", 0, 0, height/1000, False, 0, None, 0)
        model.SketchManager.InsertSketch(True)
        
        # 创建小圆（孔）
        hole_radius = radius * 0.3  # 30%的孔径
        model.SketchManager.CreateCircle(0, 0, 0, hole_radius, 0, 0)
        
        model.SketchManager.InsertSketch(True)
        
        # 拉伸切除
        model.FeatureManager.FeatureCut4(
            True, False, False,  # 方向
            0, 0,  # 终止条件
            height/1000, 0.01,  # 切除深度
            False, False, False, False, False,  # 其他参数
            False, 0, 0,  # 方向2
            False,  # 反向
            False,  # 旋转
            0, 0, 0, 0, 0, 0,  # 其他参数
            False  # 合并结果
        )
        
        # 保存零件
        save_path = os.path.join(os.getcwd(), f"joint_connector_D{diameter}.SLDPRT")
        model.SaveAs3(save_path, 0, 0)
        
        print(f"✅ 关节连接器已保存: {save_path}")
        return model
    
    def batch_create_parts(self):
        """批量创建机器狗零件"""
        print("🚀 开始批量创建机器狗零件...")
        
        parts_created = []
        
        try:
            # 创建不同尺寸的腿部
            leg_sizes = [150, 200, 250]
            for size in leg_sizes:
                leg = self.create_dog_leg(length=size)
                parts_created.append(f"腿部_L{size}")
            
            # 创建身体
            body = self.create_dog_body()
            parts_created.append("身体主体")
            
            # 创建关节连接器
            connectors = self.create_joint_connector()
            parts_created.append("关节连接器")
            
            print(f"\n🎉 批量创建完成！共创建 {len(parts_created)} 个零件：")
            for i, part in enumerate(parts_created, 1):
                print(f"  {i}. {part}")
            
            return parts_created
            
        except Exception as e:
            print(f"❌ 批量创建过程中出错: {e}")
            return parts_created

def main():
    """主函数"""
    print("🤖 机器狗零件自动化生成器")
    print("=" * 50)
    
    try:
        # 创建生成器
        generator = DogRobotPartGenerator()
        
        if generator.swApp is None:
            print("❌ 无法连接到SolidWorks，请先确保SolidWorks已正确安装")
            return
        
        print("✅ 生成器初始化完成")
        
        # 显示菜单
        while True:
            print("\n📋 请选择要创建的项目：")
            print("1. 创建腿部零件")
            print("2. 创建身体零件")
            print("3. 创建关节连接器")
            print("4. 批量创建所有零件")
            print("5. 退出")
            
            choice = input("\n请选择 (1-5): ").strip()
            
            if choice == "1":
                length = int(input("请输入腿部长度 (mm) [默认200]: ") or "200")
                generator.create_dog_leg(length=length)
            
            elif choice == "2":
                length = int(input("请输入身体长度 (mm) [默认300]: ") or "300")
                width = int(input("请输入身体宽度 (mm) [默认200]: ") or "200")
                height = int(input("请输入身体高度 (mm) [默认150]: ") or "150")
                generator.create_dog_body(length=length, width=width, height=height)
            
            elif choice == "3":
                diameter = int(input("请输入连接器直径 (mm) [默认20]: ") or "20")
                height = int(input("请输入连接器高度 (mm) [默认30]: ") or "30")
                generator.create_joint_connector(diameter=diameter, height=height)
            
            elif choice == "4":
                generator.batch_create_parts()
            
            elif choice == "5":
                print("👋 感谢使用机器狗零件生成器！")
                break
            
            else:
                print("❌ 无效选择，请重新输入")
    
    except KeyboardInterrupt:
        print("\n👋 用户中断操作")
    except Exception as e:
        print(f"❌ 发生错误: {e}")

if __name__ == "__main__":
    main()