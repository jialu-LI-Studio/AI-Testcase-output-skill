@echo off
chcp 65001 >nul 2>&1
title input-to-mindmap-testcase - Claude Code 安装程序

echo ==========================================
echo   input-to-mindmap-testcase 安装程序
echo   Claude Code 版本
echo ==========================================
echo.

:: 检测管理员权限
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [提示] 建议以管理员身份运行以避免权限问题
    echo.
)

:: 检测 Python
echo [1/4] 检测 Python...
python --version >nul 2>&1
if %errorLevel% neq 0 (
    echo [错误] 未找到 Python，请先安装 Python 3.8+
    echo   下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)
for /f "delims=" %%v in ('python --version 2^>^&1') do set PY_VERSION=%%v
echo        %PY_VERSION% ✓

:: 安装 Python 依赖
echo.
echo [2/4] 安装 Python 依赖（docx/xlsx/pdf 支持）...
set DEPS=python-docx openpyxl xlrd pdfplumber olefile
for %%p in (%DEPS%) do (
    python -m pip install %%p --quiet --disable-pip-version-check 2>nul
    if %errorLevel% equ 0 (
        echo        %%p ✓
    ) else (
        echo        %%p 安装失败（可能已存在或网络问题）
    )
)

:: 创建 Claude Code skills 目录并复制文件
echo.
echo [3/4] 复制 Skill 文件到 Claude Code...
set "DEST_DIR=%USERPROFILE%\.claude\skills\input-to-mindmap-testcase"

if not exist "%USERPROFILE%\.claude\skills" (
    mkdir "%USERPROFILE%\.claude\skills"
)

:: 获取当前脚本所在目录
set "SCRIPT_DIR=%~dp0input-to-mindmap-testcase"

if exist "%SCRIPT_DIR%" (
    xcopy /E /Y /Q "%SCRIPT_DIR%\*" "%DEST_DIR%\" >nul 2>&1
    if %errorLevel% equ 0 (
        echo        已安装到: %DEST_DIR%
        echo        ✓
    ) else (
        echo [错误] 复制文件失败，请检查权限
        pause
        exit /b 1
    )
) else (
    echo [错误] 找不到 input-to-mindmap-testcase 文件夹
    echo   请确保从解压后的目录运行此脚本
    pause
    exit /b 1
)

:: 验证安装
echo.
echo [4/4] 验证安装...
if exist "%DEST_DIR%\SKILL.md" (
    echo        SKILL.md ✓
) else (
    echo [错误] SKILL.md 未找到，安装可能不完整
    pause
    exit /b 1
)

if exist "%DEST_DIR%\scripts\extract_input.py" (
    echo        extract_input.py ✓
) else (
    echo [警告] extract_input.py 未找到
)

echo.
echo ==========================================
echo   安装完成！
echo ==========================================
echo.
echo 已安装 Skill: input-to-mindmap-testcase
echo 安装路径: %DEST_DIR%
echo.
echo 使用方法: 在 Claude Code 中直接描述任务
echo   例如: 将 E:\数据\表.xlsx 转换为思维导图
echo         将 E:\需求.docx 生成思维导图和测试用例
echo.
echo 提示: 重启 Claude Code 使 Skill 生效
echo.
pause
