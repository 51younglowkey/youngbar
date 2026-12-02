# AGENTS.md — YoungBar（羊霸霸）

> YoungBar 的操作须知。2026-10-23 起这是**独立仓库**（从 Leorea 的 `youngbar/` 拆出，保留了历史），不要把 Leorea 的 Windows 外设内容带进来。

## 1. 项目边界

- 只做 macOS 27 的菜单栏收纳工具：隐藏 / 展开 / 排序 / 原地打开 / 快捷键 / 外观。
- 最低系统 **macOS 27**（Apple 芯片；macOS 27 不支持 Intel），对外统一说「只支持 macOS 27 及以上」。写在 `Info.plist` 的 `LSMinimumSystemVersion`、`Package.swift` 与 `Vendor/*/Package.swift` 的 `platforms`、`Scripts/install.sh` 开头的检查，以及 README（中英）、`docs/INSTALL.md`、`docs/FAQ.md` 第 6 条、更新日志的「要求 / Requirements」；要改就一起改。
- 代码在 `Sources/YoungBar/`，依赖在 `Vendor/`（Dimble 的 PelmetCore / PelmetEngine，GPLv3）。
- 记录在 `docs/STATUS.md`（只写当前验证状态；历史在 `docs/JOURNAL.md`）与 `docs/IBAR-FEATURES.md`（iBar 对照表）。独立之前的轮次记在 Leorea 的 `docs/JOURNAL.md`。
- 不要依赖仓库外的路径（例如原来的 `../../app`、`../../projects`）。
- 日常开发在私有仓库 `51younglowkey/youngbar-dev`（本地 remote 叫 `origin`）；公开仓库 `51younglowkey/youngbar`（本地 remote 叫 `public`）只在发布时接收 main 和对应 tag，例如 `git push public main v0.1.5`。公开仓库不要改成私有。代码和 README 里的仓库地址（`Updater.swift`、`install.sh`）继续指向公开仓库，不要改成 dev。按 GPLv3，每个发布出去的版本，在公开仓库都要有对应 tag 的源码。

## 2. 构建与运行

```sh
sh Scripts/build.sh                    # release → build/YoungBar.app（不含测试钩子）
TESTHOOKS=1 sh Scripts/build.sh        # 带真机自检的测试版
swift test --disable-sandbox           # YoungBarCore 单元测试（报找不到 TestingMacros 插件时，加 -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing；2026-11-06 重跑和换 --scratch-path 都没用，这样才行）
open build/YoungBar.app
```

- CI：`.github/workflows/ci.yml` 每次推送在 Linux 上跑单元测试，在 GitHub 的 `xcode-27` 机器（macOS 27 SDK，Swift 6.4）上编译测试版和正式版并跑 `Scripts/verify.sh`。CI **只证明能编译**，不碰菜单栏；真机行为仍要按第 5 节自检。`install-script.yml` 在 `install.sh` 改动、发布新版本时和每周一次，在 macOS 27 上用 README 的一键安装装线上最新版，再覆盖更新一次：证明脚本和发布包的签名对得上（AppleScript 退出那一段不测）。私有仓库里分支推送只跑 Linux 单元测试；要 macOS 编译证据就开（草稿）PR 或手动触发 CI；`install-script.yml` 在公开仓库自动跑；私有仓库里只有 main 改了 `install.sh` 或它自己时才跑（云端会话用 GitHub 集成手动触发 workflow 会被拒：403 Resource not accessible by integration）。私有仓库的 CI 还跑 `Scripts/check-commits.sh`，检查这次带来的提交的作者和尾注（见第 5 节）。
- 没有 Mac 时（例如云端会话）：`Package.swift` 在 Linux 上只声明 YoungBarCore 和测试，`swift test --disable-sandbox` 可以在 `swift:6.4-noble` 容器里跑；YoungBarCore 里导入 CoreGraphics 要写成 `#if canImport(CoreGraphics)`。
- 只需要命令行工具（Swift 6.4），不需要 Xcode。**不要用 `@State` 等 SwiftUI 宏**：它们的编译插件只随 Xcode 提供，CLT 上会编不过；视图状态放进 `SettingsModel` / `GuideModel`（`@Observable` 可以用，Observation 宏插件在 CLT 里）。

