# 医学3D影像查看器 (Python版本)

## 🎯 功能特点

- ✅ **3D体渲染**：真正的三维空间显示（非三视图）
- ✅ **NIfTI支持**：支持 .nii 和 .nii.gz 格式
- ✅ **鼠标交互**：拖动旋转、滚轮缩放
- ✅ **视角还原**：一键恢复初始视角
- ✅ **无需编译**：Python版本，开箱即用
- ✅ **可打包exe**：一键生成独立可执行文件

## 🚀 快速开始

### 方法一：一键运行（最简单）

1. **确保已安装 Python 3.8+**
   
   下载地址：https://www.python.org/downloads/
   
   ⚠️ 安装时勾选 "Add Python to PATH"

2. **双击运行批处理文件**
   ```
   安装并运行.bat
   ```

   这个脚本会自动：
   - 检查Python环境
   - 安装所有依赖包
   - 启动程序

### 方法二：使用 PowerShell

```powershell
# 进入目录
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13\python_version

# 安装依赖
pip install -r requirements.txt

# 运行程序
python main.py

# 打包成exe
.\run_and_build.ps1 -Build
# 或
.\run_and_build.ps1 -All   # 安装依赖 + 运行 + 打包
```

## 📦 打包成独立 exe

### 方法一：一键打包

双击运行：
```
打包成exe.bat
```

### 方法二：命令行打包

```powershell
# 安装 PyInstaller
pip install pyinstaller

# 打包成单个 exe
pyinstaller --onefile --windowed --name "MedicalImageViewer" main.py
```

### 打包结果

打包完成后，exe 文件位于：
```
dist\MedicalImageViewer.exe
```

**特点：**
- ✅ 单个独立文件
- ✅ 无需安装 Python
- ✅ 无需安装依赖包
- ✅ 可在任何 Windows 电脑运行

## 📋 依赖包说明

| 包名 | 用途 |
|------|------|
| PyQt6 | GUI 框架 |
| vtk | 3D 可视化和渲染 |
| nibabel | NIfTI 文件读取（备用） |
| numpy | 数值计算 |
| pyinstaller | 打包成 exe |

### 手动安装依赖

```powershell
pip install PyQt6 vtk nibabel numpy pyinstaller
```

## 🎮 使用说明

### 1. 打开文件
- 点击 **"打开文件"** 按钮
- 或从菜单选择 **文件 → 打开**
- 选择 `.nii` 或 `.nii.gz` 格式的文件

### 2. 3D交互
- **左键拖动**：旋转视角
- **滚轮滚动**：缩放图像
- **右键拖动**：平移图像
- **左下角坐标轴**：红色=X轴，绿色=Y轴，蓝色=Z轴

### 3. 还原视角
- 点击 **"还原"** 按钮
- 恢复到加载图像时的初始视角

### 4. 状态栏
- 显示图像尺寸和体素大小信息

## 🔧 测试数据

### 方法一：使用 Python 创建测试数据

创建 `create_test_data.py`：

```python
import nibabel as nib
import numpy as np
import os

os.makedirs('test_data', exist_ok=True)

# 创建 3D 数据
data = np.zeros((100, 100, 100), dtype=np.int16)
x, y, z = np.ogrid[-50:50, -50:50, -50:50]

# 大球体
mask1 = x**2 + y**2 + z**2 <= 30**2
data[mask1] = 500

# 中球体
mask2 = x**2 + (y-20)**2 + z**2 <= 15**2
data[mask2] = 1000

# 小球体
mask3 = (x+25)**2 + y**2 + z**2 <= 10**2
data[mask3] = 1500

# 添加噪点
data = data + np.random.normal(0, 30, data.shape).astype(np.int16)

# 保存
img = nib.Nifti1Image(data, np.eye(4))
nib.save(img, 'test_data/test_image.nii.gz')

print(f"测试数据已创建: test_data/test_image.nii.gz")
print(f"图像尺寸: {data.shape}")
```

运行：
```powershell
pip install nibabel numpy
python create_test_data.py
```

### 方法二：下载公开数据集

- **TCIA**: https://www.cancerimagingarchive.net/
- **OpenNeuro**: https://openneuro.org/
- **FSL 示例数据**: https://fsl.fmrib.ox.ac.uk/fsl/fslwiki/

## 📁 项目结构

```
python_version/
├── main.py              # 主程序
├── requirements.txt     # 依赖配置
├── run_and_build.ps1    # PowerShell 自动化脚本
├── 安装并运行.bat        # 一键安装运行（Windows批处理）
├── 打包成exe.bat         # 一键打包（Windows批处理）
└── README.md           # 本说明文件
```

## ⚠️ 常见问题

### Q1: 提示 "python 不是内部或外部命令"

**解决方法：**
1. 确保已安装 Python
2. 安装时勾选 "Add Python to PATH"
3. 或手动添加 Python 到系统 PATH

### Q2: pip 安装依赖失败

**解决方法：**
使用国内镜像源：
```powershell
pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

### Q3: VTK 相关错误

**解决方法：**
确保安装的是 VTK 9.0+：
```powershell
pip install vtk --upgrade
```

### Q4: 打包后的 exe 很大

**原因：** PyInstaller 会包含所有依赖库

**解决方法：**
- 这是正常现象（约 50-100MB）
- 使用 `--onefile` 参数会打包成单个文件
- 如需更小体积，可使用 `--onedir` 参数

### Q5: 无法打开 .nii.gz 文件

**解决方法：**
1. 确保文件格式正确
2. 尝试解压后打开 .nii 文件
3. 检查文件是否损坏

## 🆚 Python版 vs C++版

| 特性 | Python版 | C++版 |
|------|---------|-------|
| 安装难度 | ⭐ 简单（pip安装） | ⭐⭐⭐ 复杂（需编译VTK） |
| 启动速度 | 稍慢 | 快 |
| 运行性能 | 良好 | 优秀 |
| 打包体积 | 较大（50-100MB） | 较小（需复制DLL） |
| 跨平台 | ✅ 支持 | ✅ 支持 |
| 开发调试 | 方便 | 较复杂 |

**推荐：** 如果需要快速运行，选择 Python 版。

## 🔧 高级配置

### PowerShell 脚本参数

```powershell
# 仅安装依赖
.\run_and_build.ps1 -Install

# 仅运行程序
.\run_and_build.ps1 -Run

# 仅打包 exe
.\run_and_build.ps1 -Build

# 一条龙服务：安装依赖 -> 运行 -> 打包
.\run_and_build.ps1 -All
```

### PyInstaller 参数说明

```powershell
# 单个 exe 文件（推荐）
pyinstaller --onefile --windowed --name "MedicalImageViewer" main.py

# 文件夹形式（启动更快）
pyinstaller --onedir --windowed --name "MedicalImageViewer" main.py

# 添加图标
pyinstaller --onefile --windowed --icon=app.ico --name "MedicalImageViewer" main.py
```

## 📄 许可证

本项目采用开源许可证，可自由使用和修改。

## 🤝 技术支持

如遇到问题，请提供：
1. Python 版本 (`python --version`)
2. 错误信息截图
3. 操作系统版本

---

**享受 3D 医学影像可视化！** 🎉
