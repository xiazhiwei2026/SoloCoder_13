# 医学3D影像查看器 - 编译和使用指南

## 依赖项

在编译此项目之前，需要安装以下依赖项：

### 1. Qt5
- **版本要求**: Qt 5.15 或更高版本
- **安装方式**: 
  - 从 Qt 官网下载在线安装器: https://www.qt.io/download
  - 安装时确保选择 `Qt Widgets` 模块
  - 对于 Windows，推荐使用 MSVC 编译器版本

### 2. VTK
- **版本要求**: VTK 9.0 或更高版本
- **必须启用的模块**:
  - `VTK_Group_Qt` (如果使用CMake配置VTK)
  - 或者手动启用: `GUISupportQt`, `ViewsQt`, `RenderingOpenGL2`, `RenderingVolumeOpenGL2`
- **编译指南**:
  1. 下载 VTK 源码: https://vtk.org/download/
  2. 使用 CMake 配置:
     - 设置 `VTK_GROUP_ENABLE_Qt=YES`
     - 设置 `CMAKE_PREFIX_PATH` 指向 Qt5 安装目录
     - 确保 `VTK_USE_GUISupportQt` 和 `VTK_USE_ViewsQt` 启用
  3. 使用 Visual Studio 编译 (Release 模式)

### 3. CMake
- **版本要求**: CMake 3.16 或更高版本
- **下载地址**: https://cmake.org/download/

### 4. 编译器
- **Windows**: Visual Studio 2019 或更高版本 (MSVC 编译器)
- 确保安装了 "使用 C++ 的桌面开发" 工作负载

## 常见问题诊断

### 问题1: `fatal error: QMainWindow: No such file or directory`

**原因**: CMake 没有正确找到 Qt5，或者 Qt5 没有正确安装。

**解决方案**:

#### 步骤1: 验证 Qt5 安装
1. 打开命令提示符 (cmd) 或 PowerShell
2. 检查 Qt5 安装目录，通常在:
   - `C:\Qt\5.15.2\msvc2019_64` (64位)
   - `C:\Qt\5.15.2\msvc2019` (32位)
3. 确认 `include\QtWidgets\QMainWindow` 文件存在:
   ```
   dir C:\Qt\5.15.2\msvc2019_64\include\QtWidgets\QMainWindow
   ```

#### 步骤2: 设置环境变量 (推荐)
创建或编辑系统环境变量:

**变量名**: `Qt5_DIR`
**变量值**: `C:\Qt\5.15.2\msvc2019_64\lib\cmake\Qt5`

**变量名**: `VTK_DIR`
**变量值**: `C:\VTK\build\lib\cmake\vtk-9.3` (根据你的VTK版本调整)

**变量名**: `CMAKE_PREFIX_PATH`
**变量值**: `C:\Qt\5.15.2\msvc2019_64;C:\VTK\build`

#### 步骤3: 在 CMake 命令中显式指定路径
如果环境变量设置不起作用，可以在 cmake 命令中显式指定:

```powershell
cmake .. -G "Visual Studio 16 2019" -A x64 `
    -DCMAKE_PREFIX_PATH="C:/Qt/5.15.2/msvc2019_64;C:/VTK/build" `
    -DQt5_DIR="C:/Qt/5.15.2/msvc2019_64/lib/cmake/Qt5" `
    -DVTK_DIR="C:/VTK/build/lib/cmake/vtk-9.3"
```

### 问题2: VTK 找不到 Qt5

**原因**: VTK 编译时没有启用 Qt 支持，或者 Qt 路径配置错误。

**解决方案**:

#### 重新配置 VTK:
1. 删除 VTK 构建目录，重新创建
2. 使用 CMake GUI 或命令行配置 VTK:
   ```powershell
   cmake .. -G "Visual Studio 16 2019" -A x64 `
       -DCMAKE_PREFIX_PATH="C:/Qt/5.15.2/msvc2019_64" `
       -DVTK_GROUP_ENABLE_Qt=YES `
       -DVTK_USE_GUISupportQt=ON `
       -DVTK_USE_ViewsQt=ON `
       -DBUILD_SHARED_LIBS=ON `
       -DCMAKE_BUILD_TYPE=Release
   ```
3. 使用 Visual Studio 编译 VTK (Release 模式)

### 问题3: 链接错误 - 找不到 Qt5::Widgets

**原因**: 链接器找不到 Qt5 的库文件。

**解决方案**:
1. 确认使用的是相同的编译器 (都是 MSVC 2019 64位)
2. 确认 Qt5 和 VTK 都使用相同的构建配置 (都是 Release 或都是 Debug)
3. 将 Qt5 的 bin 目录添加到 PATH:
   ```powershell
   set PATH=C:\Qt\5.15.2\msvc2019_64\bin;%PATH%
   ```

### 问题4: `QVTKOpenGLNativeWidget` 找不到

**原因**: 不同版本的 VTK 使用不同的 Qt 组件名称。

**解决方案**:
根据你的 VTK 版本，可能需要修改 `MainWindow.h` 中的包含语句:

**VTK 9.0+**: 使用 `QVTKOpenGLNativeWidget` (当前配置)
```cpp
#include <QVTKOpenGLNativeWidget.h>
```

**VTK 8.x**: 可能需要使用 `QVTKOpenGLWidget`
```cpp
#include <QVTKOpenGLWidget.h>
```

## 详细构建步骤 (Windows)

### 方法1: 使用 Visual Studio 2019/2022 (推荐)

#### 步骤1: 设置环境
打开 "x64 Native Tools Command Prompt for Visual Studio 2019"

#### 步骤2: 设置 Qt 和 VTK 路径
```powershell
# 设置 Qt5 路径 (根据你的安装调整)
set Qt5_DIR=C:\Qt\5.15.2\msvc2019_64\lib\cmake\Qt5

