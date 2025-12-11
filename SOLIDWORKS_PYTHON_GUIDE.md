# 🏗️ SolidWorks Python自动化建模 - 新手入门指南

## 📋 环境要求

### 1. 安装要求
- ✅ Windows操作系统（已检测：Windows）
- ✅ SolidWorks（需要已安装并激活）
- ✅ Python 3.7+（已检测：Python 3.12.0）
- ✅ pywin32（已检测：已安装）

### 2. 准备工作
1. 确保SolidWorks可以正常启动
2. 关闭所有SolidWorks文档（避免冲突）
3. 以管理员身份运行Python（某些操作需要管理员权限）

## 🚀 快速开始

### 步骤1：运行基础教程
```bash
python solidworks_python_tutorial.py
```

### 步骤2：运行API参考演示
```bash
python solidworks_api_reference.py
```

## 📚 基础概念

### SolidWorks对象模型
```
SldWorks.Application (主应用)
├── ModelDoc2 (当前文档)
│   ├── SketchManager (草图管理器)
│   ├── FeatureManager (特征管理器)
│   └── Extension (扩展功能)
└── FeatureManager (特征管理器)
```

### 常用单位
- **长度**：米(m) - API中所有长度单位都是米
- **角度**：弧度(rad) - 需要转换：角度 × π/180
- **坐标**：毫米(mm) - 用户界面显示单位

## 🎯 基础操作流程

### 1. 创建零件
```python
# 连接到SolidWorks
swApp = win32com.client.Dispatch("SldWorks.Application")
swApp.Visible = True

# 创建新零件
part = swApp.NewPart()
```

### 2. 创建草图
```python
# 选择基准面
part.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)

# 开始草图
part.SketchManager.InsertSketch(True)

# 创建几何图形
part.SketchManager.CreateCornerRectangle(0, 0, 0, 100, 50, 0)

# 退出草图
part.SketchManager.InsertSketch(True)
```

### 3. 创建特征
```python
# 拉伸特征
feature = part.FeatureManager.FeatureExtrusion2(
    True, False, False, 0, 0, 0.025, 0.01, False, False, False,
    False, 0, 0, False, False, False, False, True, True, True, 0, 0, False
)
```

## 🛠️ 实用技巧

### 1. 错误处理
```python
try:
    # SolidWorks操作
    result = some_solidworks_operation()
    if not result:
        print("操作失败，检查参数")
except Exception as e:
    print(f"错误: {e}")
```

### 2. 单位转换函数
```python
def mm_to_m(millimeters):
    """毫米转米"""
    return millimeters / 1000.0

def deg_to_rad(degrees):
    """角度转弧度"""
    return degrees * 3.14159265359 / 180.0
```

### 3. 选择对象技巧
```python
# 选择边
part.Extension.SelectByID2("", "EDGE", x, y, z, False, 0, None, 0)

# 选择面
part.Extension.SelectByID2("", "FACE", x, y, z, False, 0, None, 0)

# 选择基准面
part.Extension.SelectByID2("前视基准面", "PLANE", 0, 0, 0, False, 0, None, 0)
```

## 📖 进阶学习路径

### 第1周：基础建模
- [ ] 学习创建基本几何体（立方体、圆柱体）
- [ ] 掌握草图绘制技巧
- [ ] 理解拉伸和旋转特征

### 第2周：特征操作
- [ ] 学习圆角和倒角
- [ ] 掌握孔特征创建
- [ ] 理解特征树结构

### 第3周：装配体
- [ ] 学习装配体创建
- [ ] 掌握配合关系
- [ ] 理解组件管理

### 第4周：自动化项目
- [ ] 创建参数化模型
- [ ] 批量处理文件
- [ ] 自定义功能开发

## 🔧 常见问题解决

### 问题1：连接SolidWorks失败
```python
# 确保SolidWorks已安装并激活
# 尝试重启SolidWorks
# 检查COM接口是否正常
```

### 问题2：选择对象失败
```python
# 确保坐标正确
# 检查对象是否存在
# 使用适当的选择类型
```

### 问题3：特征创建失败
```python
# 检查草图是否闭合
# 确保参数在有效范围内
# 验证几何约束
```

## 📚 推荐学习资源

### 官方资源
- [SolidWorks API帮助文档](https://help.solidworks.com/)
- [SolidWorks API论坛](https://forum.solidworks.com/)

### Python资源
- [pywin32文档](https://github.com/mhammond/pywin32)
- [Python COM编程](https://docs.microsoft.com/en-us/windows/win32/com/com-api)

## 🎓 下一步学习建议

1. **修改教程代码**：尝试改变尺寸、形状和位置
2. **创建复杂几何体**：组合多个特征创建复杂模型
3. **参数化设计**：使用变量控制模型尺寸
4. **批量处理**：自动化多个文件的操作
5. **集成项目**：将SolidWorks与您的机器狗项目结合

## 💡 与机器狗项目结合的想法

1. **零件生成器**：为机器狗自动生成定制零件
2. **装配自动化**：自动装配机器狗组件
3. **参数优化**：根据仿真结果优化设计
4. **批量导出**：自动生成不同配置的模型

---

🚀 **现在就开始您的SolidWorks自动化之旅吧！**

先运行基础教程，然后逐步探索更多功能。有任何问题随时问我！