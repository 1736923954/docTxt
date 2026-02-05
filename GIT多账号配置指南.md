# Git 多账号配置指南

## 问题说明
当您同时使用 GitHub 和 GitLab 时，每个项目都可能遇到权限问题。本指南将帮助您配置 Git，使其能够自动识别并使用正确的账号，无需每个项目都手动处理。

## 解决方案：使用 Git Credential Manager (推荐)

### 方案一：使用 Git Credential Manager Core (GCM)

Git Credential Manager Core 是 Windows 上管理多个 Git 账号的最佳工具，它会自动为不同的 Git 服务保存和使用正确的凭据。

#### 1. 检查是否已安装 GCM

```bash
git config --global credential.helper
```

如果显示 `manager-core` 或 `manager`，说明已安装。如果没有，请继续下一步。

#### 2. 安装 Git Credential Manager Core

- **方法1**：如果使用 Git for Windows，GCM 通常已包含在内
- **方法2**：单独下载安装
  - 访问：https://github.com/GitCredentialManager/git-credential-manager/releases
  - 下载最新版本的 Windows 安装程序并安装

#### 3. 配置 GCM 使用 Windows 凭据管理器

```bash
# 设置凭据助手
git config --global credential.helper manager-core

# 或者如果使用旧版本
git config --global credential.helper manager
```

#### 4. 为不同服务配置不同的凭据

GCM 会自动根据 URL 识别不同的 Git 服务（GitHub、GitLab 等），并在首次使用时提示您输入凭据。

**首次推送时的操作：**
- 当您推送到 GitHub 时，GCM 会弹出窗口要求输入 GitHub 的用户名和密码（或 Personal Access Token）
- 当您推送到 GitLab 时，GCM 会弹出窗口要求输入 GitLab 的用户名和密码（或 Personal Access Token）
- 这些凭据会被分别保存，以后自动使用

### 方案二：使用 SSH 密钥（更安全，推荐）

使用 SSH 密钥可以避免每次输入密码，并且更安全。

#### 1. 为 GitHub 生成 SSH 密钥

```bash
# 生成 GitHub 专用密钥（使用您的 GitHub 邮箱）
ssh-keygen -t ed25519 -C "your-github-email@example.com" -f ~/.ssh/id_ed25519_github

# 如果 ed25519 不支持，使用 RSA
ssh-keygen -t rsa -b 4096 -C "your-github-email@example.com" -f ~/.ssh/id_rsa_github
```

#### 2. 为 GitLab 生成 SSH 密钥（如果还没有）

```bash
# 生成 GitLab 专用密钥（使用您的 GitLab 邮箱）
ssh-keygen -t ed25519 -C "your-gitlab-email@example.com" -f ~/.ssh/id_ed25519_gitlab

# 如果 ed25519 不支持，使用 RSA
ssh-keygen -t rsa -b 4096 -C "your-gitlab-email@example.com" -f ~/.ssh/id_rsa_gitlab
```

#### 3. 配置 SSH config 文件

创建或编辑 `~/.ssh/config` 文件（Windows 路径：`C:\Users\您的用户名\.ssh\config`）：

```ssh-config
# GitHub 配置
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_github
    IdentitiesOnly yes

# GitLab 配置（根据您的 GitLab 地址调整）
Host gitlab.com
    HostName gitlab.com
    User git
    IdentityFile ~/.ssh/id_ed25519_gitlab
    IdentitiesOnly yes

# 如果有私有 GitLab 实例
Host your-gitlab-domain.com
    HostName your-gitlab-domain.com
    User git
    IdentityFile ~/.ssh/id_ed25519_gitlab
    IdentitiesOnly yes
```

#### 4. 将公钥添加到 GitHub

```bash
# 复制 GitHub 公钥
cat ~/.ssh/id_ed25519_github.pub
# 或 Windows PowerShell
Get-Content ~/.ssh/id_ed25519_github.pub
```

然后：
1. 登录 GitHub
2. 进入 Settings → SSH and GPG keys
3. 点击 "New SSH key"
4. 粘贴公钥内容并保存

