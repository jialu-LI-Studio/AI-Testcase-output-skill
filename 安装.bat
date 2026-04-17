@echo off
chcp 65001 >nul
echo ===========================================
echo   input-to-mindmap-testcase 安装程序
echo ===========================================
echo.

REM 检查是否为管理员
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [提示] 建议以管理员身份运行以避免权限问题
    echo.
)

REM 自动检测 WorkBuddy 还是 Claude Code
set "SKILLS_DIR="
if exist "%USERPROFILE%\.workbuddy\skills" (
    set "SKILLS_DIR=%USERPROFILE%\.workbuddy\skills"
    echo [检测] 发现 WorkBuddy 环境
) else if exist "%USERPROFILE%\.claude\skills" (
    set "SKILLS_DIR=%USERPROFILE%\.claude\skills"
    echo [检测] 发现 Claude Code 环境
) else (
    set "SKILLS_DIR=%USERPROFILE%\.workbuddy\skills"
    echo [检测] 未找到 skills 目录，使用默认路径
)

echo 安装路径: %SKILLS_DIR%
echo.

REM 创建 skills 目录
echo [1/3] 创建 skills 目录...
if not exist "%SKILLS_DIR%\input-to-mindmap-testcase" (
    mkdir "%SKILLS_DIR%\input-to-mindmap-testcase" 2>nul
)
echo   目录创建完成

REM 复制 skill 文件（排除 __pycache__ 和 memory）
echo [2/3] 复制 skill 文件...
xcopy /E /Y /I /Q "%~dp0input-to-mindmap-testcase" "%SKILLS_DIR%\input-to-mindmap-testcase\" >nul 2>&1
if %errorLevel% equ 0 (
    echo   - input-to-mindmap-testcase ... OK
) else (
    echo   - input-to-mindmap-testcase ... FAILED
)

REM 安装 Python 依赖
echo [3/3] 检查并安装 Python 依赖...
python --version >nul 2>&1
if %errorLevel% neq 0 (
    echo   - Python 未找到，请在系统 PATH 中添加 Python
    echo   - 手动安装依赖：
    echo     pip install python-docx olefile openpyxl xlrd pdfplumber
) else (
    echo   - 安装 Python 依赖（python-docx, olefile, openpyxl, xlrd, pdfplumber）...
    pip install python-docx olefile openpyxl xlrd pdfplumber --quiet >nul 2>&1
    if %errorLevel% equ 0 (
        echo   - python-docx ............ OK
        echo   - olefile ................ OK
        echo   - openpyxl ............... OK
        echo   - xlrd ................... OK
        echo   - pdfplumber ............. OK
    ) else (
        echo   - 依赖安装失败，请手动运行：
        echo     pip install python-docx olefile openpyxl xlrd pdfplumber
    )
)

echo.
echo ===========================================
echo   安装完成！
echo ===========================================
echo.
echo 请重启 WorkBuddy / Claude Code 以加载新安装的 Skill。
echo.
echo 安装路径: %SKILLS_DIR%\input-to-mindmap-testcase
echo.
pause