# 设置 VTK 路径 (根据你的安装调整)
set VTK_DIR=C:\VTK\build\lib\cmake\vtk-9.3

# 将 Qt5 bin 添加到 PATH
set PATH=C:\Qt\5.15.2\msvc2019_64\bin;%PATH%
set PATH=C:\VTK\build\bin\Release;%PATH%
```

#### 步骤3: 创建构建目录
```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13
mkdir build
cd build
```

#### 步骤4: 运行 CMake 配置
```powershell
cmake .. -G "Visual Studio 16 2019" -A x64
```

#### 步骤5: 编译项目
```powershell
cmake --build . --config Release
```

#### 步骤6: 运行程序
```powershell
.\Release\MedicalImageViewer.exe
```

### 方法2: 使用 CMake GUI

#### 步骤1: 打开 CMake GUI
- 设置 "Where is the source code": `C:/Users/DELL/Downloads/SoloCoder0to1/SoloCoder_13`
- 设置 "Where to build the binaries": `C:/Users/DELL/Downloads/SoloCoder0to1/SoloCoder_13/build`

#### 步骤2: 配置
- 点击 "Configure" 按钮
- 选择 "Visual Studio 16 2019" 和 "x64" 平台
- 如果提示找不到 Qt5 或 VTK，手动设置:
  - `Qt5_DIR`: `C:/Qt/5.15.2/msvc2019_64/lib/cmake/Qt5`
  - `VTK_DIR`: `C:/VTK/build/lib/cmake/vtk-9.3`

#### 步骤3: 生成
- 点击 "Generate" 按钮
- 点击 "Open Project" 打开 Visual Studio

#### 步骤4: 编译
- 在 Visual Studio 中选择 "Release" 配置
- 右键点击 "MedicalImageViewer" 项目，选择 "Set as StartUp Project"
- 按 F5 或点击 "Local Windows Debugger" 运行

## 验证环境的快速测试

创建一个简单的测试文件来验证 Qt 是否正确配置:

### test_qt.cpp
```cpp
#include <QApplication>
#include <QLabel>
#include <iostream>

int main(int argc, char *argv[]) {
    QApplication app(argc, argv);
    QLabel label("Qt 测试成功!");
    label.show();
    std::cout << "Qt 版本: " << QT_VERSION_STR << std::endl;
    return app.exec();
}
```

### CMakeLists.txt (测试用)
```cmake
cmake_minimum_required(VERSION 3.16)
project(TestQt)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)

find_package(Qt5 REQUIRED COMPONENTS Widgets)

add_executable(test_qt WIN32 test_qt.cpp)
target_link_libraries(test_qt PRIVATE Qt5::Widgets)
```

如果这个测试程序能够编译和运行，说明 Qt5 配置正确。

## 运行时依赖

程序运行时需要以下 DLL 文件:

### Qt5 DLLs (从 `C:\Qt\5.15.2\msvc2019_64\bin`):
- Qt5Core.dll
- Qt5Gui.dll
- Qt5Widgets.dll
- Qt5OpenGL.dll

### VTK DLLs (从 `C:\VTK\build\bin\Release`):
- 所有 `vtk*.dll` 文件

### 部署方法1: 复制 DLL 到程序目录
将所有需要的 DLL 文件复制到 `MedicalImageViewer.exe` 所在目录。

### 部署方法2: 使用 windeployqt (Qt 工具)
```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13\build\Release
C:\Qt\5.15.2\msvc2019_64\bin\windeployqt.exe MedicalImageViewer.exe
```

这会自动复制所有 Qt 依赖的 DLL 文件。

## 获取测试数据

### 方法1: 使用 Python 创建测试数据

安装 nibabel 库:
```powershell
pip install nibabel numpy
```

创建测试数据脚本 (`create_test_data.py`):
```python
import nibabel as nib
import numpy as np
import os