#### 5. 将公钥添加到 GitLab（如果还没有）

```bash
# 复制 GitLab 公钥
cat ~/.ssh/id_ed25519_gitlab.pub
```

然后：
1. 登录 GitLab
2. 进入 Preferences → SSH Keys
3. 粘贴公钥内容并保存

#### 6. 测试连接

```bash
# 测试 GitHub 连接
ssh -T git@github.com

# 测试 GitLab 连接
ssh -T git@gitlab.com
```

#### 7. 将项目远程 URL 改为 SSH

对于 GitHub 项目：
```bash
git remote set-url origin git@github.com:1736923954/docTxt.git
```

对于 GitLab 项目：
```bash
git remote set-url origin git@gitlab.com:your-username/your-repo.git
```

### 方案三：使用 URL 重写（HTTPS 方式）

如果您想继续使用 HTTPS，可以为不同的服务配置不同的凭据。

#### 1. 配置凭据助手

```bash
git config --global credential.helper manager-core
```

#### 2. 使用 Personal Access Token

**GitHub：**
1. 登录 GitHub
2. Settings → Developer settings → Personal access tokens → Tokens (classic)
3. 生成新 token，勾选 `repo` 权限
4. 保存 token（只显示一次）

**GitLab：**
1. 登录 GitLab
2. Preferences → Access Tokens
3. 创建新 token，勾选 `write_repository` 权限
4. 保存 token

#### 3. 首次推送时使用 token

当 Git 提示输入密码时，使用 Personal Access Token 代替密码。

## 当前项目快速修复

对于当前项目 `docTxt`，您可以：

### 选项1：使用 SSH（推荐）

```bash
# 将远程 URL 改为 SSH
git remote set-url origin git@github.com:1736923954/docTxt.git

# 然后尝试推送
git push origin main
```

### 选项2：使用 Personal Access Token

1. 在 GitHub 创建 Personal Access Token
2. 推送时，当提示输入密码，使用 token 代替密码

### 选项3：创建分支并推送（临时方案）

如果暂时无法解决权限问题，可以按照 Cursor 的提示创建分支：
- 点击"创建分支"按钮
- 推送到新分支
- 然后在 GitHub 上创建 Pull Request

## 验证配置

配置完成后，可以通过以下命令验证：

```bash
# 查看全局配置
git config --global --list

# 查看当前项目的远程配置
git remote -v

# 测试推送（使用 --dry-run 不会实际推送）
git push --dry-run origin main
```

## 常见问题

### Q: 为什么每个项目都需要这样？
A: 如果使用 HTTPS 且没有正确配置凭据管理器，Git 无法区分不同的账号。配置好 GCM 或 SSH 后，Git 会自动使用正确的凭据。

### Q: 配置后会影响现有的 GitLab 项目吗？
A: 不会。配置是智能的，会根据远程仓库的 URL 自动选择正确的凭据。GitLab 项目会继续使用 GitLab 的凭据，GitHub 项目会使用 GitHub 的凭据。

### Q: 如何查看已保存的凭据？
A: 
- Windows: 打开"凭据管理器"（Credential Manager），查看"Windows 凭据"部分
- 或者使用命令：`git credential-manager-core list`（如果安装了 GCM）

### Q: 如何清除已保存的凭据？
A:
```bash
# 清除特定 URL 的凭据
git credential reject
# 然后输入：
# protocol=https
# host=github.com
# （按两次回车）

# 或者在 Windows 凭据管理器中手动删除
```

## 推荐配置总结

**最佳实践：**
1. ✅ 使用 SSH 密钥（最安全，最方便）
2. ✅ 配置 SSH config 文件区分不同服务
3. ✅ 使用 Git Credential Manager 作为备用方案
4. ✅ 为 GitHub 和 GitLab 分别生成不同的 SSH 密钥

配置完成后，您就可以无缝地在 GitHub 和 GitLab 项目之间切换，无需每次都处理权限问题！