- `Scripts/build.sh` 带 `--disable-sandbox`：SwiftPM 的 manifest 沙箱无法嵌套在宿主沙箱里。
- 产物是 ad-hoc 签名；**重建后系统权限可能需要重新授权**（辅助功能）。
- 改代码后先构建，再启动 `build/YoungBar.app`；不要直接跑 `.build/release/YoungBar`（会丢 bundle 权限身份）。

## 3. 权限

| 权限 | 用途 | 没有时 |
|---|---|---|
| 设备控制与数据访问（辅助功能） | 枚举、隐藏、展开、排序菜单栏项 | 收纳条为空，只有设置页 |

macOS 27 的界面叫「设备控制与数据访问」，不是旧的「辅助功能」。

## 4. 架构

- `Sources/YoungBar/`：应用本体，包括 ••• 控件、收纳条、设置窗口、更新器、诊断和真机自检。
- `Sources/YoungBarCore/`：纯逻辑，有单元测试（`Tests/YoungBarCoreTests/`）。
- `Vendor/PelmetCore`、`Vendor/PelmetEngine`：菜单栏模型，以及隐藏、展开、排序的引擎。

改 `Sources/` 或 `Vendor/` 下的代码之前，先读 skill `youngbar-architecture`（`.agents/skills/youngbar-architecture/SKILL.md`）：每个文件管什么、引擎的机制、多显示器、••• 的外观和位置、刷新和溢出，以及踩过的坑都在里面。新弄清楚的机制和新踩的坑追加到那个文件，不写回这里。

## 5. 验证纪律

- 每条结论必须有证据：`~/Library/Application Support/YoungBar/*.json`、截图、或命令输出。
- 真机行为要自检，CI 只证明能编译。自检开关、截图取证、设置窗口交互测试、模拟全新安装和升级的做法在 skill `youngbar-selftest`（`.agents/skills/youngbar-selftest/SKILL.md`）。新增的开关和新踩的坑追加到那个文件，不写回这里。
- 自检会动真实菜单栏：点击、隐藏、拖动。**结束后必须恢复原状态**；测试打开的面板/菜单要关闭。
- 改状态数字时同步更新 `docs/STATUS.md`；结论变了追加「更正第 N 轮」，不改历史条目。
- 提交前：`sh Scripts/build.sh` 通过；`git status` 只包含预期文件。
- **提交作者一律是 51Young**（项目的硬性要求）：作者和提交者都是 `51Young <193584257+51younglowkey@users.noreply.github.com>`；不用 Claude 署名，也不加 `Co-Authored-By: Claude…`、`Claude-Session:` 之类的尾注。云端会话是新克隆的，第一次提交前先在仓库里 `git config user.name` / `git config user.email` 设好，提交后用 `git log --format='%an <%ae> | %cn'` 看一眼。`.claude/settings.json` 关掉了 Claude 的署名，但云端会话同时挂两个仓库时不读这个文件，那时要自己保证。私有仓库的 CI 用 `Scripts/check-commits.sh` 查每次带来的提交（本地也能跑：`sh Scripts/check-commits.sh origin/main..HEAD`）；github.com 上合并产生的提交由 GitHub 署名，只查作者名。私有仓库是 GitHub 免费版，设不了分支保护：**这个检查红了也能点合并，合并前要自己看**。网页合并会把作者写成账号的 Gmail，`gh pr merge --author-email` 又不接受 noreply 地址；要合并提交也符合规则，就本地 `git merge --no-ff` 后推送，GitHub 会自动把 PR 标记为已合并。

## 6. UI 与设计

