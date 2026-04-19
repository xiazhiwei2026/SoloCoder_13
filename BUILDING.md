# 医学3D影像查看器 - 编译指南 (Qt6 + MinGW + VTK)

## 环境检测结果

根据您的系统检测：
- **Qt6 已安装**: `D:\QT\6.2.3\mingw_64`
- **编译器**: MinGW (已包含在Qt安装中)
- **VTK**: 未安装 (需要编译安装)

## 第一步：准备编译环境

### 1.1 确认MinGW编译器路径

您的MinGW编译器位于Qt安装目录中：
```
D:\QT\Tools\mingw900_64\bin
```

或者可能在：
```
D:\QT\mingw900_64\bin
```

请确认 `g++.exe` 存在于该目录中。

### 1.2 添加MinGW到系统PATH (可选但推荐)

将以下路径添加到系统环境变量PATH中：
```
D:\QT\Tools\mingw900_64\bin
D:\QT\6.2.3\mingw_64\bin
```

## 第二步：下载VTK源码

### 2.1 下载VTK

访问VTK官网下载页面：
https://vtk.org/download/

或者直接下载：
- **推荐版本**: VTK 9.2.6 或更高版本
- **下载地址**: https://www.vtk.org/files/release/9.2/VTK-9.2.6.zip

### 2.2 解压VTK源码

将下载的VTK源码解压到一个目录，例如：
```
D:\VTK\src          # 源码目录
D:\VTK\build        # 构建目录
D:\VTK\install      # 安装目录
```

## 第三步：使用CMake配置VTK

### 3.1 创建构建目录

```powershell
mkdir D:\VTK\build
mkdir D:\VTK\install
```

### 3.2 使用CMake GUI配置 (推荐)

1. 打开 **CMake GUI** (已包含在Qt安装中: `D:\QT\Tools\CMake_64\bin\cmake-gui.exe`)

2. 设置源码和构建目录：
   - **Where is the source code**: `D:/VTK/src`
   - **Where to build the binaries**: `D:/VTK/build`

3. 点击 **Configure** 按钮

4. 选择生成器：
   - 选择 **MinGW Makefiles**
   - 或者 **Ninja** (如果已安装)
   - 选择 "Specify native compilers"

5. 指定编译器路径：
   - **C compiler**: `D:/QT/Tools/mingw900_64/bin/gcc.exe`
   - **C++ compiler**: `D:/QT/Tools/mingw900_64/bin/g++.exe`
   - **Fortran**: 可选，留空即可

6. 点击 **Finish** 开始第一次配置

### 3.3 配置VTK选项

第一次配置完成后，需要设置以下关键选项：

#### 必需的配置项：

| 选项名 | 值 | 说明 |
|--------|-----|------|
| `CMAKE_BUILD_TYPE` | `Release` | 构建类型 |
| `CMAKE_INSTALL_PREFIX` | `D:/VTK/install` | 安装目录 |
| `BUILD_SHARED_LIBS` | `ON` | 构建共享库(DLL) |
| `VTK_GROUP_ENABLE_Qt` | `YES` | 启用Qt支持 |
| `VTK_USE_GUISupportQt` | `ON` | 启用Qt GUI支持 |
| `VTK_USE_ViewsQt` | `ON` | 启用Qt Views |
| `VTK_MODULE_ENABLE_VTK_GUISupportQt` | `YES` | 启用Qt GUI模块 |
| `VTK_MODULE_ENABLE_VTK_ViewsQt` | `YES` | 启用Qt Views模块 |
| `VTK_MODULE_ENABLE_VTK_RenderingOpenGL2` | `YES` | 启用OpenGL2渲染 |
| `VTK_MODULE_ENABLE_VTK_RenderingVolumeOpenGL2` | `YES` | 启用体渲染 |
| `VTK_MODULE_ENABLE_VTK_IOImage` | `YES` | 启用图像IO |
| `VTK_MODULE_ENABLE_VTK_ImagingCore` | `YES` | 启用图像处理 |

#### Qt6特定配置：

| 选项名 | 值 |
|--------|-----|
| `VTK_QT_VERSION` | `6` |
| `Qt6_DIR` | `D:/QT/6.2.3/mingw_64/lib/cmake/Qt6` |

#### 推荐启用的模块：

```
VTK_MODULE_ENABLE_VTK_CommonCore = YES
VTK_MODULE_ENABLE_VTK_CommonDataModel = YES
VTK_MODULE_ENABLE_VTK_CommonExecutionModel = YES
VTK_MODULE_ENABLE_VTK_FiltersGeneral = YES
VTK_MODULE_ENABLE_VTK_IOImage = YES
VTK_MODULE_ENABLE_VTK_ImagingCore = YES
VTK_MODULE_ENABLE_VTK_InteractionStyle = YES
VTK_MODULE_ENABLE_VTK_RenderingCore = YES
VTK_MODULE_ENABLE_VTK_RenderingOpenGL2 = YES
VTK_MODULE_ENABLE_VTK_RenderingFreeType = YES
VTK_MODULE_ENABLE_VTK_RenderingVolume = YES
VTK_MODULE_ENABLE_VTK_RenderingVolumeOpenGL2 = YES
VTK_MODULE_ENABLE_VTK_GUISupportQt = YES
VTK_MODULE_ENABLE_VTK_ViewsQt = YES
```

