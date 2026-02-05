@echo off
chcp 65001 >nul
echo ========================================
echo 修复 Git 权限问题
echo ========================================
echo.
echo 问题: Git 正在使用错误的账号 (yinhuanle) 推送到 1736923954/docTxt.git
echo.

cd /d "%~dp0"

echo [步骤 1/4] 清除错误的 GitHub 凭据...
echo.
echo 正在清除 Windows 凭据管理器中保存的 GitHub 凭据...
echo 请手动执行以下操作：
echo.
echo 方法1 - 使用命令行清除（推荐）:
echo   git credential-manager-core erase
echo   然后输入以下内容（每行后按回车）:
echo   protocol=https
echo   host=github.com
echo   （最后按两次回车）
echo.
echo 方法2 - 使用 Windows 凭据管理器:
echo   1. 按 Win+R，输入: control /name Microsoft.CredentialManager
echo   2. 选择"Windows 凭据"
echo   3. 找到 "git:https://github.com" 相关的凭据
echo   4. 点击"删除"
echo.
pause
echo.

echo [步骤 2/4] 检查当前远程 URL...
git remote -v
echo.

echo [步骤 3/4] 选择解决方案...
echo.
echo 请选择解决方案:
echo   1. 使用 SSH 方式（推荐，最安全）
echo   2. 使用 HTTPS + Personal Access Token
echo   3. 修改远程 URL 包含用户名
echo.
set /p solution="请输入选项 (1/2/3): "

if "%solution%"=="1" goto :ssh
if "%solution%"=="2" goto :https_token
if "%solution%"=="3" goto :https_user
goto :end

:ssh
echo.
echo [配置 SSH 方式]
echo.
echo 请确保您已经:
echo   1. 生成了 SSH 密钥: ssh-keygen -t ed25519 -C "your-email@example.com" -f ~/.ssh/id_ed25519_github
echo   2. 将公钥添加到 GitHub: cat ~/.ssh/id_ed25519_github.pub
echo   3. 配置了 SSH config 文件
echo.
set /p confirm="是否已完成上述步骤? (Y/N): "
if /i not "%confirm%"=="Y" (
    echo 请先完成 SSH 配置，然后重新运行此脚本
    pause
    exit /b
)
echo.
echo 正在修改远程 URL 为 SSH 方式...
git remote set-url origin git@github.com:1736923954/docTxt.git
echo ✓ 已修改为 SSH 方式
echo.
echo 测试连接...
ssh -T git@github.com
echo.
echo 现在可以尝试推送: git push origin main
goto :end

:https_token
echo.
echo [配置 HTTPS + Personal Access Token]
echo.
echo 请按以下步骤操作:
echo   1. 登录 GitHub (账号: 1736923954)
echo   2. Settings → Developer settings → Personal access tokens → Tokens (classic)
echo   3. 点击 "Generate new token (classic)"
echo   4. Note: 输入描述（如: docTxt project）
echo   5. 勾选 "repo" 权限
echo   6. 点击 "Generate token"
echo   7. 复制生成的 token（只显示一次！）
echo.
pause
echo.
echo 修改远程 URL 包含用户名...
git remote set-url origin https://1736923954@github.com/1736923954/docTxt.git
echo ✓ 已修改远程 URL
echo.
echo 现在尝试推送，当提示输入密码时，使用 Personal Access Token 代替密码
echo 命令: git push origin main
goto :end

:https_user
echo.
echo [修改远程 URL 包含用户名]
echo.
echo 正在修改远程 URL...
git remote set-url origin https://1736923954@github.com/1736923954/docTxt.git
echo ✓ 已修改远程 URL
echo.
echo 注意: 推送时仍需要使用正确的凭据
echo 建议清除旧凭据后，使用 Personal Access Token
goto :end

:end
echo.
echo ========================================
echo 修复完成！
echo ========================================
echo.
echo 下一步:
if "%solution%"=="1" (
    echo   运行: git push origin main
) else (
    echo   1. 清除旧的 GitHub 凭据（如果还没清除）
    echo   2. 运行: git push origin main
    echo   3. 输入用户名: 1736923954
    echo   4. 输入密码: 使用 Personal Access Token
)
echo.
pause
