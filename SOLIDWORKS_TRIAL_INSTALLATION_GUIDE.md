# 🚀 SolidWorks 2024 试用版安装详细步骤

## 📋 您的系统配置（完美兼容）

✅ **操作系统**: Windows 11 家庭中文版 64-bit  
✅ **处理器**: AMD Ryzen 9 7940HX (16核)  
✅ **内存**: 32GB (远超最低8GB要求)  
✅ **磁盘空间**: 1885GB (远超最低10GB要求)  

🎉 **您的系统配置非常优秀，SolidWorks运行将非常流畅！**

## 🎯 试用版安装详细步骤

### 第一步：注册SolidWorks账号

1. **访问试用版页面**
   - 打开浏览器，访问：https://www.solidworks.com/trial
   - 页面会自动跳转到中文版本

2. **填写注册信息**
   ```
   个人信息：
   - 姓名：您的真实姓名
   - 邮箱：常用邮箱地址
   - 电话：联系电话
   
   公司信息（可填写）：
   - 公司：个人学习可填写"个人学习"或"教育机构"
   - 行业：选择"教育"或"个人爱好"
   - 职位：选择"学生"或"工程师"
   ```

3. **选择试用产品**
   - 选择 "SolidWorks Standard"（标准版）
   - 或选择 "SolidWorks Premium"（高级版，功能更全）

### 第二步：下载安装程序

1. **获取下载链接**
   - 注册完成后，SolidWorks会发送下载链接到您的邮箱
   - 或者在网站上直接获取下载链接

2. **下载主程序**
   ```
   文件大小：约 15-20GB
   下载时间：根据网络情况（建议稳定WiFi环境）
   下载内容：SolidWorks 2024 安装包 + 帮助文档
   ```

### 第三步：安装前准备

1. **关闭安全软件**
   ```batch
   # 建议临时关闭：
   - Windows Defender 实时保护
   - 第三方杀毒软件（360、腾讯电脑管家等）
   - 防火墙（安装完成后可重新开启）
   ```

2. **清理系统**
   ```batch
   # 清理临时文件
   1. 按 Win+R，输入 %temp%，删除所有文件
   2. 按 Win+R，输入 temp，删除所有文件
   3. 清空回收站
   ```

3. **准备管理员权限**
   - 确保当前账户有管理员权限
   - 准备管理员密码（如需要）

### 第四步：安装过程

1. **启动安装程序**
   ```
   1. 找到下载的安装包（通常是 SolidWorksSetup.exe）
   2. 右键点击 → 以管理员身份运行
   3. 如果弹出UAC提示，点击"是"
   ```

2. **安装向导设置**
   ```
   欢迎界面：
   - 选择 "单机安装"
   - 点击 "下一步"
   
   序列号界面：
   - 试用版通常会自动填写序列号
   - 如果为空，检查邮箱或试用版页面
   
   安装选项：
   - 安装类型：完整安装（推荐）
   - 安装路径：默认 C:\Program Files\SOLIDWORKS Corp\
   - 产品：勾选 SolidWorks + 帮助文档
   
   功能选择：
   - ☑️ SolidWorks 主程序
   - ☑️ SolidWorks Toolbox（标准件库）
   - ☑️ eDrawings（查看器）
   - ☑️ 帮助文档（推荐）
   ```

3. **等待安装完成**
   ```
   安装时间：30-60分钟（根据系统性能）
   进度：不要关闭安装窗口
   重启：安装完成后可能需要重启系统
   ```

### 第五步：安装后配置

1. **首次启动设置**
   ```
   1. 启动 SolidWorks（首次启动可能较慢）
   2. 接受许可协议
   3. 选择界面语言（简体中文）
   4. 设置默认模板（选择ISO标准）
   5. 完成初始设置向导
   ```

2. **注册COM接口**
   以管理员身份运行命令提示符：
   ```batch
   # 打开命令提示符（管理员）
   Win+X → 选择"终端(管理员)"
   
   # 输入以下命令：
   "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\sldworks.exe" /regserver
   
   # 如果成功，不会有任何输出
   ```

