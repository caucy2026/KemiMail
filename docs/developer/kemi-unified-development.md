# KEMI Mail Android / Windows 统一开发

## 共同主线

唯一日常开发分支为 `dev`，共同远端为私有 Codeup 仓库：

```text
git@codeup.aliyun.com:695b265d6ec1ba182dc6719c/kemi-mail.git
```

Mac 工作目录为 `/Volumes/Data/KemiMail`；Windows 545（当前主机名 `TD80`）工作目录为 `E:\KemiMail`。
两端均使用 `origin/dev`，以提交、推送和拉取交换源码。开始工作前检查 `git status --short --branch`，
工作区干净后执行 `git pull --ff-only origin dev`。存在未提交修改或分叉时先核对来源，不自动覆盖、变基或强推。
同一时刻由指定主控负责集成写操作；默认由 Mac 负责，545 为构建节点，也可由用户指定接管。

`app-k9mail` 保留成熟的原生 Android 实现；`desktop-windows` 保留现有 Windows 邮箱实现。
统一分支不要求合并两个 Gradle 工程，也不表示两个客户端已经共享所有业务实现。
Android 从仓库根目录构建，Windows 使用 `-p desktop-windows`，两端沿用各自的版本、签名、数据格式和更新通道。
Windows 工程复用根目录的 Gradle Wrapper、许可证和既有主题颜色源码。

## 源码迁移与历史边界

2026-10-05 统一源码以 Mac `dev` 的 `95ec523d0e` 为 Android 基准，Windows 实现来自
545 `windows` 的 `7c797429ffc6d17da8b7bd7f39bb1fee4adb1d37`。
原安卓代码保持不变，Windows 功能完整纳入 `desktop-windows`。

旧 GitLab 历史含已删除的签名归档，因此 Codeup `dev` 从审查后的当前源码开始，不继承旧历史。
旧分支和远端仅保留作本地归档，不继续作为开发主线，也不得向 Codeup 或公开仓库推送全部分支、标签或镜像。
GitHub `opensource` / `windows` 为旧公开来源；后续公开源码发布需要单独授权和审查。
秘密、签名文件、账号数据和构建缓存不通过 Git 同步。旧发布记录中的提交号属于归档历史。

## Windows 同时构建两个客户端

545 已有 `E:\toolchains\jdk-21`、`C:\Program Files\Java\jdk-24` 及 Android SDK。
统一入口只为当前构建进程选择 JDK，不修改系统或用户环境变量：

```powershell
Set-Location E:\KemiMail
.\scripts\build-clients.ps1
# 只构建其中一个平台
.\scripts\build-clients.ps1 -Target Android
.\scripts\build-clients.ps1 -Target Windows
```

其他机器可使用 `-AndroidJdkHome`、`-WindowsJdkHome`、`-AndroidSdkHome` 指定安装位置。
Android 固定 JDK 21、SDK platform 36，生成 Debug 签名 APK，适用于日常开发；正式签名须在本机安全配置。
Windows 当前打包入口固定使用既有 JDK 24 和 WiX，生成 Windows x64 安装器。构建不会安装或发布应用。

Android 标准产物：`app-k9mail/build/outputs/kemi/debug/KEMI-Mail-v<版本>-debug.apk`。
Windows 安装器：`desktop-windows/app/build/compose/binaries/<版本>/main/exe/`。

## Mac 验证

使用本机 JDK 21 和 Android SDK：

```shell
./gradlew :app-k9mail:testKemiDebugUnitTest :app-k9mail:lintKemiDebug :app-k9mail:kemiDebugApk detekt spotlessCheck
./gradlew -p desktop-windows :app:test
```

涉及 UI、协议或系统集成的后续改动，按受影响路径增加真机验证。
Windows 打包及 DPAPI 存储自检必须在 Windows 执行；Mac 单元测试不能代替它们。
Windows 可在构建出的应用目录运行 `KEMI邮箱.exe --self-test <全新临时目录>`，仅使用合成数据，
不读取真实账号、不连接真实邮箱。Android 真机验证沿用 [构建安装指南](kemi-build-install-guide.md)。

诊断保留原平台入口：Android 使用应用调试日志或授权 ADB；Windows 打包自检使用上述合成数据入口，
已有自升级现场位于 `%LOCALAPPDATA%\KemiMail\updates\<随机标识>\result.txt`。
不得在构建日志或同步记录中加入真实邮箱地址、邮件内容、密码、授权码或认证数据库。
