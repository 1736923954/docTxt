# 快速配置 SSH 密钥（Windows）

## 一键配置步骤

### 1. 打开 PowerShell 或 Git Bash

### 2. 检查是否已有 SSH 密钥

```powershell
# 检查 GitHub 密钥
Test-Path ~/.ssh/id_ed25519_github
# 或
ls ~/.ssh/id_*_github
```

### 3. 生成 GitHub SSH 密钥（如果还没有）

```powershell
# 替换为您的 GitHub 邮箱
ssh-keygen -t ed25519 -C "your-github-email@example.com" -f ~/.ssh/id_ed25519_github
```

**提示：**
- 当提示输入密码时，可以直接按回车（不设置密码）或设置一个密码
- 如果系统不支持 ed25519，使用：`ssh-keygen -t rsa -b 4096 -C "your-email@example.com" -f ~/.ssh/id_rsa_github`

### 4. 配置 SSH config 文件

创建或编辑 `C:\Users\您的用户名\.ssh\config` 文件：

```ssh-config
# GitHub 配置
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github
    IdentitiesOnly yes

# GitLab 配置（如果使用 GitLab）
Host gitlab.com
    HostName gitlab.com
    User git
    IdentityFile ~/.ssh/id_ed25519_gitlab
    IdentitiesOnly yes
```

**注意：** 如果您的 GitLab 密钥文件名不同，请相应修改 `IdentityFile` 路径。

### 5. 复制 GitHub 公钥

```powershell
# 显示公钥内容
Get-Content ~/.ssh/id_ed25519_github.pub

# 或者使用 cat（Git Bash）
cat ~/.ssh/id_ed25519_github.pub
```

### 6. 将公钥添加到 GitHub

1. 复制上面显示的公钥内容（以 `ssh-ed25519` 或 `ssh-rsa` 开头）
2. 登录 GitHub
3. 进入 **Settings** → **SSH and GPG keys**
4. 点击 **New SSH key**
5. Title: 输入一个描述（如：`My Windows PC`）
6. Key: 粘贴公钥内容
7. 点击 **Add SSH key**

### 7. 测试连接

```powershell
ssh -T git@github.com
```

如果成功，会显示：
```
Hi 1736923954! You've successfully authenticated, but GitHub does not provide shell access.
```

### 8. 修改当前项目使用 SSH

```powershell
cd d:\learning\AI\docTxt
git remote set-url origin git@github.com:1736923954/docTxt.git
```

### 9. 验证并推送

```powershell
git remote -v
git push origin main
```

## 常见问题

### Q: 提示 "Permission denied (publickey)"
A: 
1. 检查 SSH 密钥是否正确添加到 GitHub
2. 检查 SSH config 文件路径是否正确
3. 运行 `ssh -vT git@github.com` 查看详细错误信息

### Q: 如何为不同项目使用不同的 GitHub 账号？
A: 在 SSH config 中使用不同的 Host 别名：

```ssh-config
# 账号1
Host github-account1
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github_account1
    IdentitiesOnly yes

# 账号2
Host github-account2
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github_account2
    IdentitiesOnly yes
```

然后使用别名作为远程 URL：
```bash
git remote set-url origin git@github-account1:username/repo.git
```

### Q: 如何查看已添加的 SSH 密钥？
A: 在 GitHub 的 Settings → SSH and GPG keys 页面查看

## 完成！

配置完成后，您就可以：
- ✅ 无需每次输入密码
- ✅ 自动使用正确的账号
- ✅ 在 GitHub 和 GitLab 之间无缝切换
