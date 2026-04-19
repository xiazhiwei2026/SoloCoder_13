@echo off
chcp 65001 >nul
echo ========================================
echo   医学3D影像查看器 - 打包成exe
echo ========================================
echo.

echo [步骤1/2] 检查 PyInstaller...
pip show pyinstaller >nul 2>&1
if errorlevel 1 (
    echo [信息] 正在安装 PyInstaller...
    pip install pyinstaller
)
echo [OK] PyInstaller 已准备

echo.
echo [步骤2/2] 正在打包成 exe (这可能需要几分钟)...
echo.

pyinstaller --onefile --windowed --clean --name "MedicalImageViewer" main.py

echo.
echo ========================================
if exist "dist\MedicalImageViewer.exe" (
    echo   打包成功!
    echo.
    echo   可执行文件位置: dist\MedicalImageViewer.exe
    echo.
    echo   使用方法:
    echo   1. 复制 MedicalImageViewer.exe 到任何位置
    echo   2. 双击运行，无需安装 Python
) else (
    echo   打包失败，请检查错误信息
)
echo ========================================

pause