# 创建输出目录
os.makedirs('test_data', exist_ok=True)

# 创建一个简单的 3D 球体数据
data = np.zeros((100, 100, 100), dtype=np.int16)

# 创建多个球体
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

# 添加一些噪点
data = data + np.random.normal(0, 30, data.shape).astype(np.int16)

# 创建 NIfTI 图像 (使用标准的仿射矩阵)
affine = np.eye(4)
affine[0, 0] = 1.0  # x 方向体素大小
affine[1, 1] = 1.0  # y 方向体素大小
affine[2, 2] = 1.0  # z 方向体素大小

img = nib.Nifti1Image(data, affine)

# 保存为 .nii.gz 文件
output_path = 'test_data/test_image.nii.gz'
nib.save(img, output_path)

print(f"测试数据已创建: {output_path}")
print(f"图像尺寸: {data.shape}")
print(f"体素值范围: {data.min()} - {data.max()}")
```

运行脚本:
```powershell
python create_test_data.py
```

### 方法2: 下载公开数据集
- **TCIA (癌症影像档案)**: https://www.cancerimagingarchive.net/
- **OpenNeuro**: https://openneuro.org/
- **ABIDE 数据集**: http://fcon_1000.projects.nitrc.org/indi/abide/

## 完整的构建和运行流程 (示例)

假设你使用以下路径:
- Qt5: `C:\Qt\5.15.2\msvc2019_64`
- VTK (构建目录): `C:\VTK\build`
- 项目目录: `C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13`

### 步骤1: 打开 Visual Studio 命令提示符
开始菜单 -> Visual Studio 2019 -> x64 Native Tools Command Prompt for VS 2019

### 步骤2: 设置环境变量
```powershell
set Qt5_DIR=C:\Qt\5.15.2\msvc2019_64\lib\cmake\Qt5
set VTK_DIR=C:\VTK\build\lib\cmake\vtk-9.3
set PATH=C:\Qt\5.15.2\msvc2019_64\bin;C:\VTK\build\bin\Release;%PATH%
```

### 步骤3: 配置和构建
```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13
if exist build rmdir /s /q build
mkdir build
cd build
cmake .. -G "Visual Studio 16 2019" -A x64
cmake --build . --config Release
```

### 步骤4: 部署依赖
```powershell
cd Release
C:\Qt\5.15.2\msvc2019_64\bin\windeployqt.exe MedicalImageViewer.exe

# 复制 VTK DLLs (根据需要调整路径)
copy C:\VTK\build\bin\Release\*.dll .
```

### 步骤5: 运行程序
```powershell
.\MedicalImageViewer.exe
```

## 故障排除清单

如果仍然遇到问题，请检查以下各项:

### 1. 编译器一致性
- [ ] Qt5 使用的编译器与 Visual Studio 版本一致 (都是 MSVC 2019)
- [ ] VTK 使用的编译器与 Visual Studio 版本一致
- [ ] 所有组件都使用相同的架构 (都是 x64)

### 2. 构建配置一致性
- [ ] Qt5 是 Release 版本
- [ ] VTK 是 Release 版本
- [ ] 项目构建为 Release 版本

### 3. 路径配置
- [ ] Qt5_DIR 指向 `lib\cmake\Qt5` 目录
- [ ] VTK_DIR 指向 `lib\cmake\vtk-x.x` 目录
- [ ] PATH 包含 Qt5 和 VTK 的 bin 目录

### 4. VTK 配置
- [ ] VTK 编译时启用了 `VTK_GROUP_ENABLE_Qt`
- [ ] VTK 编译时启用了 `GUISupportQt` 和 `ViewsQt`
- [ ] VTK 使用相同的 Qt5 版本

### 5. CMake 输出检查
在 CMake 配置时，检查输出中是否有:
- `Qt5 found: 5.15.2` (或类似)
- `Qt5 Widgets include dirs: ...`
- `VTK found: 9.3.0` (或类似)
- `Configuration complete!`

如果看到任何 `NOTFOUND` 或错误信息，请先解决这些问题。

## 技术支持

如果按照以上步骤仍然无法解决问题，请提供以下信息:

1. **操作系统版本**: Windows 10/11, 版本号
2. **Visual Studio 版本**: 2019/2022, 具体版本号
3. **Qt5 版本**: 例如 5.15.2, 编译器版本 (msvc2019_64)
4. **VTK 版本**: 例如 9.3.0
5. **CMake 输出**: 完整的 cmake 配置输出
6. **编译错误**: 完整的错误信息

这些信息将帮助快速定位和解决问题。
