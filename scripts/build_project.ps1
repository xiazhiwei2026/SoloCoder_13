# 医学影像查看器项目编译脚本
# 适用于 Qt6 + MinGW + VTK 环境

param(
    [string]$BuildType = "Release",
    [int]$ParallelJobs = 8,
    [switch]$Clean,
    [switch]$Deploy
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
Write-ColorOutput "Medical Image Viewer Build Script" "Green"
Write-ColorOutput "========================================" "Green"

# 获取项目根目录
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptDir
$BuildDir = Join-Path $ProjectRoot "build"

Write-Info "Project Root: $ProjectRoot"
Write-Info "Build Directory: $BuildDir"
Write-Info "Build Type: $BuildType"

# 检查环境
Write-Step "Checking environment..."

# 检查Qt6
$Qt6Dir = "D:\QT\6.2.3\mingw_64\lib\cmake\Qt6"
if (-not (Test-Path $Qt6Dir)) {
    Write-Error "Qt6 not found at: $Qt6Dir"
    exit 1
}
Write-Success "Qt6 found"

# 检查MinGW
$MingwBin = "D:\QT\Tools\mingw900_64\bin"
if (-not (Test-Path $MingwBin)) {
    $MingwBin = "D:\QT\mingw900_64\bin"
    if (-not (Test-Path $MingwBin)) {
        Write-Error "MinGW not found"
        exit 1
    }
}
Write-Success "MinGW found"

# 添加到PATH
$env:Path = "$MingwBin;D:\QT\6.2.3\mingw_64\bin;$env:Path"

# 检查VTK
$VTKInstallDir = "D:\VTK\install"
$VTKCmakeDir = $null

if (Test-Path $VTKInstallDir) {
    $VTKCmakeDir = Get-ChildItem -Path "$VTKInstallDir\lib\cmake" -Directory -ErrorAction SilentlyContinue | 
        Where-Object { $_.Name -like "vtk-*" } | 
        Select-Object -First 1
    
    if ($VTKCmakeDir) {
        $env:VTK_DIR = $VTKCmakeDir.FullName
        Write-Success "VTK found at: $($VTKCmakeDir.FullName)"
    }
}

if (-not $VTKCmakeDir) {
    # 尝试从环境变量获取
    if ($env:VTK_DIR -and (Test-Path $env:VTK_DIR)) {
        Write-Success "VTK found from environment: $env:VTK_DIR"
    } else {
        Write-Error "VTK not found!"
        Write-Info "Please run download_and_build_vtk.ps1 first"
        Write-Info "Or install VTK to D:\VTK\install"
        exit 1
    }
}

# 清理构建目录
if ($Clean -and (Test-Path $BuildDir)) {
    Write-Step "Cleaning build directory..."
    Remove-Item -Path $BuildDir -Recurse -Force
    Write-Success "Build directory cleaned"
}

# 创建构建目录
if (-not (Test-Path $BuildDir)) {
    New-Item -ItemType Directory -Path $BuildDir | Out-Null
}

# 配置项目
Write-Step "Configuring project with CMake..."

Set-Location $BuildDir

$cmakeArgs = @(
    "-G", "MinGW Makefiles",
    "-DCMAKE_BUILD_TYPE=$BuildType",
    "-DQt6_DIR=$Qt6Dir",
    $ProjectRoot
)

try {
    & cmake $cmakeArgs
    if ($LASTEXITCODE -ne 0) {
        throw "CMake configuration failed"
    }
    Write-Success "CMake configuration completed"
} catch {
    Write-Error "CMake configuration failed: $_"
    exit 1
}

# 编译项目
Write-Step "Building project..."
Write-Info "Using $ParallelJobs parallel jobs"

try {
    & mingw32-make -j$ParallelJobs
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed"
    }
    Write-Success "Build completed successfully"
} catch {
    Write-Error "Build failed: $_"
    exit 1
}

# 查找可执行文件
$ExePath = Join-Path $BuildDir "MedicalImageViewer.exe"
if (-not (Test-Path $ExePath)) {
    $ExePath = Join-Path $BuildDir "bin\MedicalImageViewer.exe"
}

if (Test-Path $ExePath) {
    Write-Success "Executable created: $ExePath"
} else {
    Write-Error "Executable not found!"
    exit 1
}

# 部署依赖
if ($Deploy) {
    Write-Step "Deploying dependencies..."
    
    $DeployDir = Split-Path -Parent $ExePath
    Set-Location $DeployDir
    
    # 使用windeployqt部署Qt依赖
    $windeployqt = "D:\QT\6.2.3\mingw_64\bin\windeployqt.exe"
    if (Test-Path $windeployqt) {
        Write-Info "Running windeployqt..."
        & $windeployqt $ExePath
        Write-Success "Qt dependencies deployed"
    }
    
    # 复制VTK DLL
    $VTKBinDir = Join-Path $VTKInstallDir "bin"
    if (Test-Path $VTKBinDir) {
        Write-Info "Copying VTK DLLs..."
        $vtkDlls = Get-ChildItem -Path $VTKBinDir -Filter "*.dll"
        foreach ($dll in $vtkDlls) {
            Copy-Item -Path $dll.FullName -Destination $DeployDir -Force
        }
        Write-Success "VTK DLLs copied: $($vtkDlls.Count) files"
    }
    
    # 复制MinGW运行时
    $MingwDlls = @(
        "libgcc_s_seh-1.dll",
        "libstdc++-6.dll",
        "libwinpthread-1.dll"
    )
    
    foreach ($dll in $MingwDlls) {
        $dllPath = Join-Path $MingwBin $dll
        if (Test-Path $dllPath) {
            Copy-Item -Path $dllPath -Destination $DeployDir -Force
            Write-Info "Copied: $dll"
        }
    }
}

# 完成
Write-ColorOutput "`n========================================" "Green"
Write-ColorOutput "Build Complete!" "Green"
Write-ColorOutput "========================================" "Green"
Write-Success "Executable: $ExePath"
Write-Info ""
Write-ColorOutput "To run the program:" "Yellow"

if ($Deploy) {
    Write-Info "  1. Go to: $DeployDir"
    Write-Info "  2. Double-click: MedicalImageViewer.exe"
} else {
    Write-Info "  Option 1: Run with deployment:"
    Write-Info "    .\scripts\build_project.ps1 -Deploy"
    Write-Info ""
    Write-Info "  Option 2: Manually copy DLLs and run"
    Write-Info "    Required DLLs from Qt6: Qt6Core.dll, Qt6Gui.dll, Qt6Widgets.dll, Qt6OpenGL.dll, Qt6OpenGLWidgets.dll"
    Write-Info "    Required DLLs from VTK: All vtk*.dll files"
    Write-Info "    Required DLLs from MinGW: libgcc_s_seh-1.dll, libstdc++-6.dll, libwinpthread-1.dll"
}

Write-ColorOutput "========================================" "Green"
