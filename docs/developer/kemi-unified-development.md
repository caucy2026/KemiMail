# KEMI Mail 统一开发、仓库与同步规则

本指南是本项目开发与管理的共同规则，Agent 入口为
[项目技能](../../.agents/skills/kemi-mail-development/SKILL.md)，适用范围由根目录 `AGENTS.md` 补充。
指南、技能和业务源码共同维护在项目仓库，不复制成另一套全局规则。
以下当前规则与 2026-10-05 的历史验收记录分开；执行前仍应核对实时状态。

## 仓库清单

当前正式开发只使用 **1 个共同源码仓库**，Mac 与 Windows 是这个仓库的两个工作副本。
本项目已知仓库身份共 3 个，后两者不参加日常双端同步；GitHub 可按当次明确授权发布公开副本。

|                仓库                |                               身份                               |       当前用途        |           2026-10-05 核验            |
|----------------------------------|----------------------------------------------------------------|-------------------|------------------------------------|
| Codeup `kemi-mail`               | `git@codeup.aliyun.com:695b265d6ec1ba182dc6719c/kemi-mail.git` | 唯一私有共同远端 `origin` | 可读，只有 `dev` / `main`，默认 `main`     |
| GitHub `caucy2026/KemiMail`      | `https://github.com/caucy2026/KemiMail.git`                    | 历史公开来源及按授权发布的公开副本 | `opensource` / `windows` 可读；服务端未删除 |
| 旧 GitLab `dualscreen/kimi-email` | `ssh://git@git.ydata.online:5214/dualscreen/kimi-email.git`    | 旧内部历史，不再同步        | 连接被关闭，当前存在性与分支未重新确认；服务端未执行删除       |

上游 Thunderbird 的链接是开源来源说明，不是本项目新增的同步仓库。
`desktop-windows`、Android 模块和凭据中继服务是同一仓库内的目录，不应按目录数量计算仓库。

仅保留 Mac `/Volumes/Data/KemiMail` 和 Windows `E:\KemiMail` 两个开发目录。
旧 Mac `KemiMail-Windows`、`Email` 与 Windows `E:\email` 已按用户要求删除；
旧本地 `archive/*` 和历史 remote 配置也已删除。不因检查或普通同步重新 clone、创建 worktree、
恢复旧分支或删除历史服务端资源；相关动作需要当前任务明确包含。

## 共同主线

唯一日常开发分支为 `dev`，共同远端为私有 Codeup 仓库：

```text
git@codeup.aliyun.com:695b265d6ec1ba182dc6719c/kemi-mail.git
```

Mac 工作目录为 `/Volumes/Data/KemiMail`；Windows 545（当前主机名 `TD80`）工作目录为 `E:\KemiMail`。
两端均使用 `origin/dev`，以提交、推送和拉取交换源码。开始工作前检查 `git status --short --branch`，
工作区干净后执行 `git pull --ff-only origin dev`。存在未提交修改或分叉时先核对来源，不自动覆盖、变基或强推。
同一时刻由指定主控负责集成写操作；默认由 Mac 负责，545 为构建节点，也可由用户指定接管。
545 沿用 SSH 别名 `td80`；最近核验实际主机为 `TD80`、用户为 `td80\laomo`。
连接时核对当前主机和身份，不把别名或历史机器名称当作身份凭据，不复制 Mac 私钥到 Windows。

`app-k9mail` 保留成熟的原生 Android 实现；`desktop-windows` 保留现有 Windows 邮箱实现。
统一分支不要求合并两个 Gradle 工程，也不表示两个客户端已经共享所有业务实现。
Android 从仓库根目录构建，Windows 使用 `-p desktop-windows`，两端沿用各自的版本、签名、数据格式和更新通道。
Windows 工程复用根目录的 Gradle Wrapper、许可证和既有主题颜色源码。

## 两条分支与保护规则

|   分支   |                职责                 |                     管理要求                     |
|--------|-----------------------------------|----------------------------------------------|
| `dev`  | Android 与 Windows 的唯一日常开发、集成和验证分支 | 两端日常 checkout；平台适配也进入此分支                     |
| `main` | 稳定发布主线                            | Codeup 默认、保护分支，仅管理员可推送和合并；只接受已验收的 `dev` 提交快进 |

