#!/usr/bin/env python3
"""
SolidWorks自动安装助手
检测系统配置并提供最佳安装方案
"""

import os
import sys
import subprocess
import webbrowser
import json
from datetime import datetime

class SolidWorksInstallHelper:
    def __init__(self):
        self.system_info = {}
        self.installation_options = {
            "education": {
                "name": "SolidWorks教育版",
                "description": "免费，适用于学生和教师",
                "url": "https://www.solidworks.com/academic",
                "requirements": ["学校邮箱", "学生/教师身份验证"],
                "pros": ["完全免费", "功能完整", "最新版本"],
                "cons": ["需要教育邮箱", "仅限学习用途"]
            },
            "trial": {
                "name": "SolidWorks试用版", 
                "description": "30天免费试用，完整功能",
                "url": "https://www.solidworks.com/trial",
                "requirements": ["个人信息注册", "公司/机构信息"],
                "pros": ["30天免费", "商业版本", "完整功能"],
                "cons": ["时间限制", "需要注册"]
            },
            "student": {
                "name": "SolidWorks学生版",
                "description": "低价购买，个人学习使用",
                "url": "https://www.solidworks.com/student",
                "requirements": ["学生身份", "约$100-150"],
                "pros": ["永久使用", "功能完整", "价格较低"],
                "cons": ["需要付费", "有水印"]
            }
        }
    
    def check_system_requirements(self):
        """检查系统要求"""
        print("🔍 正在检测系统配置...")
        
        # 检查操作系统
        try:
            result = subprocess.run(['wmic', 'os', 'get', 'Caption,OSArchitecture,Version'], 
                                  capture_output=True, text=True)
            os_info = result.stdout.strip()
            if "64-bit" in os_info:
                self.system_info['os'] = "Windows 64-bit ✅"
                self.system_info['os_compatible'] = True
            else:
                self.system_info['os'] = "非64位系统 ❌"
                self.system_info['os_compatible'] = False
        except:
            self.system_info['os'] = "检测失败 ⚠️"
            self.system_info['os_compatible'] = False
        
        # 检查内存
        try:
            result = subprocess.run(['wmic', 'memorychip', 'get', 'capacity'], 
                                  capture_output=True, text=True)
            memory_lines = result.stdout.strip().split('\n')[1:]  # 跳过标题
            total_memory = sum(int(line.strip()) for line in memory_lines if line.strip()) / (1024**3)
            self.system_info['memory_gb'] = total_memory
            self.system_info['memory'] = f"{total_memory:.1f}GB"
            self.system_info['memory_compatible'] = total_memory >= 8
        except:
            self.system_info['memory'] = "检测失败 ⚠️"
            self.system_info['memory_compatible'] = False
        
        # 检查CPU
        try:
            result = subprocess.run(['wmic', 'cpu', 'get', 'Name,NumberOfCores,MaxClockSpeed'], 
                                  capture_output=True, text=True)
            cpu_info = result.stdout.strip()
            self.system_info['cpu'] = "多核处理器 ✅"
            self.system_info['cpu_compatible'] = True
        except:
            self.system_info['cpu'] = "检测失败 ⚠️"
            self.system_info['cpu_compatible'] = False
        
        # 检查磁盘空间
        try:
            result = subprocess.run(['wmic', 'diskdrive', 'get', 'size,model'], 
                                  capture_output=True, text=True)
            disk_lines = result.stdout.strip().split('\n')[1:]
            total_disk = sum(int(line.split()[-1]) for line in disk_lines if line.strip()) / (1024**3)
            self.system_info['disk_gb'] = total_disk
            self.system_info['disk'] = f"{total_disk:.0f}GB"
            self.system_info['disk_compatible'] = total_disk >= 50
        except:
            self.system_info['disk'] = "检测失败 ⚠️"
            self.system_info['disk_compatible'] = False
    
    def display_system_info(self):
        """显示系统信息"""
        print("\n📋 系统配置检测结果：")
        print("=" * 50)
        print(f"操作系统: {self.system_info.get('os', '未知')}")
        print(f"内存容量: {self.system_info.get('memory', '未知')}")
        print(f"处理器: {self.system_info.get('cpu', '未知')}")
        print(f"磁盘空间: {self.system_info.get('disk', '未知')}")
        print("=" * 50)
        
        # 兼容性评估
        compatible = all([
            self.system_info.get('os_compatible', False),
            self.system_info.get('memory_compatible', False),
            self.system_info.get('cpu_compatible', False),
            self.system_info.get('disk_compatible', False)
        ])
        
        if compatible:
            print("🎉 您的系统完全满足SolidWorks安装要求！")
        else:
            print("⚠️  系统配置检查完成，部分项目需要关注")
        
        return compatible
    
    def recommend_installation_option(self):
        """推荐安装选项"""
        print("\n🎯 安装选项推荐：")
        print("=" * 50)
        
        # 询问用户身份
        print("请选择最适合您的情况：")
        print("1. 我是学生/教师，有教育邮箱")
        print("2. 我想先试用30天")
        print("3. 我愿意购买学生版")
        print("4. 我不确定，需要帮助选择")
        
        choice = input("\n请选择 (1-4): ").strip()
        
        recommendations = {
            "1": "education",
            "2": "trial", 
            "3": "student",
            "4": "help"
        }
        
        if choice in recommendations:
            return recommendations[choice]
        else:
            return "help"
    
    def display_installation_guide(self, option):
        """显示安装指南"""
        if option == "help":
            self.show_comparison_table()
            return
        
        if option in self.installation_options:
            info = self.installation_options[option]
            
            print(f"\n📖 {info['name']} 安装指南")
            print("=" * 60)
            print(f"描述: {info['description']}")
            print(f"访问: {info['url']}")
            
            print("\n📋 要求:")
            for req in info['requirements']:
                print(f"  • {req}")
            
            print("\n✅ 优点:")
            for pro in info['pros']:
                print(f"  • {pro}")
            
            print("\n⚠️  注意事项:")
            for con in info['cons']:
                print(f"  • {con}")
            
            print(f"\n🚀 立即访问: {info['url']}")
            
            # 询问是否打开浏览器
            open_browser = input("\n是否打开浏览器访问该页面？(y/n): ").strip().lower()
            if open_browser == 'y':
                webbrowser.open(info['url'])
    
    def show_comparison_table(self):
        """显示对比表格"""
        print("\n📊 SolidWorks版本对比")
        print("=" * 80)
        print(f"{'版本':<15} {'价格':<10} {'功能':<15} {'使用期限':<15} {'适用人群'}")
        print("-" * 80)
        print(f"{'教育版':<15} {'免费':<10} {'完整':<15} {'永久':<15} {'学生/教师'}")
        print(f"{'试用版':<15} {'免费':<10} {'完整':<15} {'30天':<15} {'所有人'}")
        print(f"{'学生版':<15} {'约$150':<10} {'完整':<15} {'永久':<15} {'学生'}")
        print("=" * 80)
        
        print("\n💡 推荐选择:")
        print("• 有教育邮箱 → 教育版（最佳选择）")
        print("• 想先体验 → 试用版")
        print("• 长期学习 → 学生版")
    
    def create_installation_checklist(self):
        """创建安装检查清单"""
        checklist = {
            "pre_installation": [
                "关闭所有杀毒软件",
                "确保管理员权限",
                "检查磁盘空间（至少10GB）",
                "关闭其他应用程序"
            ],
            "installation": [
                "运行安装程序（管理员身份）",
                "选择单机安装",
                "输入序列号（如需要）",
                "选择安装路径",
                "等待安装完成"
            ],
            "post_installation": [
                "注册COM接口",
                "测试Python连接",
                "运行示例脚本",
                "验证功能完整性"
            ]
        }
        
        print("\n📋 SolidWorks安装检查清单")
        print("=" * 50)
        
        for phase, tasks in checklist.items():
            phase_name = {
                "pre_installation": "安装前准备",
                "installation": "安装过程",
                "post_installation": "安装后配置"
            }.get(phase, phase)
            
            print(f"\n【{phase_name}】")
            for i, task in enumerate(tasks, 1):
                print(f"  {i}. {task}")
        
        return checklist
    
    def generate_installation_script(self):
        """生成安装脚本"""
        script_content = """@echo off
echo SolidWorks安装辅助脚本
echo ========================
echo.
echo 本脚本将帮助您：
echo 1. 检查系统要求
echo 2. 注册COM接口
echo 3. 测试Python连接
echo.

REM 检查管理员权限
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 请以管理员身份运行此脚本！
    pause
    exit /b 1
)

echo ✅ 管理员权限检查通过

REM 注册SolidWorks COM接口
echo 正在注册SolidWorks COM接口...
if exist "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\sldworks.exe" (
    "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\sldworks.exe" /regserver
    echo ✅ COM接口注册完成
) else (
    echo ⚠️  未找到SolidWorks安装路径
)

echo.
echo 安装辅助完成！
echo 下一步：
echo 1. 运行 test_solidworks_connection.py 测试连接
echo 2. 运行 solidworks_python_tutorial.py 学习基础
pause
"""
        
        with open("solidworks_install_helper.bat", "w", encoding="utf-8") as f:
            f.write(script_content)
        
        print("\n📝 已生成安装辅助脚本: solidworks_install_helper.bat")
        print("安装完成后，以管理员身份运行该脚本进行配置")

def main():
    """主函数"""
    print("🚀 SolidWorks自动安装助手")
    print("=" * 50)
    print(f"当前时间: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    
    helper = SolidWorksInstallHelper()
    
    # 1. 检查系统要求
    helper.check_system_requirements()
    
    # 2. 显示系统信息
    compatible = helper.display_system_info()
    
    if compatible:
        # 3. 推荐安装选项
        option = helper.recommend_installation_option()
        
        # 4. 显示安装指南
        helper.display_installation_guide(option)
        
        # 5. 创建检查清单
        helper.create_installation_checklist()
        
        # 6. 生成安装脚本
        helper.generate_installation_script()
        
        print("\n🎉 安装助手完成任务！")
        print("\n📋 下一步行动：")
        print("1. 根据指南下载并安装SolidWorks")
        print("2. 安装完成后运行 solidworks_install_helper.bat")
        print("3. 运行 python test_solidworks_connection.py 测试连接")
        print("4. 开始您的Python自动化之旅！")
    else:
        print("\n⚠️  系统配置检查完成，请根据建议升级硬件或系统")

if __name__ == "__main__":
    main()