# T3 Code (Beta) Windows 配额增强版

在现有的 **Windows x64 T3 Code (Beta) 0.1.12** 中查看模型配额、重置时间、上下文和缓存用量。标准浅色外观下，右侧会话看板使用更大的字体、行距和分区留白，宽窗口下自动加宽。会话继续使用 Beta 原有的数据目录和开始菜单入口。

**[下载 Windows x64 安装包 v0.1.12-win.1](https://raw.githubusercontent.com/WillyKitten/t3code-quota-ui-windows/main/T3Code-Beta-Quota-0.1.12-win.1-Windows-x64.zip)** · [SHA-256](SHA256SUMS.txt)

本版基于官方 Beta 0.1.12，保留此版新增的 HTTP 配额来源、原有配额看板，以及推理滑块中独立的 `Max` 和 `ultra` 两档。

## 安装

1. 先安装官方 Windows x64 Beta 0.1.12，默认程序目录是 `%LOCALAPPDATA%\Programs\t3code`。安装器会核对该版本的程序指纹。[官方 0.1.12](https://github.com/pingdotgg/t3code/releases/tag/v0.1.12)
2. 下载上方安装包，解压整个 ZIP。保存工作，从系统托盘退出 T3 Code，然后双击 `Install-Beta.cmd`。安装器会检查版本指纹，从本机原版重建程序文件并逐个核对 SHA-256，然后备份原版并切换。
3. 从开始菜单打开 **T3 Code (Beta)**。在会话右上角打开详情看板。有配额数据时，点输入框右下方的配额，再点「完整配额面板」。上下文、缓存、首字延迟和生成速度取决于该会话提供方返回的数据。多账号条形图需要相应账号的配额数据。

如需让 Codex 帮忙，把下面这句话发给在 Windows 本机运行的 Codex 即可。

> 请帮我安装 https://github.com/WillyKitten/t3code-quota-ui-windows 的 Windows 发布版到本机 T3 Code (Beta)。先核对版本兼容性和 ZIP 的 SHA-256，通过后安装并验证。

## 升级与还原

仍在 0.1.11 的用户请先更新到官方 Beta 0.1.12，再运行本次安装包。[旧版 0.1.11-win.2 的安装与还原说明](https://github.com/WillyKitten/t3code-quota-ui-windows/tree/29493f1d0e3617262c482d0580f9071efe06addc)。如果使用独立程序 **T3 Code Quota**，请先确认已安装匹配的官方 Beta。两个程序有各自的数据目录。

还原时先从托盘退出 Beta，再双击同一安装包中的 `Restore-Beta.cmd`。原版程序备份位于 `%LOCALAPPDATA%\T3CodeQuotaBackup\beta-0.1.12\original`。此社区构建不带 T3 官方发布签名。官方升级后，应使用与新版指纹匹配的安装包。

## 源码与上游

Windows 改动以完整 Git 补丁提供。以下命令从本仓库根目录执行，可以取得与发布版对应的程序源码。构建使用上游项目的 pnpm 工作区，以及 Web、server 和 desktop 的 Windows 打包流程。二进制安装直接下载本页顶部的 Windows 安装包。

```powershell
git clone --branch v0.1.12 --depth 1 https://github.com/pingdotgg/t3code.git t3-source
git -C t3-source checkout --detach ca81b7b97a1c4b91e5ac25768d0f6629f37732fd
git -C t3-source apply --binary ../t3-beta.patch
```

`Beta.ps1` 包含兼容性检查、安装、校验和还原逻辑。`make-payload.py` 根据原版和构建产物生成差异数据。`t3-code-readable-details.json` 可以在 Beta 的「设置 → 外观 → 添加主题」中单独导入。安装包还附有经 SHA-256 校验的 cloudflared 2026.10.4，用于 T3 Connect。

感谢 T3 Tools、Leobai03、nanami-0713 与 T3 Stardust 的上游工作。源码沿用 MIT 许可证，随包组件保留各自的许可证与署名。[T3 Code](https://github.com/pingdotgg/t3code) · [原始配额增强包](https://github.com/Leobai03/t3code-quota-ui) · [桌面参考分支](https://github.com/nanami-0713/t3code) · [T3 Stardust](https://github.com/zds-xiaoxin/xiaoxin-t3code) · [Cloudflare 官方组件](https://github.com/cloudflare/cloudflared/releases/tag/2026.10.4)