Codeup 已开启仓库级“禁止强制推送”，覆盖两条分支；`main` 另由保护分支规则限制删除与写入。
平台设置核验页面为仓库“设置 → 分支设置 / 推送规则设置”，不能用本地 Git 配置冒充服务端保护。
检查时回读设置，不为验证保护而尝试强推或删除。

默认只维护这两条长期分支，不再设置 Android、Mac、Windows 各自的长期分支。
不要自动新建 `windows`、`mac`、`archive/*` 或其他长期分支。确需短期隔离时，在当前任务中明确其用途和回收方式。
`origin/HEAD` 是默认分支别名，不是第三条分支。
`main` 与 `dev` 的 SHA 可以不同：开发推进后 `main` 继续代表上次验收的发布点。

2026-10-05 分支规范化基线：两端与 Codeup 的 `dev` / `main` 都为
`e31fe5870a1aa74457af14082f966e746c7c9c0c`，1.0.0 产物构建源码为
`b07828268c2d55ea8af04728ce4c0373adaeab62`。这些是历史基线，不固定未来 HEAD。

## 日常开发与提交

开始前读取适用的 `AGENTS.md`、本指南和受影响模块文档；使用以下命令核对当前工作副本：

```shell
git rev-parse --show-toplevel
git status --short --branch
git remote -v
git branch -vv
git worktree list --porcelain
git ls-remote --symref origin HEAD 'refs/heads/*'
```

日常在 `dev` 修改，按项目架构约束处理；同一分支管理两个平台并不授权改写模块边界或合并两个工程。
不覆盖他人或未知来源的修改，不自动 stash、reset、rebase 或清理工作区。
Windows 接管时先核对 Mac 原任务与三方状态；不可连接时明确缺口，不重复启动状态未知的构建或发布。

纯文档变更检查格式、链接、事实和技能结构；代码变更按受影响路径执行测试、静态检查及原生构建，
缺陷修复还须遵守 `AGENTS.md` 的回归测试要求。涉及 UI、协议、账号、升级或数据格式时补充相应真实行为验收。
使用现有可获取的脱敏 Debug 日志；不能记录真实邮箱地址、邮件内容、授权码或认证数据库。

提交使用 Conventional Commits，例如 `docs: 更新 KEMI 开发规则`、`fix: 修复 Windows 邮箱问题`。
提交和推送分别遵守当前任务授权；生成技能、修改文档或完成构建本身不代表已授权提交、push、安装或上架。

## Mac / Windows 源码同步

同步范围是同一 Codeup 仓库中已提交的源码、项目文档与 `.agents/skills/`。
普通“两端同步”逐一处理 `dev`、`main` 的同名分支；不能为了使两条分支相等而自动将 `dev` 合入 `main`。
只同步指定分支时遵守更窄范围，不同步历史仓库、标签、其他项目、签名、账号数据或构建缓存。

同步前在两端完成统一预检，再执行任何推送或分支更新：

1. 核对主机、仓库根目录、共同远端、当前分支与相关 worktree。出现未知修改或未跟踪文件时停止，
   不自动提交、清理或复制工作树；先确认来源。
2. 核对 `origin` fetch refspec 只写远端跟踪分支，再执行 `git fetch --no-tags --prune origin`。
   获取两端本地分支与 Codeup 同名分支的完整 SHA；缺失分支或 upstream `[gone]` 先确认，不擅自恢复删除。
3. 用 `git merge-base --is-ancestor` 比较同名分支，只有各现存 tip 能排成一条祖先链才可快进。
   未推送的对象需先经已核验来源用 Git 导入隔离引用后比较；对象缺失不能当作已一致。
   任一分支分叉、来源不明或远端身份不一致，停止整次写入计划并报告。
4. `dev` 的已审查本地提交可在本次同步授权下普通推送，再由另一端快进。
   `main` 日常只从 Codeup 拉取；本地领先的 `main` 需确认发布授权和验收，不随普通同步上传。
5. 当前干净 checkout 用 `git merge --ff-only origin/<分支>`；未 checkout 的分支确认未被其他 worktree 使用后，
   使用带旧 SHA 检查的 `git update-ref` 快进。缺失本地跟踪分支经确认后可用 `git branch --track` 创建，
   不为同步切走用户当前分支。
