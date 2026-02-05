@echo off
chcp 65001 >nul
echo ========================================
echo Git 多账号快速配置脚本
echo ========================================
echo.

echo [1/4] 检查当前 Git 配置...
git --version
if %errorlevel% neq 0 (
    echo 错误: 未找到 Git，请先安装 Git for Windows
    pause
    exit /b 1
)
echo.

echo [2/4] 检查凭据管理器配置...
git config --global credential.helper
if %errorlevel% neq 0 (
    echo 正在配置 Git Credential Manager...
    git config --global credential.helper manager-core
    echo ✓ 已配置凭据管理器
) else (
    echo ✓ 凭据管理器已配置
)
echo.

echo [3/4] 检查 SSH 配置...
if exist "%USERPROFILE%\.ssh\config" (
    echo ✓ SSH config 文件已存在
    echo 请检查 SSH config 文件是否已正确配置 GitHub 和 GitLab
) else (
    echo 提示: SSH config 文件不存在
    echo 建议: 使用 SSH 密钥方式（更安全），请参考配置指南
)
echo.

echo [4/4] 当前项目配置...
cd /d "%~dp0"
git remote get-url origin
echo.
echo 当前项目使用 HTTPS 方式连接
echo 建议: 改为 SSH 方式以避免权限问题
echo.
echo 是否要将当前项目改为 SSH 方式？(Y/N)
set /p choice=
if /i "%choice%"=="Y" (
    echo.
    echo 正在修改远程 URL...
    git remote set-url origin git@github.com:1736923954/docTxt.git
    echo ✓ 已修改为 SSH 方式
    echo.
    echo 请确保您已：
    echo 1. 生成 SSH 密钥: ssh-keygen -t ed25519 -C "your-email@example.com" -f ~/.ssh/id_ed25519_github
    echo 2. 将公钥添加到 GitHub: cat ~/.ssh/id_ed25519_github.pub
    echo 3. 测试连接: ssh -T git@github.com
) else (
    echo 保持 HTTPS 方式
    echo 提示: 推送时需要使用 Personal Access Token 代替密码
)
echo.

echo ========================================
echo 配置完成！
echo ========================================
echo.
echo 下一步操作：
echo 1. 如果使用 SSH：确保已配置 SSH 密钥并添加到 GitHub
echo 2. 如果使用 HTTPS：推送时使用 Personal Access Token
echo 3. 详细配置请查看：GIT多账号配置指南.md
echo.
pause