### 3.4 再次配置和生成

1. 设置完所有选项后，点击 **Configure** 按钮
2. 如果没有红色错误，点击 **Generate** 按钮
3. 如果有红色错误，检查并修复后再次点击 **Configure**

### 常见配置问题解决：

#### 问题1: 找不到Qt6
确保正确设置：
```
Qt6_DIR = D:/QT/6.2.3/mingw_64/lib/cmake/Qt6
```

#### 问题2: 找不到OpenGL
确保系统已安装OpenGL驱动。通常Windows系统已自带。

#### 问题3: 编译器不兼容
确保使用的是MinGW编译器，而不是MSVC。

## 第四步：编译VTK

### 4.1 使用命令行编译

打开PowerShell或命令提示符，进入构建目录：

```powershell
cd D:\VTK\build
```

如果使用 **MinGW Makefiles**：
```powershell
mingw32-make -j8
```

如果使用 **Ninja**：
```powershell
ninja
```

> `-j8` 表示使用8个线程并行编译，可以根据CPU核心数调整

### 4.2 安装VTK

编译完成后，安装到指定目录：

```powershell
mingw32-make install
# 或
ninja install
```

这将把VTK安装到 `D:\VTK\install` 目录。

### 4.3 设置VTK环境变量

编译安装完成后，设置以下环境变量：

**用户变量：**
```
VTK_DIR = D:\VTK\install\lib\cmake\vtk-9.2
```

**系统PATH：**
```
D:\VTK\install\bin
```

## 第五步：编译医学影像查看器

### 5.1 创建构建目录

```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13
mkdir build
cd build
```

### 5.2 配置项目

#### 使用命令行配置：

```powershell
cmake .. -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Release
```

或者显式指定路径：

```powershell
cmake .. -G "MinGW Makefiles" `
    -DCMAKE_BUILD_TYPE=Release `
    -DQt6_DIR="D:/QT/6.2.3/mingw_64/lib/cmake/Qt6" `
    -DVTK_DIR="D:/VTK/install/lib/cmake/vtk-9.2"
```

#### 配置成功的输出示例：

```
-- ========================================
-- MedicalImageViewer Configuration
-- ========================================
-- Build type: Release
-- Generator: MinGW Makefiles
-- Qt6 found: 6.2.3
-- Qt6 prefix: D:/QT/6.2.3/mingw_64
-- VTK found: 9.2.6
-- VTK include dirs: D:/VTK/install/include/vtk-9.2
-- ========================================
-- Configuration Complete!
-- ========================================
```

### 5.3 编译项目

```powershell
mingw32-make -j8
# 或
ninja
```

### 5.4 查找编译结果

编译成功后，可执行文件位于：
```
build\MedicalImageViewer.exe
```

## 第六步：运行程序

### 6.1 复制依赖DLL

运行程序前，需要将以下DLL复制到程序目录：

#### Qt6 DLLs (从 `D:\QT\6.2.3\mingw_64\bin`):
```
Qt6Core.dll
Qt6Gui.dll
Qt6Widgets.dll
Qt6OpenGL.dll
Qt6OpenGLWidgets.dll
libgcc_s_seh-1.dll
libstdc++-6.dll
libwinpthread-1.dll
```

#### VTK DLLs (从 `D:\VTK\install\bin`):
```
所有 vtk*.dll 文件
```

### 6.2 或者使用 windeployqt (推荐)

Qt提供了自动部署工具：

```powershell
cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13\build

# 使用windeployqt自动复制Qt依赖
D:\QT\6.2.3\mingw_64\bin\windeployqt.exe MedicalImageViewer.exe

# 手动复制VTK DLL
copy D:\VTK\install\bin\*.dll .
```

### 6.3 运行程序

```powershell
.\MedicalImageViewer.exe
```

## 快速构建脚本

您可以创建以下PowerShell脚本自动构建：

### build_project.ps1

```powershell
# 设置环境变量
$env:Path = "D:\QT\Tools\mingw900_64\bin;D:\QT\6.2.3\mingw_64\bin;D:\VTK\install\bin;" + $env:Path
$env:Qt6_DIR = "D:\QT\6.2.3\mingw_64\lib\cmake\Qt6"
$env:VTK_DIR = "D:\VTK\install\lib\cmake\vtk-9.2"

