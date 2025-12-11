## 前置条件
- 确认已安装 `git`（Windows 已检测为 `2.52.0`）。
- 安装并初始化 Git LFS，用于大文件（.json/.stl/.dae/.hef/.deb 等）：
  - Windows：`winget install Git.GitLFS` 或 `choco install git-lfs`
  - WSL(Ubuntu)：`sudo apt install git-lfs && git lfs install`
- 准备认证方式（二选一）：
  - HTTPS 登录（浏览器弹窗或使用 PAT）
  - SSH 密钥（生成并添加到 GitHub 后免密推送）

## 仓库初始化与远程绑定（项目根目录）
- 初始化与首次提交（若已完成将跳过）：
  - `git init`
  - `git add .`
  - `git commit -m "Initial commit: PupperV3 monorepo"`
  - `git branch -M main`
- 绑定远程：
  - HTTPS：`git remote add origin https://github.com/zhangyh0426/jiqigou-gaoyuxuan.git`
  - 若远程已存在：`git remote set-url origin https://github.com/zhangyh0426/jiqigou-gaoyuxuan.git`

## 认证方式细化
- HTTPS：
  - 直接执行 `git push -u origin main`，按浏览器指引登录 GitHub。
  - 或使用 PAT：执行时输入用户名与 PAT 作为密码。
- SSH：
  - 生成密钥：`ssh-keygen -t ed25519 -C "your_email@example.com"`
  - 将 `~/.ssh/id_ed25519.pub` 添加到 GitHub → Settings → SSH and GPG keys。
  - 切换远程：`git remote set-url origin git@github.com:zhangyh0426/jiqigou-gaoyuxuan.git`

## 大文件（LFS）处理与推送
- 确认 `.gitattributes` 已启用 LFS（项目已有）。
- 初始化 LFS：`git lfs install`
- 可选检查：`git lfs status` / `git lfs track`
- 执行推送：`git push -u origin main`
- 若报错 “allowincompletepush” 或缺失 LFS 对象：
  - 确认已安装 LFS 并重新推送。
  - 如需减小仓库体积，可改为不提交超大二进制（例如 `infra/pupper_image_builder/resources/*.deb`）；我可在得到同意后更新忽略规则并移除暂存。

## 验证与收尾
- 验证远程：`git remote -v`、`git ls-remote origin`
- 打开仓库页面确认文件树与分支 `main` 已存在。
- 安全提醒：不要推送密钥、证书（`.pem`）、私有配置；项目根 `.gitignore` 已忽略常见构建与临时文件。

## 接下来我将执行
- 在 Windows 终端完成 LFS 安装与初始化（如未安装）。
- 选择你指定的认证方式（HTTPS 或 SSH）并完成推送。
- 进行远程与分支验证，返回结果截图式日志。

请确认是否按上述方案执行（认证方式选 HTTPS 或 SSH），如需我同时排除超大二进制并保持仓库轻量，请一并确认。