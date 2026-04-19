# 医学3D影像查看器 - 一键运行和打包脚本
# 适用于 Windows PowerShell

param(
    [switch]$Install,
    [switch]$Run,
    [switch]$Build,
    [switch]$All
)

$ErrorActionPreference = "Stop"

# 颜色输出
function Write-ColorOutput {
    param([string]$Message, [string]$Color = "White")
    Write-Host $Message -ForegroundColor $Color
}

function Write-Step { param([string]$Message) Write-ColorOutput "`n[STEP] $Message" "Cyan" }
function Write-Success { param([string]$Message) Write-ColorOutput "[SUCCESS] $Message" "Green" }
function Write-Info { param([string]$Message) Write-ColorOutput "[INFO] $Message" "Yellow" }
function Write-Error { param([string]$Message) Write-ColorOutput "[ERROR] $Message" "Red" }

# 获取脚本目录
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$MainScript = Join-Path $ScriptDir "main.py"
$Requirements = Join-Path $ScriptDir "requirements.txt"

# 显示帮助
if (-not $Install -and -not $Run -and -not $Build -and -not $All) {
    Write-ColorOutput "========================================" "Green"
    Write-ColorOutput "医学3D影像查看器 - Python版本" "Green"
    Write-ColorOutput "========================================" "Green"
    Write-Info ""
    Write-Info "用法:"
    Write-Info "  .\run_and_build.ps1 -Install    # 安装依赖"
    Write-Info "  .\run_and_build.ps1 -Run        # 运行程序"
    Write-Info "  .\run_and_build.ps1 -Build      # 打包成exe"
    Write-Info "  .\run_and_build.ps1 -All        # 安装依赖 -> 运行 -> 打包"
    Write-Info ""
    Write-ColorOutput "========================================" "Green"
    exit 0
}

# 安装依赖
function Install-Dependencies {
    Write-Step "安装依赖包..."
    
    if (-not (Test-Path $Requirements)) {
        Write-Error "找不到 requirements.txt: $Requirements"
        exit 1
    }
    
    # 检查Python
    try {
        $pythonVersion = python --version 2>&1
        Write-Success "Python: $pythonVersion"
    } catch {
        Write-Error "找不到 Python，请确保已安装并添加到 PATH"
        exit 1
    }
    
    # 检查pip
    try {
        $pipVersion = pip --version
        Write-Success "pip: $($pipVersion -split ' ')[1]"
    } catch {
        Write-Error "找不到 pip"
        exit 1
    }
    
    # 安装依赖
    Write-Info "正在安装依赖包，这可能需要几分钟..."
    
    try {
        pip install -r $Requirements
        Write-Success "依赖包安装完成"
    } catch {
        Write-Error "依赖包安装失败: $_"
        exit 1
    }
    
    # 验证安装
    Write-Info "验证安装..."
    
    $packages = @("PyQt6", "vtk", "nibabel", "numpy", "PyInstaller")
    $allOk = $true
    
    foreach ($pkg in $packages) {
        try {
            $result = pip show $pkg 2>&1
            if ($result -match "Version:") {
                $version = ($result | Select-String "Version:").Line -replace "Version: ", ""
                Write-Success "$pkg $version - OK"
            } else {
                Write-Error "$pkg - NOT FOUND"
                $allOk = $false
            }
        } catch {
            Write-Error "$pkg - 检查失败"
            $allOk = $false
        }
    }
    
    if (-not $allOk) {
        Write-Error "部分依赖包安装失败"
        exit 1
    }
}

# 运行程序
function Run-Program {
    Write-Step "运行程序..."
    
    if (-not (Test-Path $MainScript)) {
        Write-Error "找不到主程序: $MainScript"
        exit 1
    }
    
    Write-Info "启动医学3D影像查看器..."
    Write-Info "程序将在新窗口中打开"
    Write-Info ""
    Write-Info "使用说明:"
    Write-Info "  - 点击 '打开文件' 选择 .nii 或 .nii.gz 文件"
    Write-Info "  - 拖动鼠标: 旋转视角"
    Write-Info "  - 滚轮滚动: 缩放图像"
    Write-Info "  - 点击 '还原': 恢复初始视角"
    Write-Info ""
    
    try {
        python $MainScript
    } catch {
        Write-Error "程序运行出错: $_"
        exit 1
    }
}

# 打包成exe
function Build-Exe {
    Write-Step "打包成可执行文件..."
    
    if (-not (Test-Path $MainScript)) {
        Write-Error "找不到主程序: $MainScript"
        exit 1
    }
    
    $distDir = Join-Path $ScriptDir "dist"
    $buildDir = Join-Path $ScriptDir "build"
    $specFile = Join-Path $ScriptDir "main.spec"
    
    # 清理旧文件
    if (Test-Path $distDir) {
        Remove-Item -Path $distDir -Recurse -Force
        Write-Info "已清理旧的 dist 目录"
    }
    if (Test-Path $buildDir) {
        Remove-Item -Path $buildDir -Recurse -Force
        Write-Info "已清理旧的 build 目录"
    }
    if (Test-Path $specFile) {
        Remove-Item -Path $specFile -Force
    }
    
    Write-Info "正在打包，这可能需要几分钟..."
    
    try {
        # 使用 PyInstaller 打包
        # --onefile: 打包成单个exe
        # --windowed: 不显示控制台窗口
        # --name: 指定输出名称
        # --clean: 清理临时文件
        
        pyinstaller --onefile --windowed --clean --name "MedicalImageViewer" $MainScript
        
        Write-Success "打包完成"
        
        $exePath = Join-Path $distDir "MedicalImageViewer.exe"
        if (Test-Path $exePath) {
            $exeSize = (Get-Item $exePath).Length / 1MB
            Write-ColorOutput "`n========================================" "Green"
            Write-ColorOutput "打包成功!" "Green"
            Write-ColorOutput "========================================" "Green"
            Write-Success "可执行文件: $exePath"
            Write-Info "文件大小: $($exeSize.ToString('F2')) MB"
            Write-Info ""
            Write-ColorOutput "使用方法:" "Yellow"
            Write-Info "  1. 复制 MedicalImageViewer.exe 到任何位置"
            Write-Info "  2. 双击运行"
            Write-Info "  3. 无需安装 Python 或其他依赖"
            Write-ColorOutput "========================================" "Green"
        } else {
            Write-Error "打包完成但找不到 exe 文件"
            exit 1
        }
        
    } catch {
        Write-Error "打包失败: $_"
        exit 1
    }
}

# 主流程
Write-ColorOutput "========================================" "Green"
Write-ColorOutput "医学3D影像查看器 - Python版本" "Green"
Write-ColorOutput "========================================" "Green"

try {
    if ($Install -or $All) {
        Install-Dependencies
    }
    
    if ($Run -or $All) {
        Run-Program
    }
    
    if ($Build -or $All) {
        Build-Exe
    }
    
    Write-ColorOutput "`n========================================" "Green"
    Write-ColorOutput "任务完成!" "Green"
    Write-ColorOutput "========================================" "Green"
    
} catch {
    Write-Error "执行过程中出错: $_"
    exit 1
}