# 项目目录
$projectDir = "C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13"
$buildDir = Join-Path $projectDir "build"

# 创建构建目录
if (-not (Test-Path $buildDir)) {
    New-Item -ItemType Directory -Path $buildDir | Out-Null
}

# 进入构建目录
Set-Location $buildDir

# 配置
Write-Host "Configuring project..." -ForegroundColor Green
cmake .. -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Release

if ($LASTEXITCODE -ne 0) {
    Write-Host "Configuration failed!" -ForegroundColor Red
    exit 1
}

# 编译
Write-Host "Building project..." -ForegroundColor Green
mingw32-make -j8

if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed!" -ForegroundColor Red
    exit 1
}

Write-Host "Build successful!" -ForegroundColor Green
Write-Host "Executable: $buildDir\MedicalImageViewer.exe" -ForegroundColor Cyan
```

## 故障排除

### 问题1: CMake找不到Qt6

**症状：**
```
CMake Error at CMakeLists.txt:25 (find_package):
  By not providing "FindQt6.cmake" in CMAKE_MODULE_PATH this project has
  asked CMake to find a package configuration file provided by "Qt6", but
  CMake did not find one.
```

**解决方案：**
1. 确保Qt6已正确安装
2. 显式指定Qt6_DIR：
```powershell
cmake .. -DQt6_DIR="D:/QT/6.2.3/mingw_64/lib/cmake/Qt6"
```

### 问题2: CMake找不到VTK

**症状：**
```
CMake Error at CMakeLists.txt:57 (find_package):
  By not providing "FindVTK.cmake" in CMAKE_MODULE_PATH this project has
  asked CMake to find a package configuration file provided by "VTK", but
  CMake did not find one.
```

**解决方案：**
1. 确保VTK已编译安装
2. 设置VTK_DIR环境变量或显式指定：
```powershell
cmake .. -DVTK_DIR="D:/VTK/install/lib/cmake/vtk-9.2"
```

### 问题3: 编译错误 - undefined reference to vtk...

**原因：** VTK库未正确链接或版本不匹配。

**解决方案：**
1. 确保VTK和项目使用相同的编译器 (都是MinGW)
2. 确保VTK和项目使用相同的构建类型 (都是Release)
3. 确保VTK编译时启用了Qt支持

### 问题4: 运行时缺少DLL

**症状：** 程序启动时提示缺少DLL文件。

**解决方案：**
1. 使用windeployqt工具：
```powershell
windeployqt.exe MedicalImageViewer.exe
```

2. 手动复制所有需要的DLL到程序目录

### 问题5: VTK编译时找不到Qt6

**解决方案：**
在CMake配置VTK时，确保正确设置：
```
VTK_QT_VERSION = 6
Qt6_DIR = D:/QT/6.2.3/mingw_64/lib/cmake/Qt6
VTK_GROUP_ENABLE_Qt = YES
```

## 验证安装清单

### 编译前检查：
- [ ] Qt6 6.2.3 已安装在 `D:\QT\6.2.3\mingw_64`
- [ ] MinGW编译器可执行 (g++.exe存在)
- [ ] VTK源码已下载并解压
- [ ] CMake 3.16+ 已安装

### VTK编译检查：
- [ ] CMake配置无红色错误
- [ ] `VTK_GROUP_ENABLE_Qt` = YES
- [ ] `Qt6_DIR` 正确设置
- [ ] 编译成功 (无错误)
- [ ] 安装成功 (D:\VTK\install 目录存在)

### 项目编译检查：
- [ ] CMake能找到Qt6
- [ ] CMake能找到VTK
- [ ] 编译成功
- [ ] 可执行文件生成

### 运行检查：
- [ ] 所有DLL已复制
- [ ] 程序能正常启动
- [ ] 能打开NIfTI文件
- [ ] 3D渲染正常显示
- [ ] 鼠标交互正常 (旋转、缩放)
- [ ] 还原按钮功能正常

## 替代方案：使用预编译的VTK

如果编译VTK遇到困难，可以尝试：

### 方案1: 使用conda安装VTK (Python)

```powershell
conda install -c conda-forge vtk
```

但这是Python版本，不适合C++项目。

### 方案2: 下载预编译的VTK

有些第三方提供预编译的VTK二进制包，但需要确保：
- 使用相同的编译器 (MinGW)
- 使用相同的Qt版本
- 启用了Qt支持

**注意：** 预编译包通常使用MSVC编译器，与您的MinGW环境不兼容。建议自己编译。

## 技术支持

如果遇到问题，请提供以下信息：

1. **Qt版本**: 6.2.3 (已知)
2. **编译器**: MinGW (已知)
3. **VTK版本**: ?
4. **CMake输出**: 完整的配置输出
5. **编译错误**: 完整的错误信息

这些信息将帮助快速定位和解决问题。
