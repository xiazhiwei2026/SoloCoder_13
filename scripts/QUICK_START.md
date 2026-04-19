# 快速开始指南

## 重要说明

**由于 VTK 库较大且编译时间长，请按照以下步骤操作。**

## 第一步：下载并编译 VTK

### 方法 A：使用自动化脚本（推荐）

1. **以管理员身份打开 PowerShell**

2. **设置执行策略（如果需要）**：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

3. **运行 VTK 下载和编译脚本**：
```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13
.\scripts\download_and_build_vtk.ps1
```

**这个脚本会：**
- 下载 VTK 9.2.6 源码（约 100MB）
- 解压源码
- 使用 CMake 配置（启用 Qt6 支持）
- 编译 VTK（需要 30-60 分钟）
- 安装 VTK 到 `D:\VTK\install`

### 方法 B：手动操作

如果自动化脚本遇到问题，可以手动执行：

#### 1. 下载 VTK
```
下载地址：https://www.vtk.org/files/release/9.2/VTK-9.2.6.zip
解压到：D:\VTK\src
```

#### 2. 创建目录
```powershell
mkdir D:\VTK\build
mkdir D:\VTK\install
```

#### 3. 使用 CMake GUI 配置
1. 打开 `D:\QT\Tools\CMake_64\bin\cmake-gui.exe`
2. 设置：
   - **Where is the source code**: `D:/VTK/src`
   - **Where to build the binaries**: `D:/VTK/build`
3. 点击 **Configure**
4. 选择 **MinGW Makefiles**
5. 指定编译器：
   - **C**: `D:/QT/Tools/mingw900_64/bin/gcc.exe`
   - **C++**: `D:/QT/Tools/mingw900_64/bin/g++.exe`
6. 点击 **Finish**

#### 4. 设置关键选项
配置完成后，搜索并设置：
```
CMAKE_BUILD_TYPE = Release
CMAKE_INSTALL_PREFIX = D:/VTK/install
BUILD_SHARED_LIBS = ON
VTK_GROUP_ENABLE_Qt = YES
VTK_QT_VERSION = 6
Qt6_DIR = D:/QT/6.2.3/mingw_64/lib/cmake/Qt6
```

#### 5. 再次配置和生成
- 点击 **Configure**（直到没有红色错误）
- 点击 **Generate**

#### 6. 编译和安装
```powershell
cd D:\VTK\build
mingw32-make -j8
mingw32-make install
```

## 第二步：编译项目

VTK 编译完成后，编译医学影像查看器：

### 方法 A：使用自动化脚本
```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13
.\scripts\build_project.ps1 -Deploy
```

### 方法 B：手动编译
```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13
mkdir build
cd build
cmake .. -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Release
mingw32-make -j8
```

## 第三步：运行程序

### 如果使用了 -Deploy 参数
直接运行：
```
C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13\build\MedicalImageViewer.exe
```

### 如果没有 -Deploy 参数
需要手动复制 DLL 文件：

#### 1. Qt6 DLLs（从 `D:\QT\6.2.3\mingw_64\bin`）：
```
Qt6Core.dll
Qt6Gui.dll
Qt6Widgets.dll
Qt6OpenGL.dll
Qt6OpenGLWidgets.dll
```

#### 2. VTK DLLs（从 `D:\VTK\install\bin`）：
```
所有 vtk*.dll 文件
```

#### 3. MinGW DLLs（从 `D:\QT\Tools\mingw900_64\bin`）：
```
libgcc_s_seh-1.dll
libstdc++-6.dll
libwinpthread-1.dll
```

将所有这些 DLL 复制到 `MedicalImageViewer.exe` 所在目录。

## 预计时间

| 步骤 | 时间 |
|------|------|
| 下载 VTK | 2-10 分钟（取决于网速） |
| 配置 CMake | 2-5 分钟 |
| 编译 VTK | **30-60 分钟** |
| 编译项目 | 1-3 分钟 |

**总时间：约 40-75 分钟**

## 常见问题

### Q1: PowerShell 脚本无法运行
**解决方法**：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Q2: 找不到 Qt6
**解决方法**：
确保 Qt6 安装在 `D:\QT\6.2.3\mingw_64`

### Q3: 找不到 MinGW
**解决方法**：
确保 MinGW 在 `D:\QT\Tools\mingw900_64\bin`

### Q4: CMake 配置失败
**解决方法**：
1. 检查所有路径是否正确
2. 确保使用的是 MinGW 编译器（不是 MSVC）
3. 确保 Qt6_DIR 设置正确

### Q5: 编译失败
**解决方法**：
1. 检查是否有足够的磁盘空间
2. 检查内存是否足够（建议 8GB+）
3. 尝试减少并行编译数：
   ```powershell
   mingw32-make -j4
   ```

### Q6: 程序启动时缺少 DLL
**解决方法**：
1. 使用 `-Deploy` 参数重新编译
2. 或者手动复制所有需要的 DLL

## 测试数据

编译成功后，可以使用 Python 创建测试数据：

```powershell
pip install nibabel numpy
```

然后创建 `create_test_data.py`：
```python
import nibabel as nib
import numpy as np

data = np.zeros((100, 100, 100), dtype=np.int16)
x, y, z = np.ogrid[-50:50, -50:50, -50:50]

mask1 = x**2 + y**2 + z**2 <= 30**2
data[mask1] = 500

mask2 = x**2 + (y-20)**2 + z**2 <= 15**2
data[mask2] = 1000

img = nib.Nifti1Image(data, np.eye(4))
nib.save(img, 'test_image.nii.gz')
print("测试数据已创建: test_image.nii.gz")
```

运行：
```powershell
python create_test_data.py
```

## 技术支持

如果遇到问题，请提供：
1. **错误信息截图**
2. **CMake 配置输出**
3. **系统环境**（Windows 版本）
4. **Qt 版本**（已知 6.2.3）

## 替代方案：使用 Python 版本

如果 C++ 版本编译遇到太多问题，可以考虑使用 Python 版本，只需：

```powershell
pip install PyQt6 vtk nibabel
```

然后使用 Python 编写代码（更简单，无需编译）。

如需 Python 版本，请告诉我！
