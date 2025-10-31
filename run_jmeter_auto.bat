@echo off
chcp 936 >nul
setlocal enabledelayedexpansion
title JMeter 自动运行

echo ==========================================
echo 检测 JMeter 测试脚本 (.jmx) ...
echo ==========================================

:: === 自动检测 JMeter 安装路径 ===
for /f "delims=" %%i in ('where jmeter 2^>nul') do set "JMETER_PATH=%%i"
if not defined JMETER_PATH (
    echo 未检测到 JMeter，请检查是否已添加到系统 PATH 或手动设置 JMETER_PATH。
    pause
    exit /b 1
) else (
    echo 检测到 JMeter 路径：%JMETER_PATH%
)


:: === 设置工作目录为脚本所在位置 ===
set "WORK_DIR=%~dp0"
cd /d "%WORK_DIR%"

:: === 列出当前目录下所有 jmx 脚本 ===
set /a idx=0
for %%F in (*.jmx) do (
  set /a idx+=1
  set "JMX[!idx!]=%%~fF"
  echo [!idx!] %%~nxF
)

if %idx%==0 (
  echo 未发现 .jmx 文件，请将测试脚本放到当前目录。
  pause
  exit /b
)

echo.
set /p choice=请输入要运行的编号 (1-%idx%) [回车=执行最新]:
if "%choice%"=="" set choice=%idx%

set "TEST_FILE=!JMX[%choice%]!"
if not defined TEST_FILE (
  echo 无效编号：%choice%
  pause
  exit /b
)

:: === 生成时间戳===
for /f "tokens=1-3 delims=/- " %%a in ("%date%") do (
    set "Y=%%a" & set "M=%%b" & set "D=%%c"
)
for /f "tokens=1-3 delims=:." %%a in ("%time%") do (
    set "H=%%a" & set "MIN=%%b" & set "S=%%c"
)
set "STAMP=%Y%-%M%-%D%_%H%-%MIN%-%S%"

:: === 统一报告目录 ===
set "BASE_REPORT_DIR=D:\JMeterJB\AllReports"
set "REPORT_DIR=%BASE_REPORT_DIR%\Run_%STAMP%"
mkdir "%REPORT_DIR%" >nul 2>&1

echo.
echo 正在执行： %TEST_FILE%
echo 报告目录： %REPORT_DIR%
echo.

:: === 结果文件与报告输出 ===
set "JTL_FILE=%REPORT_DIR%\result.jtl"
set "HTML_DIR=%REPORT_DIR%\html"

echo === 启动 JMeter 测试 ===
echo 测试脚本: "%TEST_FILE%"
echo 结果文件: "%JTL_FILE%"
echo 报告目录: "%HTML_DIR%"
echo ========================
echo.

call "%JMETER_PATH%" -n -t "%TEST_FILE%" -l "%JTL_FILE%" -e -o "%HTML_DIR%"

if exist "%HTML_DIR%\index.html" (
  echo.
  echo ? 测试完成，正在打开报告...
  start "" "%HTML_DIR%\index.html"
) else (
  echo.
  echo ? 未生成报告，请检查 JMeter 日志或脚本错误。
)

echo.
pause
exit /b
