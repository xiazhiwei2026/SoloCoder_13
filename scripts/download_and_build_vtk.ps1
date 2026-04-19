# VTK 下载和编译自动化脚本
# 适用于 Qt6 + MinGW 环境

param(
    [string]$VTKVersion = "9.2.6",
    [string]$InstallPrefix = "D:\VTK\install",
    [string]$BuildType = "Release",
    [int]$ParallelJobs = 8
)

$ErrorActionPreference = "Stop"

# 颜色输出函数
function Write-ColorOutput {
    param([string]$Message, [string]$Color = "White")
    Write-Host $Message -ForegroundColor $Color
}

function Write-Step { param([string]$Message) Write-ColorOutput "`n[STEP] $Message" "Cyan" }
function Write-Success { param([string]$Message) Write-ColorOutput "[SUCCESS] $Message" "Green" }
function Write-Info { param([string]$Message) Write-ColorOutput "[INFO] $Message" "Yellow" }
function Write-Error { param([string]$Message) Write-ColorOutput "[ERROR] $Message" "Red" }

# 开始
Write-ColorOutput "========================================" "Green"
Write-ColorOutput "VTK Download and Build Script" "Green"
Write-ColorOutput "========================================" "Green"
Write-Info "VTK Version: $VTKVersion"
Write-Info "Install Prefix: $InstallPrefix"
Write-Info "Build Type: $BuildType"
Write-Info "Parallel Jobs: $ParallelJobs"

# 检查环境
Write-Step "Checking environment..."

# 检查Qt6
$Qt6Dir = "D:\QT\6.2.3\mingw_64\lib\cmake\Qt6"
if (-not (Test-Path $Qt6Dir)) {
    Write-Error "Qt6 not found at: $Qt6Dir"
    Write-Info "Please make sure Qt6 is installed at D:\QT\6.2.3\mingw_64"
    exit 1
}
Write-Success "Qt6 found at: $Qt6Dir"

# 检查MinGW编译器
$MingwBin = "D:\QT\Tools\mingw900_64\bin"
if (-not (Test-Path $MingwBin)) {
    $MingwBin = "D:\QT\mingw900_64\bin"
    if (-not (Test-Path $MingwBin)) {
        Write-Error "MinGW compiler not found"
        Write-Info "Please make sure MinGW is installed with Qt"
        exit 1
    }
}
Write-Success "MinGW found at: $MingwBin"

# 检查CMake
try {
    $cmakeVersion = cmake --version
    Write-Success "CMake found"
} catch {
    Write-Error "CMake not found"
    exit 1
}

# 添加MinGW到PATH
$env:Path = "$MingwBin;$env:Path"
Write-Info "Added MinGW to PATH"

# 创建目录
Write-Step "Creating directories..."

$VTKSourceDir = "D:\VTK\src"
$VTKBuildDir = "D:\VTK\build"
$VTKInstallDir = $InstallPrefix
$VTKZipPath = "D:\VTK\VTK-$VTKVersion.zip"

# 创建VTK根目录
if (-not (Test-Path "D:\VTK")) {
    New-Item -ItemType Directory -Path "D:\VTK" | Out-Null
}

# 下载VTK
Write-Step "Downloading VTK $VTKVersion..."

$VTKDownloadUrl = "https://www.vtk.org/files/release/9.2/VTK-$VTKVersion.zip"

if (-not (Test-Path $VTKZipPath)) {
    Write-Info "Downloading from: $VTKDownloadUrl"
    Write-Info "This may take a while depending on your internet speed..."
    
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $VTKDownloadUrl -OutFile $VTKZipPath -UseBasicParsing
        Write-Success "Download completed: $VTKZipPath"
    } catch {
        Write-Error "Download failed: $_"
        Write-Info "Please manually download VTK from:"
        Write-Info "  $VTKDownloadUrl"
        Write-Info "And save to: $VTKZipPath"
        exit 1
    }
} else {
    Write-Success "VTK zip already exists: $VTKZipPath"
}

# 解压VTK
Write-Step "Extracting VTK source..."

if (-not (Test-Path $VTKSourceDir)) {
    Write-Info "Extracting to: $VTKSourceDir"
    
    try {
        Expand-Archive -Path $VTKZipPath -DestinationPath "D:\VTK" -Force
        
        # 重命名目录（VTK解压后通常是 VTK-9.2.6）
        $extractedDir = Get-ChildItem -Path "D:\VTK" -Directory | Where-Object { $_.Name -like "VTK-*" } | Select-Object -First 1
        if ($extractedDir -and ($extractedDir.FullName -ne $VTKSourceDir)) {
            Rename-Item -Path $extractedDir.FullName -NewName "src" -Force
        }
        
        Write-Success "Extraction completed"
    } catch {
        Write-Error "Extraction failed: $_"
        exit 1
    }
} else {
    Write-Success "VTK source already exists at: $VTKSourceDir"
}

# 创建构建目录
if (-not (Test-Path $VTKBuildDir)) {
    New-Item -ItemType Directory -Path $VTKBuildDir | Out-Null
}

# 配置VTK
Write-Step "Configuring VTK with CMake..."

Set-Location $VTKBuildDir

