# 医学3D影像查看器 - 编译和使用指南

## 依赖项

在编译此项目之前，需要安装以下依赖项：

### 1. Qt5
- 下载并安装 Qt5 (推荐 Qt 5.15 或更高版本)
- 确保包含 Qt Widgets 模块
- 设置 Qt5_DIR 环境变量或在 CMake 中指定 Qt5 路径

### 2. VTK
- 下载并编译 VTK (推荐 VTK 9.0 或更高版本)
- 确保启用以下模块：
  - vtkRenderingOpenGL2
  - vtkRenderingVolumeOpenGL2
  - vtkInteractionStyle
  - vtkRenderingFreeType
  - vtkIOImage
  - vtkGUISupportQt
- 设置 VTK_DIR 环境变量或在 CMake 中指定 VTK 路径

### 3. CMake
- 下载并安装 CMake 3.16 或更高版本

## 编译步骤

### Windows 平台

1. 创建构建目录：
```bash
mkdir build
cd build
```

2. 运行 CMake 配置：
```bash
cmake .. -DCMAKE_PREFIX_PATH="C:/Qt/5.15.2/msvc2019_64;C:/VTK/build"
```

或者使用 CMake GUI：
- 打开 CMake GUI
- 设置源码目录为项目根目录
- 设置构建目录为 build 文件夹
- 点击 Configure
- 指定 Qt5 和 VTK 的路径
- 点击 Generate

3. 编译项目：
```bash
cmake --build . --config Release
```

或者在 Visual Studio 中打开生成的解决方案并编译。

## 获取测试数据

可以从以下来源获取 NIfTI 格式的测试数据：

### 1. 公开数据集
- **TCIA (The Cancer Imaging Archive)**: https://www.cancerimagingarchive.net/
- **OpenNeuro**: https://openneuro.org/
- **ABIDE 数据集**: http://fcon_1000.projects.nitrc.org/indi/abide/

### 2. 示例数据
- **MRIcroGL 示例数据**: https://www.nitrc.org/projects/mricrogl/
- **FSL 示例数据**: https://fsl.fmrib.ox.ac.uk/fsl/fslwiki/FslInstallation#Testing_your_installation

### 3. 创建简单测试数据
可以使用 Python 和 nibabel 库创建简单的测试数据：

```python
import nibabel as nib
import numpy as np

# 创建一个简单的 3D 球体数据
data = np.zeros((100, 100, 100), dtype=np.int16)

# 创建球体
x, y, z = np.ogrid[-50:50, -50:50, -50:50]
mask = x**2 + y**2 + z**2 <= 25**2
data[mask] = 1000

# 添加一些噪点
data = data + np.random.normal(0, 50, data.shape).astype(np.int16)

# 创建 NIfTI 图像
img = nib.Nifti1Image(data, np.eye(4))

# 保存为 .nii.gz 文件
nib.save(img, 'test_image.nii.gz')

print("测试数据已创建: test_image.nii.gz")
```

## 使用方法

1. 运行编译后的程序 `MedicalImageViewer.exe`

2. 点击 "打开文件" 按钮或从菜单栏选择 "文件" -> "打开"

3. 选择一个 NIfTI 格式的文件 (.nii 或 .nii.gz)

4. 图像加载后，可以：
   - **拖动鼠标**: 旋转视角
   - **滚轮滚动**: 缩放图像
   - **右键拖动**: 平移图像

5. 点击 "还原" 按钮恢复到初始视角

## 界面说明

- **状态栏**: 显示图像尺寸和体素大小信息
- **左下角**: 显示坐标轴方向指示器 (红色=X轴, 绿色=Y轴, 蓝色=Z轴)
- **背景**: 深蓝色背景，提供良好的对比度

## 故障排除

### 1. CMake 找不到 Qt5
- 确保 Qt5 已正确安装
- 在 CMake 中手动设置 Qt5_DIR 路径 (例如：C:/Qt/5.15.2/msvc2019_64/lib/cmake/Qt5)

### 2. CMake 找不到 VTK
- 确保 VTK 已正确编译
- 在 CMake 中手动设置 VTK_DIR 路径 (例如：C:/VTK/build)

### 3. 程序运行时缺少 DLL
- 将 Qt5 的 bin 目录添加到 PATH 环境变量
- 将 VTK 的 bin 目录添加到 PATH 环境变量
- 或者将所需的 DLL 文件复制到程序所在目录

### 4. 图像显示为黑色
- 检查图像的灰度值范围
- 确保图像数据格式被正确识别
- 尝试使用不同的 NIfTI 文件

## 技术支持

如果遇到问题，请检查：
1. 所有依赖项是否正确安装
2. CMake 配置是否成功
3. 编译器是否支持 C++17 标准
4. 测试数据是否为有效的 NIfTI 格式

## 许可证

本项目采用开源许可证，可自由使用和修改。