- **混合结构**：设置窗口内容用 SwiftUI（`Form` + `.formStyle(.grouped)`，对齐 System Settings 的间距、对齐和控件），菜单栏控件、收纳条、右键菜单和所有改菜单栏的逻辑保持 AppKit。
- 设置页里不要再手写坐标；新选项就是 `Section` 里加一行：名称在左、控件在右、说明用第二个 `Text`。布尔值用开关。
- **选项要少**（0.1.4 用户要求）：能定成合理默认的就不做开关。0.1.4 去掉了：点击 ••• 的方式、始终显示收纳条、点击空白处展开、放不下的图标进收纳条（固定开）、自动收起秒数（固定 20 秒）、主题应用范围（固定全部）、左键显示菜单、自动检查更新开关、刷新列表按钮；权限行只在未授权时出现。加新开关前先想能不能直接定默认。
- **更新日志**：`docs/RELEASE-<版本>.md` 先中文、再单独一行 `# English`、再英文（GitHub 两段都显示，app 按 YoungBar 设置的语言只显示一段）。「新增 / 优化 / 移除 / 修复」每条一句话、十来个字（app 里原样显示）；开头可以有一段作者的话；「说明 / Notes / 校验」只在 GitHub 上看，app 会跳过。
- **少一步点击**：两到四个选项一律用分段按钮（`.pickerStyle(.segmented)`），一下就选中；弹出菜单只留给选项多的场合（目前只有语言）。
- **保留个性**：窗口是带主题色的玻璃（`NSGlassEffectView`，染色 10%，内容区遮罩深色 46% / 浅色 58%），侧栏是系统侧栏毛玻璃 + 8% 主题色，顶部是主题角色大图；选中色、开关、分段按钮都跟随主题色。
- **配色规则**：蓝 / 粉 / 黄在 OKLCH 里取同一亮度和彩度，只换色相（强调色 L 0.70 C 0.13，收纳条色 L 0.55 C 0.12）。新增配色也按这个规则算，不要单独调某个颜色更亮。收纳条 = 系统毛玻璃 + 主题色 × 不透明度（`stripOpacity`，30–100）。
- 深色 / 浅色都要可用；收纳条用材质而不是死黑。
- 计划中的皮肤系统：颜色主题、透明样式、深浅模式；实现时把颜色收进一个 `Theme` 模型，不要散落硬编码。
- **不要像素级复制 iBar Pro**，也不要复制它的图片、图标、文案。行为参考可以，视觉要有自己的语言（奶油白 / 墨绿 / 粉色来自 app 图标）。
- 新控件要有 accessibility label 与 tooltip；尊重“减少动态效果”。

## 7. 许可与开源

- 本 app 是 **GPLv3**（因为 `Vendor/PelmetCore` / `Vendor/PelmetEngine`）。
- 保留 `LICENSE` 与来源说明：Dimble `23a5412`（0.3.2 / build 71），原 Pelmet。
- 开源时**新建干净仓库**，只带 `youngbar/`，不要带 Leorea 的 Windows 研究资产、厂商二进制或 iBar 资源。
- 发布前检查：没有个人绝对路径、没有 `.build/`/`build/`、没有 iBar 提取物。

## 8. 不要做

- 不要在没有恢复逻辑的情况下改用户的真实菜单栏顺序/可见性。
- 不要把测试钩子暴露成普通用户功能；新的自检写进 `TestHooks.swift`（`#if YOUNGBAR_TESTHOOKS`），不要放回 `main.swift`。
- 不要在收纳条打开路径里重新引入“临时显示全部图标”的抓图流程（用户明确讨厌闪烁），也不要再回到截图显示。
- 不要提交 `build/`、`.build/`、诊断 JSON。
- 不要用 `conceal()` 收回 `reveal(items:)` 显示的单个图标（见第 4 节）；不要在 Swift 并发任务里直接 `runModal`（会卡住所有主线程任务，用 `perform(_:with:afterDelay:)` 放到 run loop 上）。
- 不要让 ••• 控件面板成为 key window：它会抢走前台应用的键盘焦点。