$cmakeArgs = @(
    "-G", "MinGW Makefiles",
    "-DCMAKE_BUILD_TYPE=$BuildType",
    "-DCMAKE_INSTALL_PREFIX=$VTKInstallDir",
    "-DBUILD_SHARED_LIBS=ON",
    "-DVTK_GROUP_ENABLE_Qt=YES",
    "-DVTK_QT_VERSION=6",
    "-DQt6_DIR=$Qt6Dir",
    "-DVTK_USE_GUISupportQt=ON",
    "-DVTK_USE_ViewsQt=ON",
    "-DVTK_MODULE_ENABLE_VTK_GUISupportQt=YES",
    "-DVTK_MODULE_ENABLE_VTK_ViewsQt=YES",
    "-DVTK_MODULE_ENABLE_VTK_CommonCore=YES",
    "-DVTK_MODULE_ENABLE_VTK_CommonDataModel=YES",
    "-DVTK_MODULE_ENABLE_VTK_CommonExecutionModel=YES",
    "-DVTK_MODULE_ENABLE_VTK_FiltersGeneral=YES",
    "-DVTK_MODULE_ENABLE_VTK_IOImage=YES",
    "-DVTK_MODULE_ENABLE_VTK_ImagingCore=YES",
    "-DVTK_MODULE_ENABLE_VTK_InteractionStyle=YES",
    "-DVTK_MODULE_ENABLE_VTK_RenderingCore=YES",
    "-DVTK_MODULE_ENABLE_VTK_RenderingOpenGL2=YES",
    "-DVTK_MODULE_ENABLE_VTK_RenderingFreeType=YES",
    "-DVTK_MODULE_ENABLE_VTK_RenderingVolume=YES",
    "-DVTK_MODULE_ENABLE_VTK_RenderingVolumeOpenGL2=YES",
    $VTKSourceDir
)

Write-Info "CMake arguments:"
foreach ($arg in $cmakeArgs) {
    Write-Info "  $arg"
}

try {
    & cmake $cmakeArgs
    if ($LASTEXITCODE -ne 0) {
        throw "CMake configuration failed"
    }
    Write-Success "CMake configuration completed successfully"
} catch {
    Write-Error "CMake configuration failed: $_"
    Write-Info "Please check the error messages above"
    exit 1
}

# 编译VTK
Write-Step "Building VTK (this may take 30+ minutes)..."
Write-Info "Using $ParallelJobs parallel jobs"
Write-Info "You can monitor the progress in this window"
Write-Info "Do not close this window during compilation!"

try {
    & mingw32-make -j$ParallelJobs
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed"
    }
    Write-Success "VTK build completed successfully"
} catch {
    Write-Error "VTK build failed: $_"
    Write-Info "Please check the error messages above"
    exit 1
}

# 安装VTK
Write-Step "Installing VTK..."

try {
    & mingw32-make install
    if ($LASTEXITCODE -ne 0) {
        throw "Install failed"
    }
    Write-Success "VTK installation completed successfully"
} catch {
    Write-Error "VTK installation failed: $_"
    exit 1
}

# 设置环境变量
Write-Step "Setting environment variables..."

$VTKCmakeDir = Get-ChildItem -Path "$VTKInstallDir\lib\cmake" -Directory | Where-Object { $_.Name -like "vtk-*" } | Select-Object -First 1
if ($VTKCmakeDir) {
    $VTKDirValue = $VTKCmakeDir.FullName
    Write-Info "VTK_DIR: $VTKDirValue"
    
    # 设置用户环境变量
    try {
        [Environment]::SetEnvironmentVariable("VTK_DIR", $VTKDirValue, "User")
        Write-Success "Set VTK_DIR user environment variable"
    } catch {
        Write-Info "Could not set environment variable (may need admin privileges)"
    }
}

# 添加VTK bin到PATH
$VTKBinDir = "$VTKInstallDir\bin"
if (Test-Path $VTKBinDir) {
    try {
        $currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
        if ($currentPath -notlike "*$VTKBinDir*") {
            [Environment]::SetEnvironmentVariable("Path", "$VTKBinDir;$currentPath", "User")
            Write-Success "Added VTK bin to PATH"
        }
    } catch {
        Write-Info "Could not update PATH"
    }
}

# 完成
Write-ColorOutput "`n========================================" "Green"
Write-ColorOutput "VTK Build and Installation Complete!" "Green"
Write-ColorOutput "========================================" "Green"
Write-Success "VTK Version: $VTKVersion"
Write-Success "Installed at: $VTKInstallDir"
Write-Info "VTK_DIR: $VTKDirValue"
Write-Info ""
Write-ColorOutput "Next steps:" "Yellow"
Write-Info "1. Close and reopen your PowerShell/Command Prompt"
Write-Info "2. Run the project build script: build_project.ps1"
Write-Info ""
Write-ColorOutput "Or manually build:" "Yellow"
Write-Info "  cd C:\Users\DELL\Downloads\SoloCoder0to1\SoloCoder_13"
Write-Info "  mkdir build"
Write-Info "  cd build"
Write-Info "  cmake .. -G 'MinGW Makefiles' -DCMAKE_BUILD_TYPE=Release"
Write-Info "  mingw32-make -j$ParallelJobs"
Write-ColorOutput "========================================" "Green"
