#!/usr/bin/env python3
"""
SolidWorks连接测试脚本
用于验证Python/pywin32与SolidWorks的集成是否正常
"""

import win32com.client
import time
import sys

def test_solidworks_connection():
    """测试SolidWorks连接"""
    print("🔄 正在连接SolidWorks...")
    
    try:
        # 尝试连接到SolidWorks
        swApp = win32com.client.Dispatch("SldWorks.Application")
        print("✅ 成功连接到SolidWorks!")
        
        # 检查版本信息
        version = swApp.RevisionNumber()
        print(f"📋 SolidWorks版本: {version}")
        
        # 设置可见性
        swApp.Visible = True
        print("👁️  SolidWorks已设置为可见")
        
        # 获取当前文档数量
        doc_count = swApp.GetDocumentCount()
        print(f"📄 当前打开的文档数: {doc_count}")
        
        # 测试创建新零件
        print("🔄 正在创建测试零件...")
        part = swApp.NewPart()
        if part:
            print("✅ 成功创建新零件!")
            
            # 获取零件名称
            part_name = part.GetTitle()
            print(f"📋 零件名称: {part_name}")
            
            # 等待2秒让用户看到
            time.sleep(2)
            
            # 关闭零件（不保存）
            swApp.CloseDoc(part_name)
            print("🗑️  测试零件已关闭")
            
        else:
            print("❌ 创建零件失败")
            return False
            
        print("\n🎉 所有测试通过! SolidWorks连接正常")
        return True
        
    except Exception as e:
        print(f"❌ 连接失败: {e}")
        print("\n🔧 故障排除建议:")
        print("1. 确保SolidWorks已安装并激活")
        print("2. 检查是否以管理员身份运行Python")
        print("3. 确认SolidWorks版本兼容性")
        print("4. 重启SolidWorks后再试")
        return False

def main():
    """主函数"""
    print("=" * 50)
    print("🚀 SolidWorks Python集成测试")
    print("=" * 50)
    
    # 检查Python版本
    print(f"🐍 Python版本: {sys.version}")
    
    # 测试pywin32
    try:
        import win32com.client
        print("✅ pywin32模块已安装")
    except ImportError:
        print("❌ pywin32未安装，请先安装: pip install pywin32")
        return
    
    # 测试SolidWorks连接
    success = test_solidworks_connection()
    
    if success:
        print("\n📚 下一步建议:")
        print("1. 运行 solidworks_python_tutorial.py 学习基础建模")
        print("2. 运行 solidworks_api_reference.py 查看API演示")
        print("3. 阅读 SOLIDWORKS_PYTHON_GUIDE.md 获取完整指南")
    else:
        print("\n❌ 请先解决连接问题再运行其他脚本")

if __name__ == "__main__":
    main()