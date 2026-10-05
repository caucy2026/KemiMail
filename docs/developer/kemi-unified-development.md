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

## KEMI 版本编号

两个客户端的对外版本从 `1.0.0` 重新开始，采用 `主版本.次版本.修订号` 三段式。
修复递增修订号（如 `1.0.1`），新增功能递增次版本（如 `1.1.0`），重大变化递增主版本。
这次是 KEMI 自有版本编号重启，不删除既有功能、账号或历史发布记录。

显示版本与升级顺序分开维护：Android `versionName=1.0.0`、`versionCode=39041`；
Windows `versionName=1.0.0`、`versionCode=10403`、`installerVersion=1.4.3`。
Android 配置位于 `app-k9mail/build.gradle.kts`，Windows 配置位于 `desktop-windows/version.properties`。
后续两个客户端的 `versionName` 按上述三段式维护，各自整数 `versionCode` 必须继续高于已发布版本，
不得按 `1.0.0` 重置为 `10000` 或 `1`。

Windows 安装器使用独立递增的 `installerVersion`，避免被 Windows Installer 当成比旧 `1.4.2` 更低的版本。
应用内显示 `1.0.0`；系统安装登记可能显示内部安装器版本 `1.4.3`。
安装升级 UUID、逻辑包名、签名配置和数据目录保持不变；以后发布也须同时递增安装器版本。
新版本仍需使用与目标设备兼容的签名才能覆盖安装，Debug APK 不能覆盖正式包。

安装器版本拆分使用 [Compose 的 EXE 包版本配置](https://kotlinlang.org/docs/multiplatform/compose-native-distribution.html#package-version)，
升级比较依据 [Windows Installer ProductVersion 规则](https://learn.microsoft.com/en-us/windows/win32/msi/productversion)。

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
Windows 交付安装器：`desktop-windows/app/build/outputs/kemi/windows/<显示版本>/KEMI邮箱-<显示版本>.exe`。
`:app:kemiWindowsExe` 从原生 `packageExe` 产物复制并按显示版本命名；内部安装器版本不由文件名推断。
原生安装器仍保留在 `desktop-windows/app/build/compose/binaries/<显示版本>/main/exe/`。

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

## 迁移验收（2026-10-05）

Codeup 仅有 `dev` 开发分支，默认分支同为 `dev`。旧 Android、公开源码和 Windows 分支保留在
本地 `archive/*`，未上传旧签名归档及旧历史。迁移后的 Android 功能源码与 Mac 基准一致，
Windows 功能源码与 545 原 `windows` 分支一致。

Mac 执行以下命令通过：

```shell
./gradlew :app-k9mail:testKemiDebugUnitTest :app-k9mail:lintKemiDebug :app-k9mail:kemiDebugApk detekt
./gradlew -p desktop-windows :app:test
```

Android 应用单元测试 13 项、Windows 工程单元测试 42 项全部通过；Android Lint 无错误。
生成 Android `20.1 / 39040` Debug APK，并通过 APK 签名检查。

545 执行 `scripts/build-clients.ps1` 完成两个客户端的测试与构建；另使用 JDK 24 强制重新生成
Windows 安装器，确认打包工具和本次产物有效：

```powershell
.\gradlew.bat -p desktop-windows :app:test :app:createDistributable :app:packageExe --rerun-tasks
```

Windows 上同样通过 Android 13 项、桌面 42 项单元测试，Android Lint 无错误。
产物为 Android `20.1 / 39040` Debug APK 和 Windows `1.4.2 / 10402` EXE。
APK 元数据与签名校验通过。新打包程序的 `--self-test` 通过 Windows DPAPI 账号与草稿往返、
磁盘密文、MIME、多种中文编码、附件名称解码、图标、Compose 渲染及随包运行时检查。
自检生成七张合成数据界面图，收件箱图已检查，布局及中文显示正常。
545 验收日志与自检输出保留在被 Git 忽略的 `build/unified-verification/`。

构建入口已在 Windows PowerShell 验证：原生命令的 stderr 警告保留并允许继续，非零退出码仍终止构建。
此处理仅限 Gradle 调用期间，其他脚本错误继续使用严格错误处理。

545 产物 SHA-256：

```text
Android APK: 6cba16c3e48481ad2d97a2b9db434a3566a5d6c389d836d059d1db0a99c49ced
Windows EXE: add11e38868dbae1f8b059ee883b2bec1c078f67dcf927c2ec5d6ec33d246d05
```

完整 `spotlessCheck` 仍被迁移前已有的三个 Markdown 格式问题阻止：`docs/developer/README.md`、
`docs/developer/kemi-build-install-guide.md` 和 `docs/developer/startup-performance-optimization-case-study.md`。
本次新增或修改文档未出现格式差异；未修改上述无关文档，也未放宽检查。

本次未执行 `connectedAndroidTest`、设备安装、真实邮箱收发、正式签名或发布。
打包和合成数据自检不能替代真实账号与设备的功能验收。

## 1.0.0 重编号验收（2026-10-05）

构建源码提交为 `b07828268c2d55ea8af04728ce4c0373adaeab62`。
Mac 和 545 均通过 Android 13 项、桌面 43 项测试，覆盖显示版本重启但版本码递增的更新响应。
Mac 的 Android Lint、Detekt、APK 构建和受影响模块的 Kotlin 格式检查通过；
完整格式检查仍受上文已列出的历史 Markdown 格式问题影响。

545 通过统一入口生成 Android `1.0.0 / 39041` Debug APK 和 Windows `1.0.0 / 10403` EXE，
并通过本地发布脚本生成 `dist/1.0.0/KEMI邮箱-1.0.0-Setup.exe` 与 `release.json`。
APK 元数据与签名检查通过；Windows 程序文件版本为 `1.0.0`，安装器文件版本为 `1.4.3`，
随包版本资源、交付文件与原生安装器哈希一致。
Windows 打包自检通过，合成界面已核对显示 `KEMI邮箱 1.0.0`。

545 新产物 SHA-256：

```text
Android APK: d628bc5919098a144125a7fefff588c77a8258c5c237af8cc285682273e36e79
Windows EXE: 541492e8954639f54e39e590042318e1247f9648178ea00311cb68c6784971b9
```

本次仅构建与自检，未发布，也未执行旧版实际覆盖安装、Android 设备测试或真实邮箱收发。
旧版升级兼容已保留版本码、安装器递增规则、升级 UUID、包名、签名配置和数据目录；
实际覆盖升级仍需用目标设备及兼容签名的确切安装包验收。