3. **验证安装**
   ```python
   # 运行我们的测试脚本
   python test_solidworks_connection.py
   
   # 期望输出：
   # ✅ 成功连接到SolidWorks!
   # 📋 SolidWorks版本: 2024.x.x
   ```

## 🎯 Python自动化测试

安装完成后，按顺序运行以下测试：

### 1. 基础连接测试
```bash
python test_solidworks_connection.py
```

### 2. 基础建模教程
```bash
python solidworks_python_tutorial.py
```

### 3. API参考演示
```bash
python solidworks_api_reference.py
```

## 🚀 快速开始您的第一个项目

### 创建机器狗零件
```python
# 保存为: create_dog_leg.py
import win32com.client

def create_dog_leg():
    # 连接到SolidWorks
    swApp = win32com.client.Dispatch("SldWorks.Application")
    swApp.Visible = True
    
    # 创建新零件
    part = swApp.NewPart()
    
    # 创建草图
    part.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
    part.SketchManager.InsertSketch(True)
    
    # 创建矩形（100mm x 20mm）
    part.SketchManager.CreateCornerRectangle(0, 0, 0, 0.1, 0.02, 0)  # 单位：米
    
    # 退出草图
    part.SketchManager.InsertSketch(True)
    
    # 拉伸（长度200mm）
    part.FeatureManager.FeatureExtrusion2(
        True, False, False, 0, 0, 0.2, 0.01, False, False, False,
        False, 0, 0, False, False, False, False, True, True, True, 0, 0, False
    )
    
    # 保存
    part.SaveAs3("dog_leg.SLDPRT", 0, 0)
    print("✅ 机器狗腿部零件创建完成！")

if __name__ == "__main__":
    create_dog_leg()
```

运行：
```bash
python create_dog_leg.py
```

## 📚 学习资源

### 官方资源
- [SolidWorks官方教程](https://www.solidworks.com/sw/support/tutorials.htm)
- [SolidWorks API帮助文档](https://help.solidworks.com/)

### 视频教程
- B站搜索："SolidWorks 2024 教程"
- YouTube搜索："SolidWorks Python automation"

### 我们的教程文件
- `SOLIDWORKS_PYTHON_GUIDE.md` - Python自动化完整指南
- `solidworks_python_tutorial.py` - 基础建模教程
- `solidworks_api_reference.py` - API参考手册

## 🆘 常见问题解决

### 安装失败
```
问题：安装程序无法启动
解决：
1. 检查管理员权限
2. 关闭杀毒软件
3. 重新下载安装包

问题：序列号无效
解决：
1. 检查试用版注册邮箱
2. 重新获取序列号
3. 联系SolidWorks支持
```

### Python连接失败
```
问题：COM接口错误
解决：
1. 以管理员身份运行命令提示符
2. 重新注册COM接口
3. 重启SolidWorks和Python

问题：无法创建对象
解决：
1. 检查SolidWorks是否启动
2. 确认版本兼容性
3. 重新安装pywin32
```

## 🎉 安装成功后的下一步

1. **学习基础建模**（第1-2天）
   - 创建简单几何体
   - 学习草图绘制
   - 理解特征概念

2. **Python自动化**（第3-5天）
   - 修改示例代码
   - 创建自定义函数
   - 批量处理模型

3. **机器狗项目集成**（第1周后）
   - 设计腿部机构
   - 创建身体结构
   - 参数化建模

## 📞 获取帮助

如果您在安装过程中遇到问题：

1. **运行诊断脚本**：`python verify_solidworks_setup.py`
2. **查看错误日志**：检查终端输出
3. **联系我们**：告诉我具体的错误信息
4. **SolidWorks支持**：访问官方支持论坛

---

🚀 **准备好开始了吗？**

按照上面的步骤开始安装，有任何问题随时问我！安装完成后，我们就可以开始创建您的第一个Python自动化建模项目了！