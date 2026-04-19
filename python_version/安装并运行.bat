@echo off
chcp 65001 >nul
echo ========================================
echo   医学3D影像查看器 - Python版本
echo ========================================
echo.

echo [步骤1/3] 检查Python环境...
python --version >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到 Python，请先安装 Python 3.8+
    echo 下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)
echo [OK] Python 已安装

echo.
echo [步骤2/3] 安装依赖包...
pip install -r requirements.txt
if errorlevel 1 (
    echo [错误] 依赖包安装失败
    pause
    exit /b 1
)
echo [OK] 依赖包安装完成

echo.
echo [步骤3/3] 启动程序...
echo.
echo 使用说明:
echo   - 点击 "打开文件" 选择 .nii 或 .nii.gz 文件
echo   - 拖动鼠标: 旋转视角
echo   - 滚轮滚动: 缩放图像
echo   - 点击 "还原": 恢复初始视角
echo.

python main.py

pause