6. 再次从三方读取实际 SHA，逐分支确认 Mac = Codeup = Windows，记录真实部分完成状态。
   同时确认工作区无意外改动；源码一致不代表已经构建、安装或发布。

经审查并有当次推送授权后，`dev` 的显式推送入口为：

```shell
git -c push.followTags=false push origin refs/heads/dev:refs/heads/dev
```

不要加 `--force`、`--force-with-lease`、`--all`、`--mirror`，也不自动推送标签。
出现拒绝或同步过程中并发更新时停止后续写入、重新核对，不通过改变保护规则绕过。
复杂远程 PowerShell 使用独立 `.ps1`，检查每个原生命令的 `$LASTEXITCODE`，保留错误而不伪造成功。
优先后台通道，不为 Git 同步、测试或构建打开远程桌面。

## 发布主线与商城发布

只有本次任务明确要求推进发布主线时才执行：

1. 确定已提交、可复现且属于 `dev` 历史的准确发布 SHA，并记录两端适用测试、构建和行为验收。
   只修改文档时可使用与风险相称的文档验证，不重复编译未改变的程序。
2. 比较 `origin/main` 与发布 SHA；只能快进。出现分叉先诊断，不能强推、重写或自动解除保护。
3. 在干净工作区将 `main` 快进到已验收 SHA，显式普通推送 `refs/heads/main:refs/heads/main`；
   回读 Codeup 后将另一端本地 `main` 同步到该 SHA。日常 checkout 回到 `dev`。
4. 商城发布是独立阶段，按当次授权操作确切产物；核对应用记录、版本、架构、签名、大小、SHA-256、
   CDN 完整回读和商城展示。不能把更新 `main` 宣称为已经上架。

项目商城记录：Android 应用 ID `42`，Windows 应用 ID `64`；两端逻辑包名均为 `com.fsck.k9`，
Windows 通道必须指定 `os=windows`。本项目约定两端保持商城可见、非强制更新；
通用 Windows 发布技能的“默认隐藏”不能覆盖此约定。每次操作前仍核对记录身份和实际后台状态。
没有正式签名或兼容验收时明确缺口，不用 Debug APK 冒充正式覆盖升级包。

2026-10-05 已发布 1.0.0 产物记录：

|       平台        |        内部升级编号         |                             产物 SHA-256                             |
|-----------------|-----------------------|--------------------------------------------------------------------|
| Android 正式 APK  | `39041`               | `9613856f3606122aa5b18f0550376cf56ab4433504f796ba3ad77ffb36fc1a71` |
| Windows x64 安装器 | `10403` / 安装器 `1.4.3` | `541492e8954639f54e39e590042318e1247f9648178ea00311cb68c6784971b9` |

上述记录不是未来发布的固定版本或固定文件；新的发布必须读取实际配置并重新验证确切产物。

## GitHub 公开副本

用户已指定公开发布目标为 `caucy2026/KemiMail`；仅在当次请求明确要求 GitHub 推送时执行。
Codeup 继续作为共同源码远端，GitHub 不取代 `origin`，也不由 GitHub 推送推导为已同步 Windows。
可用完整 HTTPS 仓库 URL 一次性推送指定分支，无需恢复历史 GitHub remote 或额外本地分支。

公开推送前核对 GitHub 账号、仓库可见性、权限和目标分支，并审查该分支完整可达历史中的秘密、
签名归档及生成物。只推经过审查的 `dev`，不推旧归档历史、其他分支或标签。
现存 `opensource` / `windows` 属于旧公开历史，不覆盖或删除；GitHub 的默认分支和保护设置不自动改变。
推送后从 GitHub 回读 `dev` 的完整 SHA 及技能、文档内容，不以本地命令成功替代远端核验。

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
迁移时曾临时保留本地归档分支，现已按用户要求删除，不继续作为开发主线。
历史服务端仓库未执行删除，也不得向 Codeup 或公开仓库推送旧历史、全部分支、标签或镜像。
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

此节记录迁移当时的状态，后续以“两条分支与保护规则”为准。
迁移当时 Codeup 只有 `dev`，默认同为 `dev`；旧分支临时保留在本地 `archive/*`，
之后已完成两条分支规范化及本地清理。未上传旧签名归档及旧历史。
迁移后的 Android 功能源码与 Mac 基准一致，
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
