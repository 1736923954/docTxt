# Git 权限问题快速修复脚本
# 问题: Git 使用错误的账号 (yinhuanle) 推送到 1736923954/docTxt.git

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "修复 Git 权限问题" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 切换到项目目录
Set-Location $PSScriptRoot

Write-Host "[1/4] 检查当前远程 URL..." -ForegroundColor Yellow
git remote -v
Write-Host ""

Write-Host "[2/4] 清除错误的 GitHub 凭据..." -ForegroundColor Yellow
Write-Host "正在清除 Windows 凭据管理器中的 GitHub 凭据..." -ForegroundColor Gray

# 尝试清除凭据
try {
    # 使用 Git Credential Manager 清除凭据
    $credentialInput = @"
protocol=https
host=github.com

"@
    $credentialInput | git credential-manager-core erase 2>$null
    Write-Host "✓ 已尝试清除凭据" -ForegroundColor Green
} catch {
    Write-Host "⚠ 无法自动清除，请手动清除：" -ForegroundColor Yellow
    Write-Host "  1. 按 Win+R，输入: control /name Microsoft.CredentialManager" -ForegroundColor Gray
    Write-Host "  2. 删除所有 git:https://github.com 相关的凭据" -ForegroundColor Gray
}

Write-Host ""

Write-Host "[3/4] 修改远程 URL..." -ForegroundColor Yellow

# 询问用户选择方案
Write-Host ""
Write-Host "请选择修复方案:" -ForegroundColor Cyan
Write-Host "  1. 使用 SSH 方式（推荐，最安全）" -ForegroundColor White
Write-Host "  2. 使用 HTTPS + 用户名（需要 Personal Access Token）" -ForegroundColor White
Write-Host ""
$choice = Read-Host "请输入选项 (1/2)"

if ($choice -eq "1") {
    # SSH 方式
    Write-Host ""
    Write-Host "配置 SSH 方式..." -ForegroundColor Yellow
    
    # 检查 SSH 密钥是否存在
    $sshKeyPath = "$env:USERPROFILE\.ssh\id_ed25519_github"
    if (-not (Test-Path $sshKeyPath)) {
        Write-Host "⚠ SSH 密钥不存在，需要先生成：" -ForegroundColor Yellow
        Write-Host "  ssh-keygen -t ed25519 -C `"your-email@example.com`" -f ~/.ssh/id_ed25519_github" -ForegroundColor Gray
        Write-Host ""
        $generate = Read-Host "是否现在生成 SSH 密钥? (Y/N)"
        if ($generate -eq "Y" -or $generate -eq "y") {
            $email = Read-Host "请输入您的 GitHub 邮箱"
            ssh-keygen -t ed25519 -C $email -f $sshKeyPath
            Write-Host ""
            Write-Host "✓ SSH 密钥已生成" -ForegroundColor Green
            Write-Host ""
            Write-Host "请将以下公钥添加到 GitHub:" -ForegroundColor Yellow
            Get-Content "$sshKeyPath.pub"
            Write-Host ""
            Write-Host "1. 登录 GitHub (账号: 1736923954)" -ForegroundColor Gray
            Write-Host "2. Settings → SSH and GPG keys → New SSH key" -ForegroundColor Gray
            Write-Host "3. 粘贴上面的公钥并保存" -ForegroundColor Gray
            Write-Host ""
            Read-Host "完成后按回车继续"
        } else {
            Write-Host "请先配置 SSH 密钥，然后重新运行此脚本" -ForegroundColor Red
            exit
        }
    }
    
    # 配置 SSH config
    $sshConfigPath = "$env:USERPROFILE\.ssh\config"
    $sshConfigContent = @"
# GitHub 配置
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github
    IdentitiesOnly yes
"@
    
    if (-not (Test-Path $sshConfigPath)) {
        Set-Content -Path $sshConfigPath -Value $sshConfigContent -Encoding UTF8
        Write-Host "✓ 已创建 SSH config 文件" -ForegroundColor Green
    } else {
        $existingContent = Get-Content $sshConfigPath -Raw
        if ($existingContent -notmatch "github\.com") {
            Add-Content -Path $sshConfigPath -Value "`n$sshConfigContent" -Encoding UTF8
            Write-Host "✓ 已更新 SSH config 文件" -ForegroundColor Green
        } else {
            Write-Host "✓ SSH config 已存在" -ForegroundColor Green
        }
    }
    
    # 测试 SSH 连接
    Write-Host ""
    Write-Host "测试 SSH 连接..." -ForegroundColor Yellow
    ssh -T git@github.com 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0 -or $LASTEXITCODE -eq 1) {
        Write-Host "✓ SSH 连接正常" -ForegroundColor Green
    } else {
        Write-Host "⚠ SSH 连接可能有问题，请检查密钥是否已添加到 GitHub" -ForegroundColor Yellow
    }
    
    # 修改远程 URL
    git remote set-url origin git@github.com:1736923954/docTxt.git
    Write-Host "✓ 已修改为 SSH 方式" -ForegroundColor Green
    
} else {
    # HTTPS 方式
    Write-Host ""
    Write-Host "配置 HTTPS 方式..." -ForegroundColor Yellow
    
    # 修改远程 URL 包含用户名
    git remote set-url origin https://1736923954@github.com/1736923954/docTxt.git
    Write-Host "✓ 已修改远程 URL" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "⚠ 重要提示：" -ForegroundColor Yellow
    Write-Host "推送时需要 Personal Access Token（不是密码）" -ForegroundColor White
    Write-Host ""
    Write-Host "如何获取 Token：" -ForegroundColor Cyan
    Write-Host "  1. 登录 GitHub (账号: 1736923954)" -ForegroundColor Gray
    Write-Host "  2. Settings → Developer settings → Personal access tokens → Tokens (classic)" -ForegroundColor Gray
    Write-Host "  3. Generate new token (classic)" -ForegroundColor Gray
    Write-Host "  4. 勾选 'repo' 权限" -ForegroundColor Gray
    Write-Host "  5. Generate token 并复制" -ForegroundColor Gray
    Write-Host ""
}

Write-Host ""
Write-Host "[4/4] 验证配置..." -ForegroundColor Yellow
Write-Host ""
Write-Host "当前远程 URL:" -ForegroundColor Cyan
git remote -v
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "修复完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "现在可以尝试推送:" -ForegroundColor Yellow
Write-Host "  git push origin main" -ForegroundColor White
Write-Host ""
