# YoungBar（羊霸霸）状态板

> 只写**当前**状态和它的证据。0.1.0 及之前的阶段记录（截图缓存、旧 AppKit 设置窗口等）
> 已原样移到 [`JOURNAL.md`](JOURNAL.md) 附录。
>
> 2026-11-05 改写过 Git 历史（去掉 Claude 尾注）：下面引用的短哈希是改写前的，对照表见 `JOURNAL.md` 同日条目。
>
> 最后核对：**2026-11-10 05:35 +00:00**，版本 **0.2.0 (10)**（已发布），MacBook 内建屏（1800×1169，刘海 790–1010pt），没接外接屏，macOS 27。

## 1. 构建

| 项 | 值 | 证据 |
|---|---|---|
| 命令 | `sh Scripts/build.sh` → `build/YoungBar.app` | 构建通过（2026-10-29） |
| 工具链 | 只需命令行工具：Swift 6.4（CLT 27.0，2026-10-26 安装），**不需要 Xcode** | `swift --version`；包内不再使用 `@State`（宏插件只随 Xcode） |
| 测试版构建 | `TESTHOOKS=1 sh Scripts/build.sh`：编入 `TestHooks.swift` 的真机自检 | 正式版 `strings` 中 `YOUNGBAR_*TEST` 0 处；`otool -L` 无 ScreenCaptureKit |
| 单元测试 | `swift test --disable-sandbox`：89 项（事件日志、••• 位置检查、排序与落点、溢出判断、快捷键与保存值校验、配置文件、更新日志、收纳条内容、图片缩放、默认语言、菜单栏外观值） | 89 passed（2026-11-05，本机 macOS 27 和 CI 的 Linux、macOS）；70 passed（2026-11-04，Linux 与 CI 的 macOS），新增的 2 项还没在 Linux 上跑 |
| CI（0.1.5 起） | `.github/workflows/ci.yml`：Linux（swift:6.4-noble）跑单元测试；`xcode-27`（macOS 27.0.1、Xcode 27.1、Swift 6.4）跑单元测试、测试版编译（`-DYOUNGBAR_TESTHOOKS`）和 `Scripts/verify.sh`。`install-script.yml`：同一种机器上用 install.sh 装线上最新版、覆盖更新、拒绝 ad-hoc 包、证书比对拒绝别的签名 | Actions 日志里的 `sw_vers` / `swift --version`；见 2.4 |
| Linux 上的单元测试 | `Package.swift` 在 Linux 上只声明 YoungBarCore 和测试，`swift test` 可以在没有 Mac 的地方跑 | Docker `swift:6.4-noble` 与 CI：70 passed |
| 签名 | 本地 `YoungBar Local Signing` 证书；重建后辅助功能授权保持 | `codesign -dv`；重建后自检仍 `axTrusted:true` |

## 2. 当前行为与证据（0.1.1）

| 项 | 状态 | 证据 |
|---|---|---|
| 空闲 CPU | ✅ 0.32–0.33%（0.1.0：约 1.7%，40 小时累计 41 分钟） | 60 秒 `ps -o time` 差值，两次 |
| 刷新节奏 | ✅ 收纳条/设置打开或有定时展开时 1 秒；空闲 4 秒；应用启动退出、唤醒、显示器变化立即刷新 | `refreshInterval`、`startRefreshTriggers` |
| 飞行记录器（0.1.7） | ✅ `events.log` 分得清 ••• 是 YoungBar 自己移动还是外部移动，重启后保留上一轮；诊断报告带 ••• 的只读检查和最近 60 条事件。只在本机内建屏（单屏）上验证过，多屏和用户机器上还没有实际数据 | `flighttest.json` `passed:true`（2026-11-05） |
| 0.1.8 发布 | ✅ 公开仓库 `v0.1.8`（`4308305`），不走 beta，作者决定。线上 zip 校验和通过、满足 0.1.7 的证书要求；0.1.7 测试版副本用应用内更新器真的装上线上 0.1.8，并重启、显示更新内容，整包和线上包 `diff -r` 相同。`install-script.yml` 在 macOS 27 上通过 | 2026-11-06 |
| 0.1.7 发布 | ✅ 公开仓库 `v0.1.7`（`4bbc940`）；线上 zip 校验和通过、满足 0.1.6 的证书要求；测试版假装 0.1.6 用应用内更新器真的装上线上 0.1.7，可执行文件和线上包哈希相同。没跑会操作鼠标键盘的自检（快捷键、拖动排序等） | `update.log`、`updatetest.json`（`offered:0.1.7`、`sigcheckAccepted:true`） |
| 快捷键打开收纳条 | ✅ 真实按键 ⌃⌥B 打开，收纳条成为键盘焦点，前台应用不变 | `keyboardtest.json`：`openedByShortcut`、`stripIsKey`、`frontAppStillFront` |
| 键盘导航 | ✅ 打开即选中第一项；→ 1、←← 绕回 4；Esc 先清搜索再关闭 | `selectionAfterOpen:0`、`selectionAfterRight:1`、`selectionAfterTwoLeft:4`、`queryClearedByEsc`、`closedByEsc` |
| 搜索 | ✅ 输入 "ifa" 只剩 iFan 且被选中；⌫ 删一字；无匹配显示「没有匹配的项目」 | `matches`、`searchFoundTarget`、`queryAfterDelete:"if"`、`noMatchCount:0`；![搜索](images/shelf-search.png) |
| 自定义快捷键 | ✅ 改成 ⌃⌥⌘Y 后真实按键能打开、旧的 ⌃⌥B 失效；测试后恢复 ⌃⌥B | `openedByCustom`、`oldShortcutIgnored`、`restoredDisplay`；8 组组合各按一次均打开 1 次（`hotkeyprobe.json`） |
| 放不下的图标 | ✅ 把 5 个隐藏项临时全部显示：macOS 把有道收进 «，YoungBar 识别并列进收纳条；恢复后为空 | `overflowtest.json`：`overflowAllShown:[有道]`、`stripListsOverflow`、`restored`、`overflowAfter:[]` |
| 拥挤时的 ••• | ✅ 不再跟着被收进 « 的项跑到刘海下面；缩窄后停在 « 左侧 | ![拥挤的菜单栏](images/menubar-overflow.png) |
| 配置导入导出 | ✅ 导出 → 改一个选项 → 导入，模式、选项、顺序全部还原 | `configtest.json`：`passed:true` |
| 首次启动引导 | ✅ 新安装显示；老用户升级自动标记已看过；授权状态每秒刷新 | ![引导](images/guide.png) |
| 收纳条打开 | ✅ 21ms，不临时显示任何图标 | `shelfopen.json`：`openMs:21`、`revealedOnOpen:0` |
| 显示 → 自动收起 | ✅ | `selftest.json`：`appeared`、`autoHidden`、`goneAgain` |
| 测试后复原 | ✅ `itemModes`、`hiddenBundles` 与测试前备份相同；`barOptions` 只多了 `onboarded:1` | `defaults export` 前后对比 |

![通用（0.1.1）](images/general-0.1.1.png)

## 2.1 应用内更新（0.1.2，未发布）

| 项 | 状态 | 证据 |
|---|---|---|
| 已是最新 | ✅ 当前 0.1.1 对线上 0.1.1：显示「已是最新版本」 | `updatetest.json`：`state:upToDate` |
| 发现新版本 | ✅ 测试版假装 0.1.0：找到线上 0.1.1，显示更新说明 | `state:available`、`offered:0.1.1`；![更新](images/update-available.png) |
| 签名检查 | ✅ 本 app 通过；同一份 app 用 ad-hoc 重签后被拒 | `selfAccepted:true`、`sigcheckAccepted:false` |
| 端到端安装 | ✅ 下载 → SHA-256 → 解压 → 版本/签名检查 → 正常退出 → 脚本换 bundle → 重新打开；新进程 PID 不同，`build/YoungBar.app` 变成 GitHub 上的 0.1.1 发布包 | `update.log`：`installed 0.1.1 at …/build/YoungBar.app`；`strings` 无测试钩子 |
| 升级后权限 | ✅ 新版本照常隐藏图标（辅助功能授权保留） | 升级后菜单栏截图只剩常显项 |
| 更正 | 第一次端到端时卡在「正在安装」：在并发任务里直接调 `NSApp.terminate` 与 `applicationShouldTerminate` 的异步回复互相等待（`sample` 显示主线程停在 `-[NSApplication _shouldTerminate]` 的嵌套事件循环）。改为 run loop 上的 `perform` 后通过 | `sample` 输出；第二次 `update.log` |

## 2.2 用户反馈：多出一个 •••（2026-11-01，0.1.3）

小红书与交流群反馈「三个点和菜单栏图标重叠」「会多三个点 / 两个隐藏 logo」。

| 项 | 状态 | 证据 |
|---|---|---|
| 原因 | 控件是一块浮在菜单栏上的面板，下面垫着 YoungBar 自己的原生状态项（标题 `•••`）占位。有隐藏断言时 macOS 不绘制这个状态项；**没有要隐藏的项时**（新用户、隐藏的应用都没在运行）引擎撤掉断言，macOS 就把 `•••` 画出来，和浮动控件叠在一起 | `noassertiontest.json`：`assertionBare:false`，原生项 x 1037.5、控件 x 1035；![修复前](images/no-assertion-before.png)（爱心控件旁露出原生 `•••` 的点） |
| 修复 | 原生状态项改为空白占位（无标题，保留 accessibility label），只由浮动控件画图标 | `nativeTitle:""`；![修复后](images/no-assertion-after.png) 只剩一个控件 |
| 复现方式 | `YOUNGBAR_NOASSERTIONTEST=1`（可加 `YOUNGBAR_NOASSERTION_HOLD=秒`）：临时给引擎空模型，不改保存的模式，结束后恢复 | 两次运行均 `restored:true`，`concealedAfter` 与 `concealedBefore` 相同 |
| 单元测试 | 23 passed | `swift test --disable-sandbox` |

边界：本机控件图标是爱心；用户用的默认省略号没有单独截图，但原生项与控件位置的重叠关系相同。没有在拥挤（« 收走）的同时又无断言的状态下测过。

边界：只测了 `build/` 下、目录可写的情况；`/Applications` 里由非管理员用户运行（目录不可写）时会提示去 GitHub 手动下载，没有实测。下载中途取消没有实测。

## 2.3 0.1.4（2026-11-01 已发布）

> [Release v0.1.4](https://github.com/51younglowkey/youngbar/releases/tag/v0.1.4)：`YoungBar-0.1.4.zip` + `.sha256`（SHA-256 `7f6803b1…`）。端到端：测试版假装 0.1.3 → 找到 0.1.4 → 下载、校验、安装、重新打开（新 PID）；`build/YoungBar.app` 的可执行文件与发布包逐字节相同，无测试钩子，`YoungBar Local Signing` 签名；升级后菜单栏正常隐藏。证据：`updatetest.json`、`update.log`。

> 本节取代第 2 节里「快捷键打开收纳条」「搜索」「自定义快捷键」三行：默认快捷键已不是 ⌃⌥B，搜索已移除。

| 项 | 状态 | 证据 |
|---|---|---|
| 自动检查更新 | ✅ 启动 10 秒后、之后每天一次查 GitHub；假装 0.1.2 时找到 0.1.3：右键菜单第一行「有新版本 0.1.3，点此更新…」，控件提示文字也写明，**不弹窗、不自动安装**。始终开启，设置里没有开关。**更正**：第一版在 ••• 右上角加了圆点，用户要求去掉，只保留菜单行 | `autoupdatetest.json`：`found:0.1.3`、`menuTop`、`windowOpened:false` |
| 默认快捷键：连按两下 ⌘ | ✅ 真实按键连按两下 ⌘ 打开收纳条（键盘焦点在收纳条，前台应用不变）；⌘ 后接 ⌘⇧、两次间隔 0.7 秒都不触发；改成 ⌃⌥⌘Y 后能打开、⌘⌘ 失效；测试后恢复 | `keyboardtest.json`：`passed:true`、`defaultDisplay:"双击 ⌘"`、`commandShiftIgnored`、`slowTapsIgnored`、`doubleCommandIgnoredAfterChange`；另一个进程发出的 ⌘⌘ 也能打开（截图） |
| 设置里录快捷键 | 🟡 可以录组合键，或连按两下 ⌘ / ⌥ / ⌃；连按的识别逻辑有单元测试，**设置窗口里真的录一次没有实测** | `DoubleTapDetectorTests` 5 项 |
| 去掉搜索 | ✅ 收纳条里打字不再筛选；Esc 直接关闭 | `typingIgnored:true`、`closedByEsc:true` |
| 数字键 1–9 | ✅ 前 9 个图标标出数字；按数字直接打开（ChatGPT 菜单在收纳条旁弹出）；超过图标数的数字只响一声 | `digitPressed:true`（`digitTarget: codex`）、`digitPastEndIgnored:true`；![数字](images/strip-numbers.png) |
| 收纳条里拖动排序 | ✅ 真实鼠标把第一个拖到最后：收纳条和保存的顺序都跟着变，菜单栏没有任何图标被显示；测试后恢复顺序 | `shelfdragtest.json`：`stripReordered`、`savedOrderFollows`、`nothingRevealed`、`orderRestored` |
| 新图标自动收纳（默认关） | ✅ 打开选项后，把 State 当作新图标：自动设为隐藏并收进收纳条，提示「新图标已放进收纳条：State」；第一次运行（没有保存过顺序）不会触发；Apple 的图标不受影响；测试后恢复 | `autohidetest.json`：`modeAfter:1`、`concealed`、`inStrip`、`shownAgain`、`restored` |
| 更新内容窗口 | ✅ 从 0.1.3 升到 0.1.4 后第一次启动自动弹出；按「新增 / 优化 / 移除 / 修复」分区、每条一句短话，不含安装命令和校验；••• 菜单「本次更新内容…」可再打开；新安装不弹 | 真实启动截图；`extrastest.json`：`whatsNewShown`、`notesHaveNoInstall`；![更新内容](images/whats-new-0.1.4.png) |
| 更新后先走引导 | ✅ 模拟从 0.1.3 升级（`lastLaunchedVersion=0.1.3` 后启动）：先弹出使用引导，授权那步显示「已授权」；点「完成」（Finder 在前台时一次真实点击就生效）后接着弹出更新内容。引导第 3 步改为「或连按两下 ⌘」 | ![引导](images/guide-after-update-0.1.4.png) |
| 旧版更新窗口 | ✅ 中英分隔改为单独一行 `# English`：0.1.2/0.1.3 的更新窗口会把发布说明原样显示，隐藏注释会露出来，标题则显示为干净的「English」 | 单元测试 `picksTheReadersLanguage` |
| 新功能引导 | ✅ 更新内容页点「了解新功能」进入 5 页引导（连按两下 ⌘ / 数字键 / 拖动与右键 / 新图标自动收纳 / 更新提示与反馈），每页有跳过、上一步、下一步；第 1 页真的连按两下 ⌘ 后显示「成功打开了收纳条」；第 4 页的开关直接改设置 | `extrastest.json`：`tourSteps:5`、`tourSawShortcut:true`；![引导](images/update-tour-0.1.4.png) |
| 中英文 | ✅ 更新日志一个文件两段（单独一行 `# English` 分隔；不用隐藏注释，因为 0.1.2/0.1.3 的更新窗口会把它原样显示出来），更新内容和新功能引导跟随 **YoungBar 设置里的语言**，和前面的使用引导一致。**更正**：第一版跟随系统语言，本机系统首选 en-GB 而 YoungBar 设为中文，同一次更新里使用引导是中文、更新内容是英文，用户要求统一 | 本机（YoungBar 设为中文）更新内容显示中文；单元测试 `picksTheReadersLanguage`；![英文](images/whats-new-0.1.4-en.png) |
| 复制诊断信息 | ✅ ••• 菜单一项：复制 8 行纯文本（版本、macOS、机型、屏幕/刘海、权限与隐藏状态、快捷键、控件位置、各状态图标名单）并弹窗显示内容 | `extrastest.json`：`reportLines:8`、`report` |
| 收纳条图标右键 | ✅ 菜单列出另外两种状态和「在设置中调整…」；选「始终隐藏」后该图标离开收纳条；测试后恢复 | `menuTitles`、`modeAfterMenu:2`、`leftStrip`、`restored` |
| 数字显示开关 | ✅ 「图标下方显示数字」默认开，**点击 •••、悬停、快捷键打开都显示**；关掉后数字键照样能打开。**更正**：第一版只在快捷键打开时显示，用户点击打开看不到数字（用户报告） | `keyboardtest.json`：真实点击控件 `clickOpened`、`clickNumbersShown`、`clickStripIsKey`、真实 Esc `clickClosedByRealEsc`；![点击打开](images/strip-numbers.png) |
| 设置精简 | ✅ 去掉：点击 ••• 方式（「在菜单栏中展开」会重影，已删除该模式）、始终显示收纳条、点击空白处展开、放不下的图标进收纳条（固定开）、自动收起秒数（固定 20 秒）、主题应用范围（固定全部）、右键菜单「左键显示菜单」、自动检查更新开关、刷新列表按钮；权限行只在未授权时显示。通用页分为：基本 / 收纳条 / 关于 | ![通用](images/general-0.1.4.png) ![外观](images/appearance-0.1.4.png) |
| 设置页顺序 | ✅ 侧栏改为 菜单栏 / 外观 / 通用；每次打开设置先显示菜单栏页（窗口已开着时只是拿到前台，不换页）；未授权时授权按钮在菜单栏页顶部。**未授权状态没有实测**（需要撤销权限） | 从收纳条齿轮真实点开：![菜单栏页](images/menubar-page-0.1.4.png) |
| 启动后 ••• 位置 | ✅ **修复**：刚启动时 ••• 被放在隐藏图标左边（x≈1099），图标约 2 秒后隐藏，但 ••• 要等下一次空闲刷新（约 6 秒）才移到旁边，这段时间点它原来的位置没反应。现在第一次隐藏后马上重新定位：约 2 秒就到位，启动 3 秒后点击能打开收纳条 | 每 0.5 秒记录控件窗口位置：修复前 6.1 秒到位，修复后 2.1 秒；启动 3 秒后真实点击截图 |
| 全面检查（2026-11-01 05:00–05:13） | ✅ 读完整个 0.1.4 差异后修了 5 处：① ⌘ 点击两次（Finder 多选、点链接）会被当成连按两下 ⌘ → 鼠标按下和滚动也会重置；② 授权前装好的监视器收不到按键 → 授权后第一次刷新重新注册；③ 开着「悬停打开」时，悬停打开后紧接着点击会把收纳条关掉（0.1.4 之前就有）→ 悬停打开后 1.5 秒内的点击不关；④ 忙的时候出现的新图标会漏掉自动收纳 → 先保存再排队应用；⑤ 删掉搜索留下的注释和无用变量。另外：载入时丢弃已废弃选项的旧值 | 下行自检 |
| 自检全套 | ✅ selftest、conceal、pinned、shelfopen、gear、about、hotkey（改为按当前快捷键）、keyboard（新增 ⌘ 点击不触发、真实点击打开）、extras、autohide、shelfdrag、noassertion、overflow、config、menu、order、hotkeyprobe、bulk、interaction、autoupdate、settingsui（真实鼠标）全部通过。**更正**：第一轮整批跑时 selftest / shelfopen / config / conceal 各失败过一次，单独重跑都通过：shelfopen 把前一个测试留下的 20 秒显示算了进去（已改为只算打开时新增的）；config 是旧选项键在导入后消失（已在载入时清理）；selftest、conceal 是前一个测试留下的显示项，未改代码。interaction 的 `concealedAfterTest:false` 是 0.5 秒时检查太早，随后截图确认已隐藏 | 各 `*.json`；`defaults export` 前后对比：图标模式与顺序一致，只多了 4 个显式的「显示（0）」和少了 3 个废弃选项键 |
| 单元测试 | 31 passed | `swift test --disable-sandbox` |
| 测试后复原 | ✅ 键盘测试前后 `defaults export` 只差 `sessionActive`（运行标记） | diff |

边界：老用户如果从没改过快捷键，升级后默认从 ⌃⌥B 变成连按两下 ⌘（改过的保留）。数字键之外的拖动只在 3 个图标、收纳条不滚动时测过。自动收纳只用「假装新图标」测过，没有真的装一个新应用。去掉的选项：老用户之前存的值会被忽略（例如开过「始终显示收纳条」的人升级后不再常开）。`YOUNGBAR_SETTINGSUITEST`（真实鼠标走设置窗口）本轮没有重跑。

## 2.4 0.1.5（2026-11-04 已发布）

> [Release v0.1.5](https://github.com/51younglowkey/youngbar/releases/tag/v0.1.5)：`YoungBar-0.1.5.zip` + `.sha256`（SHA-256 `5ea54fe852d925d94b5d916eb135067016f0e596d45a8e04c8f09d5b7dd64e38`），tag 指向 `e31b540`，`releases/latest` 指向它。签名 `Authority=YoungBar Local Signing`，满足 0.1.4 发布包的 designated requirement；`strings` 里没有 `*TEST`。端到端：测试版假装 0.1.4 → 找到 0.1.5 → 下载、校验、安装、重新打开（新 PID）；`build/YoungBar.app` 的可执行文件与发布包的 SHA-256 相同（`1d61ba04…`），没有测试钩子；`update.log` 记了这次安装；defaults 与备份无差异。公开仓库 [CI](https://github.com/51younglowkey/youngbar/actions/runs/41936556967) 和发布事件触发的 [安装检查](https://github.com/51younglowkey/youngbar/actions/runs/41936560897) 都通过（推 tag 触发的那次安装检查显示 cancelled，其余两次通过）。

> 下面先是云端开发时的记录，再是 Mac 上的两轮清单结果。

> 在云端 Linux 机器上做的：**跑不了 app，也没有你的 Mac**。证据只有两种：
> ① YoungBarCore 单元测试 **70 passed**（Linux 上 Docker `swift:6.4-noble`，和 CI 的 macOS 上都跑）；
> ② GitHub Actions `xcode-27`（macOS 27.0.1 / Xcode 27.1 / Swift 6.4）**编译通过**：调试版、测试版、正式版打包和 `Scripts/verify.sh`；同一种机器上 install.sh 装线上 0.1.4 通过（`install-script.yml`）。
> 下表的「状态」除了纯逻辑和安装脚本都是 🟡：代码与编译有证据，**真机行为没有证据**。发布前按表末的清单在 Mac 上跑一遍。
> 例外：「••• 掉到菜单栏下面」一行是之后在作者的 Mac 上测的，证据写在那一行。
> **更新（2026-11-04）**：清单已在作者的 Mac 上跑过，结果见表末「清单结果」，以那张表为准；下表的 🟡 是云端当时的状态，没有逐行改。

| 项 | 状态 | 证据 / 怎么验 |
|---|---|---|
| ••• 掉到菜单栏下面（小红书用户反馈，0.1.4） | ✅ 本机真机通过：安装时按菜单栏高度居中；每次刷新再按旁边第一个图标的竖直中心对齐（只在图标确实在这块屏的菜单栏里时）。**原因是推断**：用户机器上没拿到诊断，本机 0.1.4 没复现，所以用户那边是否解决要等反馈。只在本机测过（有刘海的内建屏、单屏、1800×1169、菜单栏 40 点、系统深色）；外接屏、多显示器、菜单栏自动隐藏、全屏、系统浅色都没测。之前的记录见 JOURNAL | 2026-11-04 移植到 ControlPanel.swift 后重跑。`YOUNGBAR_CONTROLYTEST=1`：`controlytest.json` 人为下移半个菜单栏（中心 19→39），一次刷新后回到 19，图标中心 19.5，`levelAfter:true`；菜单栏截图平齐。同一控件回归 `YOUNGBAR_APPEARANCETEST=1`：`appearancetest.json` `passed:true`、`controlIgnoresSetting:true`、`restored:true`，三步 `control == bar` 都是 dark，YoungBar 选浅色时 ••• 仍是 dark；菜单栏截图一致 |
| ••• 跟随菜单栏外观（Issue #4 的一黑一白） | 🟡 控件面板取 YoungBar 状态项按钮的外观（状态栏窗口），不再跟 YoungBar 自己的「外观」设置；每次刷新、切换深浅色、改外观设置时同步 | `YOUNGBAR_APPEARANCETEST=1`：`steps` 里每步 `control == bar`，`controlIgnoresSetting:true`；加 `YOUNGBAR_APPEARANCE_HOLD=3` 时每步 `screencapture -x -R <controlFrame>` |
| 收纳条为空时收图标进来 | 🟡 打开时一个都没有：上面一行说明，下面列出菜单栏上能收的图标（变暗带 ＋），点一下设为隐藏、收纳条不关，可以连续点；都收完或没有可收的时显示「去设置里选择」 | `YOUNGBAR_EMPTYSHELFTEST=1`：`adding`、`inStripAtOnce`、`concealed`、`stillOpen`、`restored`、`alphaAfterOpen:1`；单元测试 `ShelfContentsTests` |
| 设置里标「放不下」 | 🟡 被 « 收走或在刘海下的「显示」图标在菜单栏页标出 | `YOUNGBAR_OVERFLOWTEST=1` 新增 `settingsMarksOverflow:true` |
| 收纳条淡入 | 🟡 约 0.1 秒、手动四步（不依赖 `animator()`），减少动态效果时不淡入 | `YOUNGBAR_SHELFOPENTEST=1` 新增 `alphaAfterFade:1` |
| 新启动的应用（EngineSync） | 🟡 用 KVO 盯 `runningApplications`（只有菜单栏图标的应用不一定发启动通知），启动/退出时把运行中的应用告诉引擎并重新应用布局；设为「显示」（或第一次见）的应用有菜单栏图标却没出现（隐藏生效时 macOS 会把新注册停在屏幕外）就开一次接纳窗口（隐藏的图标闪一下）；设为「隐藏」的应用不在启动时开，等第一次从收纳条点它时再开；这次没等到图标的应用本次运行不再试。读取引擎事件，断言被撤或激活失败时重新应用（最多 10 秒一次；同一布局两分钟内三次仍不行就停，直到布局改变）。这些后台工作用 `syncing`，不挡点击和快捷键 | `YOUNGBAR_LAUNCHTEST=<一个菜单栏小工具的 bundle id>`：`holdsAssertion:true` 时 `onBarAfterLaunch` 与模式一致；隐藏一个图标后真的退出再打开一个带图标的应用，看图标是否回来、是否闪了一下 |
| 单独显示的图标都会收回 | 🟡 设置里排序后、点开收纳条图标 20 秒内改显示方式、导入配置、「全部显示」后「全部隐藏」——都改成配对的 `conceal(items:)` / `conceal(releasing:)` | `YOUNGBAR_SETTINGSUITEST=1`（排序）后把那个图标设为隐藏应能藏住；`YOUNGBAR_BULKTEST=1` |
| 「全部隐藏」 | 🟡 只藏应用图标（不藏 Wi-Fi、电池等）、藏起来的在收纳条里、不会被之后的重新应用悄悄撤销 | `YOUNGBAR_BULKTEST=1`；右键 ••• →「全部隐藏」后打开收纳条 |
| 导入配置的快捷键校验 | ✅（纯逻辑）不合法的快捷键数值不再导致导入和之后每次启动闪退；被占用时保留原快捷键；不导入/导出本机的图标间隙 | 单元测试 `SavedShortcutTests` |
| 收纳条与 ••• 的细节 | 🟡 •••不抢键盘焦点；悬停打开不接管键盘；被 « 收走的系统图标点了提示而不是点空；只塞到新弹出的窗口下面；原地打开后快速选菜单也会关；打开菜单时收纳条变宽不跳；重建保留滚动位置 | `YOUNGBAR_KEYBOARDTEST=1`、`YOUNGBAR_INTERACTIONTEST=1`、`YOUNGBAR_CONCEALTEST=1` |
| 设置细节 | 🟡 向右排序被拒也显示成功 → 改为按位置检查是否真的挨着目标（一个应用有几个图标时取离目标最近的那个）；忙时的点击不丢（同一行以最后一次为准）；中间有带锁项目时往右移不再变成往左；移除自定义图片不改动已选符号；菜单栏页显示操作结果；切语言清掉旧提示；「设备控制与数据访问」统一叫法 | `YOUNGBAR_SETTINGSUITEST=1`；单元测试 `MoveLandingTests` |
| 启动与更新流程 | 🟡 新安装跟随系统语言（老用户不变）；0.1.0/0.1.1 升级上来也走引导和更新内容；版本号在第一次刷新后才记下；新功能引导按准确版本匹配（0.1.5 三页）；登录项需要批准时提示并打开设置；自动检查失败一小时后重试 | 单元测试 `PreferredLanguageTests`；模拟升级：`defaults write studio.wuyiyang.youngbar lastLaunchedVersion 0.1.4` 后启动 |
| 更新器 | 🟡 不装比本机系统要求更新的版本；换包脚本保留旧版直到新版打开成功；等退出 10 分钟；下载中再点不重来；清理临时文件；package.sh 无证书时不打包 | `YOUNGBAR_UPDATETEST=1` + `YOUNGBAR_UPDATE_PRETEND_VERSION=0.1.4 YOUNGBAR_UPDATE_INSTALL=1`（发布 0.1.5 之后）；`make package` 在没有证书的环境应失败 |
| 安装脚本（install.sh） | ✅ 先解压、检查新 app，再动已安装的那份；ad-hoc 包不装；已安装的是作者签名时要求同一证书 | CI `install-script.yml`，macOS 27、从没见过作者证书的机器：全新安装线上 0.1.4 并启动、覆盖更新、ad-hoc 包被拒且已装的那份不动、ad-hoc 副本不满足已装那份的 designated requirement。退出正在运行的 YoungBar（AppleScript）那一段没测 |
| 安装脚本：系统低于 27 先退出 | ✅ 下载之前读 `sw_vers -productVersion`，主版本低于 27 或读不到时，用中英文说明「只支持 macOS 27 及以上（Apple 芯片）」后退出，不下载、不改动。真的旧系统没有试过（手头没有），macOS 27 上是用假的 `sw_vers` 扮演 26.3 | `install-script.yml` 在私有仓库 main 上（[run 7](https://github.com/51younglowkey/youngbar-dev/actions/runs/41928879110)，macOS 27 机器）：新脚本全新安装、覆盖更新线上 0.1.4 都通过；假装 26.3 时输出中英文提示、假的 `curl` 没被调用、已装那份可执行文件的 SHA-256 不变、YoungBar 仍在运行；ad-hoc 包和别的签名照旧被拒。2026-11-04 在 Linux 上用假的 `sw_vers` 和 `curl`，dash 与 bash --posix 各跑一遍：12.4、15.7.1、26.3、`abc`、没有 `sw_vers` 都在调用 curl 之前退出（退出码 1）；27.0、27.1、28.0 通过检查、走到 curl；按 README 的 `cat install.sh \| sh` 方式结果相同 |
| 自检本身 | 🟡 menutest / concealtest 收回显示的图标、恢复原模式；spacingtest 写回本机原值；临时模式只在内存里 | 跑完各自检后 `defaults export studio.wuyiyang.youngbar` 与之前对比 |
| 代码整理 | ✅ main.swift 1507 行拆成 main / ControlPanel / Shelf / LayoutActions / SettingsBridge / EngineSync；拆分时逐行核对没有丢行 | CI 编译通过 |

**没有处理（审查报告里提到，留给以后）**：
- 全屏空间里菜单栏隐藏时，••• 浮在应用上面（0.1.4 起就这样）。这一轮试过去掉 `.fullScreenAuxiliary`，复审指出那样全屏时就没有任何可点的地方（隐藏生效时 macOS 不画 YoungBar 自己的状态项），已撤回；要在真机上找到判断「全屏菜单栏是否滑下」的办法再做。菜单栏设为「自动隐藏」时同理。
- **更正（2026-11-11，未发布）**：上面这条已处理。窗口服务器能说出一块屏当前是不是全屏空间（`SLSSpaceGetType` 为 4，普通桌面为 0）；全屏时 ••• 跟菜单栏一起收起（透明、不接鼠标），鼠标到屏幕顶部菜单栏那一条、或收纳条开着时回来。本机实测（刘海内建屏、单屏）：一个自带的全屏探针窗口，读 ••• 窗口的不透明度，窗口 1 → 全屏鼠标在中间 0 → 鼠标到顶部 1 → 移开 0 → 退出全屏 1。没测：外接屏、多显示器、全屏时从 ••• 真点开收纳条、快捷键打开；菜单栏设为「自动隐藏」不是全屏空间，仍是老样子。窗口服务器的 Menubar 窗口在全屏时照样报在原位，不能用来判断。
- 收纳条里「没显示出图标的占位」（小红书用户反馈，0.2.0）：**原因是推断**，没拿到用户的诊断。找不到应用路径时原来画一个空心圆角方框（`app` 符号），看上去就是空位；现在先用运行中进程的图标，再不行用带问号的实心图标，任何情况下都不为空。只过了构建，本机没有能复现的应用。
- 启动时让已经在运行的另一个 YoungBar 先退出（2026-11-11，未发布）：`takeOverFromOtherCopies`，请它正常退出（它会先放回图标），最多等 20 秒。本机实测：旧进程运行时用 `open -n` 起临时目录里的一份新构建，2 秒内只剩新进程，`events.log` 记 `another YoungBar was running; it quit before this one started`，没有走崩溃恢复；测完登录项记号和主目录的 app 已放回。起因是小红书用户「0.1.6 更新 0.2.0 … 无法打开 -47」：**-47 本身没复现、原因不明**，这一条只是堵住「手动换包后同时跑两个」的可能，不能说修了 -47。本机上换包后直接 `open` 只是激活旧进程，没有起第二个。
- 全屏时真点 •••（2026-11-11，0.2.1-beta.1 构建，刘海内建屏单屏）：全屏探针窗口里鼠标到顶部，••• 不透明度 0→1；真实鼠标点它，收纳条窗口出现（374×40，在 ••• 下方）；鼠标移回屏幕中间，收纳条和 ••• 都还在；点外面，收纳条关、••• 回到 0；退出全屏回到 1。
- **更正（2026-11-22，未发布）：全屏只看桌面类型会误判**。公开仓库 issue #10（0.2.1-beta.1）：「软件自身图标不显示，占位处点击会闪出折叠的图标」，没附诊断。本机复现了「桌面类型误报 4」时的样子：测试版加 `YOUNGBAR_PRETEND_FULLSCREEN=1`，普通桌面上鼠标不在菜单栏时 ••• 完全看不见，移上去才出现（截图）。用户那台机器是不是这个原因**没有证据**。改法：类型是 4 之外，还要这块屏最前面的普通窗口所属的应用说它有 `AXFullScreen` 的窗口，才收起。先试过「有窗口铺满整块屏」，不行：刘海屏上全屏窗口从刘海下面开始，和普通桌面上铺满的窗口一样，••• 又浮在全屏应用上（截图）。本机实测（刘海内建屏单屏，全屏探针窗口）：全屏鼠标在中间看不见 → 鼠标到顶部出现 → 移开看不见 → 退出全屏出现；`PRETEND_FULLSCREEN=1` 时普通桌面上一直可见，`events.log` 记 `full-screen desktop type, but the front window is not full screen: stays`。退出全屏的动画里会有一秒左右记成 stays，无害。诊断报告的 ••• 行加了不透明度、「全屏，已收起」、不接鼠标、桌面类型（不是 0 时）：**只过了构建，没看过实际文本**。没测：外接屏、分屏全屏、全屏视频。
- **更正（2026-12-02，未发布）：••• 只在原生全屏时跟菜单栏收起，别的收起方式没管**。小红书用户（0.2.3）：全屏的应用里菜单栏那里还有东西（举例 IINA）；系统设成自动隐藏菜单栏后 ••• 也还在（后一条 0.2.1 的说明里写过没处理）。本机复现（macOS 27.0.1，刘海内建屏单屏，0.2.3）：探针窗口用 `presentationOptions` 让菜单栏自动隐藏，••• 不透明度一直是 1，独自浮在画面上（截图）；IINA 1.4.4 打开「旧式全屏」就是这种方式（实测 `currentSystemPresentationOptions` 为 5，桌面类型 0，没有全屏空间）。IINA 默认的原生全屏在 0.2.3 上是好的；那位用户用的是哪一种**没有证据**。量到的：① 不进全屏空间的隐藏，窗口服务器把菜单栏窗口从屏幕列表里拿掉，滑下时重新出现、位置从 -39 到 0；② 全屏空间里菜单栏窗口一直在列表里，透明度、变换都不变（和 11-11 的结论一致）；③ 只问 MenuBarAgent 时钟那个位置有没有东西（`AXUIElementCopyElementAtPosition` 传它的应用元素），两种情况都是菜单栏画着答图标、收起答 -25208，比菜单栏本身晚不到 0.1 秒；Apple 自己的图标每次约 0.8 毫秒，第三方图标 20–30 毫秒，空白处永远答没有；④ 原生全屏时 `currentSystemPresentationOptions` 是 0，MenuBarAgent 的窗口在窗口列表里始终标成不在屏幕上，图标的 AX 位置收起时也不变：这三个用不了。改法（`BarPresence`，纯逻辑在 YoungBarCore；`ControlPanel.syncBarActivity`）：菜单栏可能收起时（全屏空间 / `_HIHideMenuBar` / 前台应用隐藏菜单栏）问 MenuBarAgent，••• 跟着它的回答走；「没有」只在同一个图标答过「有」之后才算数，否则退回旧信号（桌面空间看菜单栏窗口，全屏空间看前面窗口的 `AXFullScreen` 加鼠标）。单元测试 161 passed（新增 17 条 `BarPresenceTests`）。真机（测试版，最后在正式版上又跑了一遍第一种）：
  - 探针窗口：应用让菜单栏自动隐藏：菜单栏消失后 0.1 秒内 ••• 不透明度 0，鼠标到顶边、菜单栏滑下后 0.2 秒回到 1，移开后跟着回 0，探针退出回 1；应用完全隐藏菜单栏：一直 0，退出回 1；原生全屏：同样跟随（现在比菜单栏晚 0.2 秒收起，以前是鼠标一离开那一条就收）。
  - IINA 1.4.4 放测试视频：原生全屏、旧式全屏（临时写 `useLegacyFullScreen`，测完删回未设置）都跟随。截图：修之前 ••• 浮在画面上；修之后顶部全黑，鼠标到顶才连同菜单栏一起出现。
  - 菜单栏滑下后用真实鼠标点 •••：收纳条窗口出现（414×40），鼠标移到收纳条上两者都还在，点外面后收纳条关、••• 回到 0，探针退出回 1。
  - 退路：`YOUNGBAR_PRETEND_SILENT_AGENT=1` 时两种探针仍然跟随，`events.log` 记 `by the bar's window` / `by the front window and the pointer`。
  - 不该收的时候：`YOUNGBAR_PRETEND_AUTOHIDE=1`、`YOUNGBAR_PRETEND_FULLSCREEN=1`（issue #10 那种），以及各自再加 `SILENT_AGENT`，普通桌面上 ••• 不透明度一直是 1。
  - 新自检 `YOUNGBAR_BARHIDETEST`：`passed:true`（两部分，••• 在菜单栏滑下后 0.09–0.13 秒跟上）；加 `SILENT_AGENT` 第一部分通过。回归：`YOUNGBAR_SELFTEST`、`YOUNGBAR_SHELFOPENTEST` passed；`YOUNGBAR_EXTRASTEST` 恢复成功，诊断里 ••• 行多了「菜单栏: menu bar set to hide itself: goes with the bar, by what MenuBarAgent has at its icons」（配 `PRETEND_AUTOHIDE` 看的）。`make verify` 通过，正式包里 `PRETEND` / `BARHIDETEST` 0 处。
  - 测完：`itemModes` / `barOptions` / `hiddenBundles` 与备份一致；`itemOrder` 里 Mustop 和 iBar Pro 的位置在多次退出重开中被改过（已知现象），已从备份写回，重开后一致。IINA 的播放历史里留下一条测试视频（文件在临时目录）。
  - **没测**：系统设置里真的把「自动隐藏和显示菜单栏」设为「始终」/「仅在桌面上」（要改系统设置；`_HIHideMenuBar` 在 macOS 27 上是不是还这样用，是按本机全局域里有这个键推断的）；设为「永不」时的全屏（菜单栏留着，按逻辑 ••• 也留着，以前会被收起：只有单元测试）；外接屏、多显示器（非活动栏上 MenuBarAgent 答不答不知道，答不出就走旧信号）；分屏全屏；浏览器里的全屏视频。
  - 另外看到、没处理：用 `open -n` 换新构建时，有一次 `takeOverFromOtherCopies` 等满 20 秒才继续（`another YoungBar was running and did not quit within 20 s`），而旧进程 9 秒内已经退出（`pgrep` 只剩新进程）：`NSRunningApplication.isTerminated` 没跟上。
- **FAQ 第 7 条改成按安装位置（2026-12-02，未发布）**：`docs/FAQ.md` 第 7 条还是 0.2.0 的说法（系统看签名、想让图标回来就换 Apple 签发的证书），和 0.2.3 的结论相反，0.2.3 发布时漏改。现在写的是：系统只认装在「应用程序」文件夹里的应用，把应用拖进去再打开。公开仓库上的那份要等下次发布才跟着更新。同时清点了 GitHub 上的 issue：账号下 20 个仓库只有公开仓库有，开着的是 #10（11-22 回复过，对方没再回）和 #11（没有回复过）。作者决定两个都回复并关闭：2026-12-02 17:24 UTC 用作者账号发出（#11 说明原因是应用不在「应用程序」文件夹、怎么移过去；#10 说明 0.2.1 之后的版本都带着修改，有问题回复就重开），两个都按「已完成」关闭。发出去的原文在 `drafts/issue-11-reply.md`、`drafts/issue-10-followup.md`。#10 的原因始终没有得到对方确认。公开仓库一共只有 3 个 issue，另一个是已关闭的 #4：当时回复说颜色的修改「在下一版」，0.1.5 发布后没有回去说；问过作者，决定不补（草稿留在 `drafts/issue-4-followup.md`）。
- **更正（2026-12-02）：系统的「自动隐藏和显示菜单栏」实测过了**（上面「没测」的第一项）。作者同意后，用 System Events 把这个系统设置打开了约 20 秒（`autohide menu bar of dock preferences`；全局域的 `_HIHideMenuBar` 随之变成 1，`currentSystemPresentationOptions` 变成 4，对这个键的推断成立），跑的是正式版构建：菜单栏消失后 0.1 秒 ••• 不透明度 0；鼠标到顶边 0.1 秒后 ••• 和菜单栏一起回来；真实鼠标点 •••，收纳条窗口出现（414×40）；点外面后收纳条关、••• 回到 0；关掉设置后 0.1 秒内回到 1。测完设置改回关闭，`_HIHideMenuBar` 回到 0。设为「永不」时的全屏、外接屏和多显示器、分屏全屏、浏览器全屏视频仍然没测。
- **0.2.4 已发布（2026-12-02 17:55 UTC，build 15，tag `v0.2.4` 在 `9b093e9`）**：内容是上面两条（••• 跟着菜单栏本身收起和回来；FAQ 第 7 条更正）。发布前：单元测试 161 passed、`make verify`；测试版 `YOUNGBAR_SELFTEST` passed、`YOUNGBAR_BARHIDETEST` passed、`YOUNGBAR_EXTRASTEST` 恢复成功（更新内容 5 个区块、英文段先是「Fixed」、诊断首行 `YoungBar 0.2.4 (15)`）；正式包 `*TEST` / `PRETEND` 0 处，签名 YoungBar Local Signing，满足 0.2.3 的 designated requirement，包里的 `ReleaseNotes.md` 与 `docs/RELEASE-0.2.4.md` 相同。发布后：`releases/latest` 是 `v0.2.4`、不是 pre-release、两个附件齐全；下载回来的 zip 与 `.sha256` 一致、与本地 `dist/` 逐字节相同（`44c66cd2…`）；`YOUNGBAR_UPDATE_PRETEND_VERSION=0.2.3` 在 app 里提示 0.2.4、真的安装并重开（`update.log` 12:56:57 EST `installed 0.2.4`），重开后的可执行文件与发布包里的逐字节相同；前后 `itemModes` / `itemOrder` / `barOptions` / `hiddenBundles` 一致。CI：两个仓库 main 和 tag 的 CI 都通过；公开仓库的 `Install script`（tag 推送触发的那一轮）在 macOS 27 机器上全新安装到的是 0.2.4，覆盖更新和几项拒绝都通过；这次没有出现 release 事件触发的那一轮。公开仓库 main 这次一起带上了 0.2.3 之后只在 origin 的提交。
- **从收纳条点图标没反应（2026-12-11，未发布）**：小红书用户（0.2.4，macOS 27.2.1）：「收起的菜单无法弹出，需要重启才可以（之前版本也是）」，追问后是「想点击被收起来的软件，一直点，就是出不来」，附一张收纳条开着、两个第三方图标的照片，没有诊断。本机复现了「点了没反应」（macOS 27.0.1，刘海内建屏单屏，0.2.4，运行了一下午、中间睡眠唤醒过一次）：收纳条里的哔哩哔哩点了什么都不出来，收纳条原样开着；重启 YoungBar 后照样不出来。原因：第三方图标从收纳条点开走的是原地 `AXPress`（不显示、不动鼠标），哔哩哔哩的状态项对 `AXPress` 回 0（成功）、却什么都不做（外部探针直接按它：0.1 秒返回 0，没有任何窗口）；YoungBar 退出、图标回到菜单栏后真实点击会打开主窗口（1226×783）。以前 YoungBar 不看按下去有没有结果。用户那边「重启才可以」这一半**没有复现，是推断**：走原地按还是走显示后点击取决于那一刻图标的位置（离 ••• 远、比如应用重开后被 macOS 停在屏幕左下角时走点击，本机 iFan 就停在 (7,1157)），所以同一个图标有时能打开、有时不能；那位用户的两个应用是什么、是不是同一种原因，没有证据。改法（`pressShelfItem`）：原地按下后 1 秒内看有没有结果（这个应用的窗口或菜单出现或消失、它到了前台、按下被打开的菜单挡住超过 0.3 秒、键盘焦点到了它那里），都没有就改成显示后真实点击（系统图标那条路），并记下这个应用，本次运行里以后直接点击（`pressIgnoredBundles`）；「系统不显示」这类图标只能原地按，没结果只记日志。`events.log` 每次原地按都记一行（`pressed in place` / `press in place showed nothing … clicking it instead`）。真机（正式版和测试版各一轮，真实鼠标点 ••• 再点收纳条里的图标）：有道、ChatGPT、Claude、iFan、UU 远程、Mustop 都是 `pressed in place`，菜单或面板出来（截图）；哔哩哔哩第一次 `press in place showed nothing (AX 0); clicking it instead`，主窗口出来，第二次直接点击、没有 1 秒等待。回归：单元测试 161 passed、`make verify`；测试版 `YOUNGBAR_SELFTEST` passed，`YOUNGBAR_INTERACTIONTEST` 原地按开有道（`menuOpened:true`）。另外看到、不是这次带来的：显示后点击的图标 20 秒后收回时引擎会重建一次断言（`hide assertion torn down`），隐藏的图标在菜单栏上出现约 4 秒；0.2.4 显示停在屏幕外的 iFan 时一样。**没测**：macOS 27.2（本机 27.0.1）；外接屏。
- **更正（2026-11-27）：macOS 放不放行看的是应用在不在 `/Applications`，不是签名**（推翻第 295 行和上一条 0.2.2 的前提）。公开仓库 issue #11（0.2.2，附诊断）：Tendedero 落位 3 次、每次 2–4 秒后又不见，之后 `missing again, too often: kept in the strip`；同一份诊断里 YoungBar 认为它有 Apple 签名（`no Apple-issued signature` 只有 `com.quick.vpn`）。本机复现（官方 2.1.1，Developer ID、已公证）：从临时目录或 `~/Applications` 跑，和 issue 一样：`adopted after launch` 后 MenuBarAgent 的遍历里没有它，每分钟 `landed after going missing`，第 3 次后固定；引擎日志里它不在 concealable、放行名单 97 个包含它；退出 Stats 腾出空间也不出来（不是 «）。证据：`~/Library/Group Containers/group.com.apple.controlcenter/…/group.com.apple.controlcenter.plist` 的 `trackedApplications` 里，菜单栏图标的身份有两种：`bundle`（`/Applications` 里的，包括自签的 Maclean）和 `adhocBinary`（按可执行文件路径，`/Applications` 以外的：Tendedero、Developer ID 的 Codex Computer Use、Mustop、`build/` 里的 YoungBar）。实测：同一个 Tendedero 放进 `/Applications` 运行，图标在菜单栏上（截图）、40 秒以上遍历一直列着它、YoungBar 没再报丢失；**自签的 Mustop 放进 `/Applications` 也一直显示**（遍历 20 秒以上都在）。测完两个副本已删，Mustop 从 `~/Applications` 重开，YoungBar 的 `itemOrder` / `itemModes` / `hiddenBundles` / `barOptions` 与测试前备份一致，Tendedero 退出时把截图位置还原了。**当时没做**：代码按签名判断、`/Applications` 子文件夹没测（都在下一条补上）；`/System/Applications`（只有 Apple 自己的应用，YoungBar 本来就不查）、从 dmg 直接运行没测；`trackedApplications` 里身份什么时候更新（同一应用换位置后）没单独确认。
- **改成按安装位置判断（2026-11-27，随 0.2.3 发布）**：签名检查（`hasAppleIssuedSignature`）换成 `ShutOut.isInApplications`（应用的 `bundleURL` 解析符号链接后在 `/Applications/` 下，子文件夹也算）；`signatures` → `inApplications`、`checkSignatures` → `checkLocations`、`unsignedKeys` → `outsideKeys`，`ShutOut.fixed` / `parked` 的参数跟着改；设置里固定段的说明改成：把这些应用移到「应用程序」文件夹再打开。先测了子文件夹：自签的 Mustop 放在 `/Applications/YBTest/` 运行，隐藏生效时图标一直在菜单栏（截图、遍历 35 秒）。单元测试 144 passed（新增路径判断一条）。测试版真机：`YOUNGBAR_SHUTOUTTEST=studio.wuyiyang.mustop`（在 `~/Applications`）`passed`、`outside:true`、`fixedThroughout:true`、`knownAfter` 0.1 秒；自签、在 `/Applications`、设为隐藏的 Maclean 在设置里是普通的隐藏行（截图，以前会进固定段）；从临时目录跑 Tendedero 2.1.1：`adopted after launch` 后 2 秒 `outside /Applications`，11 秒后固定，没有再 `landed after going missing`。启动时认出的另外 5 个在外面的应用（State Tool、AdobeIPCBroker、FigmaAgent、Codex Computer Use、微信输入法）都没有菜单栏图标，不影响。测完 Tendedero、Maclean 已退出，`itemModes` / `itemOrder` / `barOptions` / `hiddenBundles` 与测试前备份一致，正式版已重编并重开。从 dmg 直接运行（`/Volumes/Tendedero/Tendedero.app`）同样：3 秒后 `outside /Applications`，随后固定；测完已退出、卸载 dmg。**没测**：应用运行中被移进 `/Applications`（YoungBar 按进程只查一次，要重开那个应用）。
- **0.2.3 已发布（2026-11-28 04:4x UTC，build 14，tag `v0.2.3` 在 `dc32c24`）**：内容只有上一条（按安装位置判断「系统不显示」）。发布前：单元测试 144 passed、`make verify`、`YOUNGBAR_SELFTEST` passed、`YOUNGBAR_EXTRASTEST` 恢复成功（更新内容 5 个区块、英文段先是「Fixed」）；正式包 `*TEST` 0 处，签名 YoungBar Local Signing，满足 0.2.2 的 designated requirement；测试中退出时 Mustop 在 `itemOrder` 里的位置被 `reconcileVisibleOrder` 改过，已从备份写回，重开后不再变。发布后：`releases/latest` 是 `v0.2.3`、不是 pre-release、两个附件齐全；下载回来的 zip 与 `.sha256` 一致、与本地 `dist/` 逐字节相同（`c601f772…`）；`YOUNGBAR_UPDATE_PRETEND_VERSION=0.2.2` 在 app 里提示 0.2.3、真的安装并重开（`update.log` 23:50:05 EST `installed 0.2.3`），前后 `itemModes` / `itemOrder` / `barOptions` / `hiddenBundles` 一致。公开仓库 main 这次一起带上了 0.2.2 之后只在 origin 的文档提交。issue #11 按作者要求不回复。
- **0.2.2 已发布（2026-11-27 03:57 UTC 前后，build 13，tag `v0.2.2` 在 `d399cf9`）**：小红书用户反馈从 GitHub 下的 Tendedero 进了「系统不显示」段。核对：Tendedero 2.0.0 / 2.1.1 发布包都是 Developer ID 签名、已公证、过 `anchor apple generic`；官方 2.1.1 在本机运行时 YoungBar 的检查返回 0，启动后 `adopted after launch` 落在菜单栏。那位用户是哪条路进去的**不知道**（没有诊断）。两处修改：① 签名检查只有 `errSecCSReqFailed`（ad hoc 和本机自签证书都返回 -67050，实测）和 `errSecCSUnsigned` 算没签名，其他失败按查不出来（算有签名）；② 证据路径对有签名的应用先 `setRunningBundles` 再开落位窗口，同一应用 10 分钟最多 3 次，不行才固定（`ShutOut.parked` / `Adoptions`，有单元测试）。② **没能在真机复现**：CodexBar 重开时不开落位窗口、连引擎都不通知，两次都 1 秒内自己回到菜单栏，从没进固定段。发布前：单元测试 143 passed、`make verify`、`YOUNGBAR_SELFTEST` passed、`YOUNGBAR_EXTRASTEST` 恢复成功；前后 `itemModes` / `itemOrder` / `barOptions` / `hiddenBundles` 一致；正式包 `*TEST` 0 处，签名 YoungBar Local Signing，满足线上 0.2.1 的 designated requirement。发布后：`releases/latest` 是 `v0.2.2`、不是 pre-release、两个附件齐全；下载回来的 zip 与 `.sha256` 一致（`37f21be8…`）；`YOUNGBAR_UPDATE_PRETEND_VERSION=0.2.1` 在 app 里提示 0.2.2、真的安装并重开（`update.log` 22:57:44 EST `installed 0.2.2`）。本机测试留下 Tendedero 的 defaults 域和 `itemOrder` 里的 `bundle:app.tendedero.Tendedero`。
- **0.2.1 正式版已发布（2026-11-22 22:50 UTC，build 12，tag `v0.2.1` 在 `ef47f19`）**：beta.1 的修复 + 上面这条全屏修复。发布前：单元测试 141 passed、`make verify` 通过；`YOUNGBAR_SELFTEST` passed；`YOUNGBAR_EXTRASTEST` 的诊断文本里 ••• 行有「不透明度 1.00」（上面「没看过实际文本」这一项已补）、更新内容 8 个区块、恢复成功；自检前后 `itemModes` / `itemOrder` / `barOptions` / `hiddenBundles` 一致；正式包里没有 `*TEST` 字样，签名 YoungBar Local Signing。发布后：`releases/latest` 是 `v0.2.1`、`prerelease:false`、两个附件齐全；下载回来的 zip 与 `.sha256` 一致（`7ce60922…`）；新 app 满足线上 beta.1 的 designated requirement；`YOUNGBAR_UPDATE_PRETEND_VERSION=0.2.1-beta.1` 在 app 里提示 0.2.1、真的安装并重开（`update.log` 22:51:51 `installed 0.2.1`），重开的是线上包。**没做**：issue #10 的用户那台机器上是不是这个原因，要等他试 0.2.1；`-47` 仍然原因不明。
- 0.2.1-beta.1 按「普通版本」发布（不标 pre-release），让 0.1.8 / 0.2.0 的用户在 app 里看到，见 `docs/RELEASING.md` 3.2。更新窗口、右键菜单行、提示文字里的「测试版，可以不更新」只过了构建：发布前没有线上的测试版可以对着测。更新后的「更新内容」窗口实测显示了开头那段「这是测试版，可以不更新」和三条改动。
- 0.2.1-beta.1 已发布（2026-11-11 18:19 UTC），发布后核对：`releases/latest` 返回 `v0.2.1-beta.1`、`prerelease:false`，两个附件齐全；下载回来的 zip 和 `.sha256` 一致（`a2e4f24d…`）；从线上 0.2.0 的 zip 取出它的 designated requirement，新 app 满足（同一证书）。**没做**：从一台装着 0.2.0 的机器在 app 里真的更新一次；`-47` 仍然原因不明。之后要跟一个 0.2.1 正式版。
- **更正上一条的「没做」**（2026-11-11）：从线上 0.2.0 在 app 里真的更新了一次。把发布页的 `YoungBar-0.2.0.zip` 解到临时目录运行（`events.log`：`launch YoungBar 0.2.0 (10)`）；后台检查后右键菜单第一行是「有新版本 0.2.1-beta.1，点此更新…」；点「检查更新…」，窗口标题「发现新版本 0.2.1-beta.1」，说明里有开头那段和 5 条改动；真实鼠标点「安装并重新打开」，3 秒内进程换了、磁盘上的版本变成 0.2.1-beta.1，`update.log`：`installed 0.2.1-beta.1`，`events.log`：`launch YoungBar 0.2.1-beta.1 (11)`，签名校验通过，更新后弹出「0.2.1-beta.1 更新内容」。测完退出临时副本，登录项记号、`lastLaunchedVersion` 写回，`itemModes` / `itemOrder` / `hiddenBundles` / `barOptions` 和备份一致。**看到的一个问题**：0.2.0 的更新窗口里，说明区内容比 200 点高一点，截图时开头第一行（「这是测试版，可以不更新…」）被顶部裁掉半行，要往上滚才看全；是不是一打开就这样没确认（截图在打开约一分半钟后）。
- 上一条的裁切已处理（2026-11-11）：更新说明里「优化」那一条并进「修复」，少一个小标题，发布页的说明也改了（zip 里带的那份还是两段，只在更新后的「更新内容」里看到，那个窗口够高）。再用线上 0.2.0 开一次更新窗口，打开后半秒截窗口：开头那段两行完整，5 条改动都在，不用滚动。没有点安装；测完现场和设置同样恢复、和备份一致。
- 收纳条拖动中途如果正好重建，这次拖动会丢；只保留了滚动位置。
- 换包失败只写在 `update.log`，下次启动不提示。
- `YOUNGBAR_DIAGNOSTICS=1` 时每次刷新逐项读 AX 位置（只影响开着诊断时的 CPU）。
- 自检收尾关窗口仍按「测试前屏幕上没有窗口」判断，不比较窗口号（gear / about 测试结束后现在会关掉自己打开的窗口）。
- 收纳条里调的顺序不会推到菜单栏上（这是现在的设计，注释已改正）。

**发布前在 Mac 上的清单**（`TESTHOOKS=1 sh Scripts/build.sh` 之后，每项单独 `open --env …=1 build/YoungBar.app`，结果在 `~/Library/Application Support/YoungBar/*.json`）：
1. `YOUNGBAR_APPEARANCETEST`（再在 YoungBar 里选深色、系统浅色时截一张菜单栏）
2. `YOUNGBAR_EMPTYSHELFTEST`
3. `YOUNGBAR_LAUNCHTEST=<菜单栏小工具 bundle id>`，以及手动：隐藏一个图标后退出并重新打开一个带菜单栏图标的应用
4. `YOUNGBAR_SHELFOPENTEST`、`YOUNGBAR_OVERFLOWTEST`、`YOUNGBAR_KEYBOARDTEST`、`YOUNGBAR_INTERACTIONTEST`、`YOUNGBAR_CONCEALTEST`、`YOUNGBAR_MENUTEST`、`YOUNGBAR_BULKTEST`、`YOUNGBAR_SETTINGSUITEST`、`YOUNGBAR_BARHIDETEST`（2026-12-02 加）
5. 全屏一个应用，鼠标移到顶部让菜单栏滑下，确认能点到 •••（已知：菜单栏收起时 ••• 浮在应用上）
6. 正式版 `sh Scripts/build.sh` 启动一次：先走使用引导，再是 0.1.5 的更新内容和三页新功能

**清单结果**（2026-11-04，main `0766a4e` 加两处自检修正；作者的 Mac：有刘海的内建屏、单屏、1800×1169、菜单栏 40 点、系统深色）。每项跑完比对保存的隐藏模式、顺序和选项，都和跑之前一致：

| 项 | 结果 | 证据 |
|---|---|---|
| `YOUNGBAR_APPEARANCETEST` | ✅ 系统深色通过。**系统浅色没测**（要改系统设置） | `appearancetest.json`：`passed:true`、`controlIgnoresSetting:true`、`restored:true` |
| `YOUNGBAR_EMPTYSHELFTEST` | ✅ | `emptyshelftest.json`：`passed:true`、`concealed:true`、`stillOpen:true`、`restored:true`、`alphaAfterOpen:1` |
| `YOUNGBAR_LAUNCHTEST=com.steipete.codexbar` | ✅ 只测了「显示」的应用。**隐藏时退出再打开、图标闪一下那条手动项没测** | `launchtest.json`：`passed:true`、`secondsUntilBack:1.29`、`mode:0` |
| `YOUNGBAR_SHELFOPENTEST` | ✅ | `shelfopen.json`：`passed:true`、`openMs:21`、`revealedOnOpen:0`、`alphaAfterFade:1` |
| `YOUNGBAR_OVERFLOWTEST` | ⚠️ **没测到**：全部显示时菜单栏也没挤满，`overflowAllShown` 是空的，`settingsMarksOverflow:true` 等于没判断。要在图标更多的时候重跑 | `overflowtest.json`：`restored:true` |
| `YOUNGBAR_KEYBOARDTEST` | ✅ | `keyboardtest.json`：`passed:true`、`frontAppStillFront:true`、`restoredDisplay` 回到默认 |
| `YOUNGBAR_INTERACTIONTEST` | ✅ 点开和收回通过。**清理不稳**：两次里有一次 Esc 和自检的清理都没关掉有道翻译的弹窗（`menuClosedAfterEscape:false`），手动把焦点切走后关闭。这是自检的收尾，不是产品路径 | `interactiontest.json`：`menuOpened:true`、`clickOpenedTargetUI:true`、`concealedAfterTest:true` |
| `YOUNGBAR_CONCEALTEST` | ⚠️ **结论不算数**：两次 `menuOpenRole` 都是 `AXWebArea`（探到的是下面的窗口），没有证明菜单真的开着；第二次 iFan 面板也没开（`fanWindowsAfterClick:0`）。这个自检用自己的点击，不走产品路径；产品路径的菜单由 `YOUNGBAR_MENUTEST` 证明 | `concealtest.json`，没有 `passed` 字段 |
| `YOUNGBAR_MENUTEST` | ✅ 输入法菜单真的打开又关上 | `menutest.json`：`passed:true`、`menuElementRole:AXMenuItem`、`menuClosed:true`、`restoredMode:true` |
| `YOUNGBAR_BULKTEST` | ✅ 第一次失败是自检过时：没有像 `restoreAppModes` 那样清掉 `bulkHiddenKeys`。改自检后通过，产品代码没动 | `bulktest.json`：`passed:true`，隐藏数 5→8→0→5，`modesUnchanged:true` |
| `YOUNGBAR_SETTINGSUITEST` | ✅ | `settingsuitest.json`：`modePassed`、`dragPassed`、`contextPassed`、`languagePassed`、`modesRestored`、`orderRestored`、`languageRestored`、`optionsUnchanged` 都是 true |
| 全屏时菜单栏滑下能点到 ••• | ⬜ **没测** | 第 5 项是手动项 |
| 正式版第一次启动（模拟从 0.1.4 升级） | ✅ 使用引导（授权显示已授权）→ 更新内容（有「••• 不再掉到菜单栏下面」，没有说明和校验）→ 新功能 1/3–3/3 → 正常结束，`lastLaunchedVersion` 记成 0.1.5。按钮是用辅助功能按的，不是鼠标点的 | 窗口截图、窗口文字 |

另外观察到：`engine.conceal(items:)` 之后 ••• 要等下一次刷新才靠回图标，中间有一段空白；约 8 秒后的截图已经归位。

**清单结果（第二轮，补上面没测到的）**（2026-11-04 晚，main `842b2c4` 加下面的修复；同一台 Mac）。每项跑完和 `defaults export` 的备份比对，都没有差异：

| 项 | 结果 | 证据 |
|---|---|---|
| 1. `YOUNGBAR_OVERFLOWTEST`（开 Stats、All、XApp 挤满） | ✅ 菜单栏出现 «，设置「菜单栏」页给有道和 Stats 标了「放不下」，两者都列进收纳条 | `overflowtest.json`：`crowded:true`、`passed:true`、`settingsMarksOverflow:true`、`stripListsOverflow:true`、`restored:true`；`overflowAllShown` 是有道、Stats；菜单栏和设置页截图 |
| 2. 隐藏的应用退出再打开 | ❌→✅ **第一次没过**：不在菜单栏，也不在收纳条和设置里（`inStripAfterLaunch:false`，设置里没有这一行）。修复后通过 | 修复后 `launchtest.json`（CodexBar）：`mode:1`、`holdsAssertion:true`、`onBarAfterLaunch:false`、`inStripAfterLaunch:true`、`inSettingsAfterLaunch:true`、`passed:true`；收纳条截图 |
| 2. 从收纳条点它 | ✅ 菜单开在收纳条旁边，收纳条不关，约 20 秒后图标收回。**和清单预期不同：其他隐藏图标没有闪**，日志没有 `adoptWindow`，这条路没用到接纳窗口 | 连拍 24 张；CodexBar 菜单窗口 310×1003、x=1350，收纳条 x=1242；图标从 `x=7` 到 `x=1362` |
| 3. 重开后、点它之前改成「显示」 | ✅ **疑似问题不成立**，代码没改：1 秒内回到菜单栏 | AX 位置 `x=7` → `x=1362`（按清单顺序走了两遍），菜单栏截图 |
| 4. 系统浅色 `YOUNGBAR_APPEARANCETEST` | ❌→✅ **第一次没过**：黑色桌面上在 YoungBar 里选浅色或深色时 ••• 变深色，几乎看不见。修复后黑色、浅色桌面都通过 | 修复前 `passed:false`、`controlIgnoresSetting:false`，连拍；修复后黑色桌面三步 `bar`/`control` 都是 dark、浅色桌面三步都是 light，含 YoungBar 选深色那步，`passed:true`、`restored:true`，连拍 |
| 5. 全屏时菜单栏滑下能点到 ••• | ✅ 作者本人操作，能打开收纳条 | 作者确认，没有截图 |
| 改完后的回归（系统深色） | ✅ | `appearancetest.json`、`controlytest.json`（`levelAfter:true`）、`launchtest.json`（显示的应用，0.85 秒回来）、`shelfopen.json`、`emptyshelftest.json` 都通过，defaults 无差异 |

这一轮的代码改动：`EngineSync.swift` + `main.swift`（`parkedKeys`：隐藏生效时重开的隐藏应用留在收纳条和设置里）；`ControlPanel.swift`（`menuBarAppearance` 只用状态项按钮的外观，不再退回系统设置）；`TestHooks.swift`（`YOUNGBAR_LAUNCHTEST` 要求找得到、新增 `YOUNGBAR_BARLOOKTEST`）；`RELEASE-0.1.5.md`。

发布步骤已在 2026-11-04 全部做完，结果见本节开头和上面的第二轮清单；步骤原文在提交 `e31b540` 的这个文件里。

## 2.5 0.1.6（2026-11-05 已发布）：••• 跟随当前桌面、更新后不再走引导

> [Release v0.1.6](https://github.com/51younglowkey/youngbar/releases/tag/v0.1.6)：`YoungBar-0.1.6.zip` + `.sha256`（SHA-256 `22fffc47b74003cc6aec2287acc93ea032c98d099632a7f65a2b334c551a3385`），tag 指向 `ab8d730`，`releases/latest` 指向它。线上下载的 zip 与测试过的那份逐字节相同。签名 `Authority=YoungBar Local Signing`，满足 0.1.1–0.1.5 发布包的 designated requirement；`strings` 里没有 `*TEST`。

| 发布后 | 结果 | 证据 |
|---|---|---|
| 端到端更新 | ✅ 测试版假装 0.1.5 → 找到 0.1.6 → 下载、校验、安装、重新打开（新 PID）；只弹「更新内容」 | `updatetest.json`：`offered:0.1.6`、`selfAccepted:true`；装好的可执行文件与发布包 SHA-256 相同（`5059cc89…`），没有测试钩子；`update.log` 记了这次安装。`Updater.swift` 与 0.1.5 没有差异，但真正的 0.1.5 二进制没有跑过这一遍 |
| 一键安装 | ✅ 发布事件触发的 `install-script.yml`：全新安装和覆盖更新都装的是 0.1.6；推 tag 触发的那次显示 cancelled，和 0.1.5 时一样 | Actions 日志 `Downloading YoungBar 0.1.6`、`YoungBar 0.1.6 is installed` |
| CI | ✅ 公开和私有仓库 `v0.1.6` 通过；公开仓库 main 那次写这条时还在跑 | Actions |
| 更新后弹什么 | ✅ 从 0.1.3、0.1.4、0.1.5 和没有版本记录的老版本启动 0.1.6，都只弹「更新内容」；同版本重启什么都不弹；全新安装只弹使用引导，关掉后不再弹别的。是在 0.1.6 上改 `lastLaunchedVersion` 模拟的，不是真的从老版本升上来 | AX 读窗口名；模拟后 defaults 与备份无差异 |
| 本机 | ✅ `build/YoungBar.app` 换成了发布包本身。defaults 与会话开始前的备份只差 `lastLaunchedVersion` 和 `loginItemToken`（都是版本号） | `diff`。登录项状态没有独立确认 |
| GitHub Contributors | ⏳ 按提交读的作者只有 `51younglowkey`；发布后侧栏仍列着 `claude` 和 `Youngbar`（缓存，见 `JOURNAL.md` 2026-11-05） | `contributors_list` 页面、GraphQL `authors` |

状态项按钮的外观启动后不变，所以 ••• 改问窗口服务器：`SLSGetMenuAppearanceThemeOnSpace` 按桌面返回菜单栏外观（0 浅、1 深）。不建状态项，不要屏幕录制，不读像素。过程见 `JOURNAL.md` 2026-11-05。

作者的 Mac：单屏、系统深色。桌面 5 黑、3 接近黑、8 和 6 海军蓝、4 灰蓝（都读到 1），7 浅色（读到 0）。下表的「一致」是 ••• 和微信图标相对菜单栏背景的明暗方向相同（自写脚本比对 `screencapture` 的连拍，读屏幕的是测试脚本，不是 app）。

| 项 | 结果 | 证据 |
|---|---|---|
| 修之前（基线） | ❌ 黑色桌面启动后切到浅色桌面，••• 仍是白的 | 脚本：浅色栏（亮度 222）上 ••• +29、微信 −189；`barlooktest.json` 切 10 次只有 1 条记录 |
| 从黑色 / 灰蓝 / 浅色桌面启动后来回切 | ✅ 切换约 1 秒后全部一致；明暗相反的桌面之间，切换动画里有一小段（不到 1 秒）••• 还是旧颜色（其他图标先变，`activeSpaceDidChangeNotification` 动画快结束才到） | 约 +1.1 s 和 +2.2 s 的连拍共 34 张，0 张不一致（约 +0.6 s 的 17 张有 9 张还在变）。`barlooktest.json` 三次都是 `passed:true`、`longestMismatch:0`，切 8 / 5 / 4 次，`spaceNotices` 次数相同。亮度：黑 ••• +228、微信 +229；海军蓝 +205、+206；灰蓝 +128、+129；浅色 −188、−189。![连拍](images/control-follows-desktop.png) |
| 正式版（不带测试钩子） | ✅ 同样来回切，一致 | 9 张连拍 0 张不一致；`strings` 里自检开关 0 处，`otool -L` 无 ScreenCaptureKit |
| 全屏空间 | ✅ 浅色桌面上全屏一个应用：读到 1，白色 ••• 落在刘海屏全屏的黑带上；退出后变回深色 | `barlooktest.json`：`space=1570 theme=1`，退出后 `space=7 theme=0`；截图 ••• +229 |
| 启动核对 | ✅ 按钮和窗口服务器对不上时不信接口；对得上时信 | 从浅色桌面启动、停在黑色桌面时跑一次：`launchCheckAtEnd {button:light, theme:dark, trusts:false}`；从黑色和灰蓝启动、结束时一致：`trusts:true`。三个桌面启动后都是 `distrusted:false` |
| 不信接口时的回退 | ✅ ••• 跟按钮（和 0.1.5 一样不跟桌面），恢复信任后下一次同步就对了 | `YOUNGBAR_BARLOOK_DISTRUST=1`：`control=dark`、`space=7 theme=0`，浅色栏上 ••• +29；之后截图 −188 |
| 不影响引擎 | ✅ 没有新建或重建状态项，切桌面不换断言，隐藏的图标不出来 | `dimble.log` 同一段：切 12 次，13 条 `converge: no-op`，0 条 `swapping`；`concealedCount` 一直是 5、`itemCount` 一直是 12 |
| 回归 | ✅ `YOUNGBAR_APPEARANCETEST`、`YOUNGBAR_CONTROLYTEST`（黑、灰蓝、浅色桌面各一次）；`swift test` | `passed:true`、`controlIgnoresSetting:true`、`restored:true`、`levelAfter:true`；72 passed |
| 测完复原 | ✅ 重新打开主目录的 app，`defaults export` 和跑之前的备份没有差异 | `diff` 无输出，SHA-256 相同 |
| 开销 | ✅ 读一次约 37 微秒，只在切桌面和每次刷新时读 | 2000 次取平均 |
| 发布前自检（0.1.6） | ✅ `YOUNGBAR_SELFTEST`、`YOUNGBAR_SHELFOPENTEST`、`YOUNGBAR_CONFIGTEST`、`YOUNGBAR_KEYBOARDTEST`；⚠️ `YOUNGBAR_OVERFLOWTEST` 没有结论（`crowded:false`，这轮代码没动）；❌→✅ `YOUNGBAR_KEYBOARDTEST` 第一次没过（连按两下 ⌘ 没打开），当时有人在操作这台 Mac（最前面的应用变了，判断是干扰，属推断），重跑通过 | 各 JSON 的 `passed:true`；`overflowtest.json` 的 `inconclusive`、`restored:true`；跑完 defaults 和跑之前没有差异 |
| 系统浅色 | ⬜ 作者决定跳过，0.1.6 发布时没测 | 见第 3 节、第 4 节第 1 条 |

## 2.6 0.1.8（2026-11-06 已发布）：多显示器

> 真机证据只来自**一台 Mac**（2026-11-06，内建屏 + XV252Q 1920×1080）。排列用脚本跑过，拔线、合盖只有软件模拟。真插拔、真合盖还没跑，见下表和第 3 节。不走 beta，直接做 0.1.8（作者决定，2026-11-06）；下面的证据是用 0.1.8-beta.1 这个版本号跑的，之后只改了版本号和更新日志。

修之前的证据（0.1.7，2026-11-06，内建屏 + XV252Q 1920×1080，扩展模式）：

| 问题 | 证据 |
|---|---|
| 外接屏的菜单栏上没有 ••• | 02:25 的两张菜单栏截图：内建屏有，外接屏没有；`events.log` 里 `*` 只标内建屏 |
| 接屏、改排列时 ••• 被外部移开约 1 秒 | `events.log` 01:37:24 和 01:37:49：`JUMP ••• x1293→173 y1138→306 · moved from outside YoungBar`，下一次遍历回来。原因和那个固定位置没查明 |
| 用户反馈 ••• 停在屏幕右下角（评论区截图，没有诊断信息） | **推断，没复现**：旧代码 x 每次跟图标，y 只在图标属于这块屏的栏时才更新。macOS 把它移到下方后，如果它落在和主屏 x 重叠的屏上，就会 x 回到右边、y 留在下面 |

| 项 | 状态 | 证据 |
|---|---|---|
| ••• 的位置逻辑（`ControlLayout`） | ✅ 单元测试：13 寸到 4K、竖屏、有无刘海、0–40 个图标、上下左右摆放；从任何位置都回到自己那条栏；不再靠「屏幕右半边」判断 | `ControlLayoutTests`；`swift test` 110 passed（2026-11-06，本机 macOS 27）。这些屏幕和图标数是构造的，不是真机读到的 |
| 版本号认识 beta | ✅ `0.1.7 < 0.1.8-beta.1 < 0.1.8-beta.2 < 0.1.8` | `AppVersionTests` |
| 每块屏一个 •••，贴着这条栏的图标（间距 6），不压图标，外观对 | ✅ 当前排列 | `YOUNGBAR_DISPLAYTEST` passed；前后截图：修之前外接屏没有，现在有 |
| ••• 被挪到屏幕右下角后当场回到菜单栏，再回原位 | ✅ 人为挪动，两块屏都回来；**macOS 自己挪走的情况没有复现** | `backOnBarAtOnce`、`backInPlace`；`events.log` |
| 真实鼠标：悬停、点击开关、右键菜单，都在这块屏 | ✅ 两块屏 | `YOUNGBAR_DISPLAYCLICKTEST` passed |
| 从收纳条点开隐藏的系统图标和应用图标，菜单开在这块屏 | ✅ 两块屏（输入法、CodexBar）；外接屏菜单在 y=-384，属于外接屏 | `displayclicktest.json`：`systemMenuHere`、`appMenuHere` |
| 快捷键打开收纳条，开在鼠标所在的屏 | ✅ 两块屏 | `YOUNGBAR_DISPLAY_POINTER=1`：`shortcutFollowsPointer` |
| 不活动的屏上 ••• 变暗，切换活动屏时跟着换（强度 0.4） | ✅ 两个方向都和旁边的图标一致；活动屏跟点击走，不跟鼠标移动 | 截图；`strengthFollowsActiveBar` |
| 回归：`ORDER`、`MENU`、`HOTKEY`、`PINNED`、`GEAR`、`SHELFOPEN`、`ABOUT`、`KEYBOARD`、`CONFIG`、`APPEARANCE`、`EMPTYSHELF`、`FLIGHT`、`LAUNCH`（CodexBar）、`BARLOOK` | ✅ passed；每项之后保存的显示方式、顺序、选项都没变。`BARLOOK` 这次没有真的切到桌面（见第 3 节） | 2026-11-06 |
| 回归：`INTERACTION`、`CONCEAL`、`EXTRAS`、`AUTOHIDE`、`NOASSERTION`、`CONTROLY`、`SETTINGSUI` | ✅ 不写总判定，逐项读了结果 | 2026-11-06 |
| `SELFTEST` | 🟡 第一次失败（到期后 ChatGPT 的两个项还在快照里），之后连续 3 次通过；0.1.7 跑 1 次通过。没查明原因，不能排除偶发问题 | `selftest.json` |
| `SHELFDRAGTEST` 的 `stripReordered` / `savedOrderFollows` 为 false | 🟡 和 0.1.7 结果相同，不是这次改出来的：刚启动的一两秒输入法和 focusmode 重叠，被算成溢出，进了收纳条，拖完又消失。隐藏项本身的拖动是对的（`nothingRevealed`、`orderRestored` 为 true）。这项是刚启动时测的 | 同一台机器上的 0.1.7 测试版对比 |
| 测试版查更新 | ✅ `upToDate`，线上 0.1.7 不会被当成新版本 | `YOUNGBAR_UPDATETEST` |
| 更新内容窗口 | ✅ 显示 0.1.8 和中文内容，「说明」不显示 | 截图 |
| 空闲 CPU | ✅ 两块屏一个进程，8 次采样在 0–0.3%（启动后 3.6、1.8） | `ps` |
| 各种排列（`Scripts/display-lab.swift --with-off`，作者运行）：右、右低 300、左、上、下、外接屏当主屏（两种）、低分辨率、镜像、软件关外接屏再开、软件关内建屏（类似 Mac mini / 合盖）再开；其中 5 种还重启过 | ✅ 21 项里 20 项通过；设置不变（`defaults: unchanged`）。第一轮另跑过 13 项（不含软件关屏），全部通过，镜像那次被系统拒绝（分辨率和镜像放在同一次设置里），第二轮分开后接受了 | `display-lab/20261106-073236`、`20261106-074324` |
| `right-lower` 第二轮失败（第一轮通过）：`stripOnThisDisplay`，外接屏还有 `pressAimsAtThisBar` | 🟡 ••• 的位置和外观都对，失败的是收纳条刚打开就被关掉。日志里测试开始前多了一次 strip opened，不是自检发起的，推测作者当时在操作电脑，**未确认**。之后不碰电脑用 `--only right-lower` 重跑 3 次，全部通过，没有复现；日志现在记收纳条开关的来源 | `events.log` 07:44:05；`display-lab/20261106-081601`、`081653`、`081744` |
| ••• 离开菜单栏多久：0.1.7 对比 0.1.8（同样 21 项，每 0.25 秒采样） | ✅ 0.1.7 每次改排列离开 0.2–1.8 秒，都会回来；beta 全部是 0.0 秒 | `*-dots.txt`；`display-lab/20261106-073959`（0.1.7） |
| 作者手动试 0.1.8 的包（2026-11-06 09:00–09:02） | ✅ 作者反馈都正常。日志里：内建屏离线约 1 秒（09:01:08–09）时只剩外接屏的 •••，贴着图标；内建屏回来后重新出现，两块屏都贴着图标；两块屏的 ••• 都点开过收纳条。🟡 这段日志里**没有外接屏断开的记录**，离线也只有约 1 秒，所以真拔线和长时间合盖没有日志证据 | `events.log` |
| 评论区的「停在右下角」 | 🟡 **0.1.7 在这 21 项里也没有卡住**，所以 2.6 开头那条推断没有得到支持，真实条件仍未知。beta 的 y 永远从菜单栏算，不管怎么被挪走都会回来，但没有修前修后的对比证据 | 同上 |

## 2.7 用户反馈：♥ 和空白占位分开（2026-11-09，未发布）

小红书反馈（M5 Air，macOS 27.0.1）：菜单栏上 ♥（控件）和一块空白隔着一个别的图标；点 ♥ 和点空白都打开收纳条，空白处有时显示三个点。

| 项 | 状态 | 证据 |
|---|---|---|
| 原因 | ••• 一直跟在「最左边的可见图标」左侧，默认 YoungBar 自己的状态项就在那里。macOS 画出这个空白占位（没有隐藏断言时）、而它左边又有别的图标时（之后启动的应用会插到最左），两者就分开：••• 在那个图标左边，占位在右边，点它照样打开收纳条。本机隐藏生效时自己的项没有位置，所以平时看不到 | 见下面的复现 |
| 第二个原因 | 遍历有时把 YoungBar 的状态项列两次（标题 `YoungBar` 和 `Item-0`），两个条目在同一位置互相重叠，被溢出判断当成「挤在 « 里」：••• 缩成 22 宽、按 « 那一支摆，第一条修复也用不上 | `outOfSightLaunched` 里有 `::Item-0` 和 `::YoungBar`，当时菜单栏上没有 « |
| 修复 | `ControlPlacement`（YoungBarCore）：自己的项在菜单栏上、左边有别的图标、又没被图标盖住时，••• 盖在它上面；否则照旧跟最左边的图标。`outOfSightKeys` 对自己的状态项只判断一次。诊断里「贴着图标」按同一规则算 | 单元测试 96 passed（新增 7 项） |
| 合并 0.1.8 后（2026-11-10） | 0.1.8 把 ••• 的位置搬进了按显示器算的 `ControlLayout`：这条规则改成 `ControlLayout.spot` 的 `.onOwnSlot`，自己的项只判断一次放进 `ControlLayout.outOfSight`，`ControlPlacement` 删掉。真机上回归都过；**占位夹在图标中间的情形这次没有再复现**：无断言时菜单栏挤满，自己的项在 « 里 | 单元测试 121 passed（`OwnSlotTests` 8 项）；`YOUNGBAR_NOASSERTIONTEST` restored、`YOUNGBAR_DISPLAYTEST` passed、`YOUNGBAR_CONTROLYTEST` levelAfter、`YOUNGBAR_SETTINGSUITEST` 各项 passed |
| 复现 | 新增 `YOUNGBAR_NOASSERTION_LAUNCH=<bundle id>`：无断言时启动一个已退出的菜单栏应用，它会落在 YoungBar 占位左边。本机临时退出 iBar Pro、UU远程、有道、iFan、Stats、定时暂停腾出位置，用定时暂停复现。**修复前**（main `5f7c543`）：••• x1061，定时暂停 x1101，占位 x1133.5 空着，`controlCoversOwnSlot:false`，和用户截图一样。**修复后**：••• x1136 盖住占位（x1133.5），`controlCoversOwnSlot:true`、日志 `on own slot` | `noassertiontest.json`、`events.log`、修复前后菜单栏截图（2026-11-09） |
| 恢复 | 退出的应用都重新打开；Stats 改回显示；隐藏生效时 ••• 回到 Stats 左边（x1157） | `events.log`、菜单栏截图 |
| 没验证 | 用户机器上的实际效果。「空白处显示三个点」的来源没查清 | — |

## 2.8 设置的菜单栏页：收纳条的项在前（2026-11-09，未发布）

作者反馈：隐藏的项在列表里排到显示的项下面，看起来像在菜单栏上 ••• 的右边。原因：YoungBar 原地隐藏，隐藏的图标在 macOS 的真实顺序里可能夹在显示的图标中间，列表一直按真实顺序列。

| 项 | 状态 | 证据 |
|---|---|---|
| 分段 | ✅ 「收纳条：从左到右」（隐藏、始终隐藏，顺序和收纳条一样）在前，「菜单栏：从 ••• 往右」在后；改显示方式时行跟着换段 | `settingsuitest.json`：`groupedPassed:true`（真实点击四次切换，每次都分好段）；单元测试 `GroupedOrderTests` |
| 移动只在本段内 | ✅ 收纳条的行拖到菜单栏的行上不生效，保存的顺序和模式都不变；右键「移到最左 / 最右」到本段两端 | `crossPassed:true`；`LayoutOrder.clampedIndex` 单元测试 |
| 整行可拖、可右键（修复，**改之前就有**） | ✅ 以前只有文字和图标能接住拖动和右键，名字短的行（iFan、Stats）文字右边是死的；main 上的代码同样复现。现在整行都能拖、能右键 | 逐行右键探测：修复前 iFan、Stats 打不开，修复后 10 行都打开；`dragPassed:true`、`contextPassed:true`（拖的正是 Stats） |
| 其余 | ✅ 语言切换来回、恢复顺序和模式 | `languagePassed`、`modesRestored`、`orderRestored`；defaults 和测试前备份逐项相同（只差运行状态 `sessionActive`）；菜单栏截图顺序不变 |
| 没做 | 收纳条里还有「放不下」和「全部隐藏」临时收起的项，它们保存的模式是显示，列表里仍在菜单栏那一段 | — |

## 2.9 用户反馈：设为显示的图标，应用重开后既不在菜单栏也不在收纳条（2026-11-10，未发布）

复现对象「定时暂停」（`com.51young.sleeptimer`，本机 `YoungBar Local Signing` 自签，没有 Team ID）。原因不是 «：**有图标被隐藏时，macOS 不显示没有 Apple 签发签名的应用的图标**，放行名单里有它也没用；它也从 MenuBarAgent 的 AX 树里消失，引擎的遍历看不到，所以两边都没有。YoungBar 自己的状态项（同一张自签证书）一直是这样。

| 项 | 状态 | 证据 |
|---|---|---|
| 原因 | ✅ 同一次启动、同样挤在 « 那一堆里：Developer ID 的 UU远程 临时改成显示后回到菜单栏（x1150），自签的定时暂停不回来；放行名单两次都含它（`concealable` 里没有） | 外部脚本每 0.2 秒读 MenuBarAgent 的 AX 树；`dimble.log` 的 `converge: swapping` 行；`codesign -dvv` |
| 排除的做法 | 断言生效时先把它隐藏再放行、事后隐藏再放行、给它写 `NSStatusItem Preferred Position`：都不回来。重启 YoungBar 也不回来 | `events.log`：`… still off the bar`（试验代码已删） |
| 现在的行为 | ✅ 这类图标进收纳条（保存的模式仍是显示），设置里标「系统不显示」；一个图标都不隐藏时它回到菜单栏、自动离开收纳条。应用连续 8 秒不在遍历里才去问它自己的 AX 树，没有图标的应用 60 秒后再问 | `YOUNGBAR_LAUNCHTEST=com.51young.sleeptimer`：`shutOutByMacOS:true`、`inStripAfterLaunch:true`、`inSettingsAfterLaunch:true`、`passed:true`；`events.log`：`shut out by macOS while icons are hidden: 定时暂停`（启动后、重开后各一次）；单元测试 `ShutOutTests` |
| 自检改动 | `YOUNGBAR_LAUNCHTEST` 以前看到图标一次就算回来（接纳窗口里人人都看得到）；现在等 5 秒再看，退不掉的应用强制退出 | `onBarDuringWindow` / `onBarAfterLaunch` |
| 没验证 | 设置里「系统不显示」标记没有截图（那一行在列表下方，没滚动）；从收纳条点它没有真机点过（走的是「放不下」同一条 AXPress 路径，它的状态项有 AXPress）；ad hoc 签名、Apple Development 证书的应用没试，只试了本机自签证书 | — |
| 更正（2.10） | 设置里的「系统不显示」标记改成了单独一段；截图和从收纳条真机点开见 2.10 | — |

## 2.10 用户反馈：自签应用在设置里点一两下显示 / 隐藏，两段都没有它了（2026-11-10，未发布）

作者自己发现，对象是 Mustop（`studio.wuyiyang.mustop`）和 Maclean 预览（`com.51young.maclean.preview`），都是本机自签。两条路都会让行消失：① 已经认出「系统不显示」的图标，`remember()` 只在模式是显示时把它留在列表里，点成隐藏就哪都不在，`ShutOut.suspects` 又只看显示的，重启前回不来；② 保存为隐藏的自签应用启动时被正常藏起来，一改成显示就同时离开引擎的 `concealed` 和遍历，至少 8 秒没有行。

| 项 | 状态 | 证据 |
|---|---|---|
| 行不再消失 | ✅ 认出来之后不看模式，留在 `shutOutKeys` 直到遍历重新列出它或应用退出；刚从所有列表里掉出来、应用还在跑的图标先留着行（`unlistedKeys`），3 秒后去问它自己的 AX 树 | `YOUNGBAR_SHUTOUTTEST=studio.wuyiyang.mustop`：`neverGone:true`、`passed:true`，各步见到的段：显示 0.8 秒 `bar` → 隐藏 5 秒 `strip` → 显示 8 秒 `bar,fixed`（4.2 秒后进固定段）→ 隐藏 `fixed` → 显示 `fixed`；Maclean 预览同样通过（3.4 秒）；`events.log`：`in no list although the app runs: Mustop`、`shut out by macOS while icons are hidden: Mustop`；单元测试 138 passed（`ShutOutTests`、`LayoutOrderTests` 新增） |
| 固定段 | ✅ 设置的菜单栏页在收纳条和菜单栏两段之间多一段「系统不显示：固定在收纳条里」：带锁、右边写「在收纳条里」，没有显示/隐藏控件、不能拖、没有移动菜单；收纳条里右键它也没有模式项 | 截图（深色、中文）：Mustop 在固定段；`fixedRows:["Mustop"]`、`rowsGrouped:true`。收纳条右键菜单没有真机点开看过 |
| 从收纳条点开 | ✅ 这类图标一律原地 AXPress | `YOUNGBAR_SHUTOUT_PRESS=1`：Mustop 的菜单 `1272,40 167x296`（截图）、Maclean 预览的弹窗 `1025,31 346x478`；Esc 后都关了（Maclean 的弹窗淡出慢，`pressLeftOpen:1`，随后截图确认已关） |
| 带固定行时设置的其余操作 | ✅ 改显示方式、拖动、右键移动、跨段拖不动、切语言 | `YOUNGBAR_SETTINGSUITEST=1` + `YOUNGBAR_SETTINGSUI_SHUTOUT=studio.wuyiyang.mustop`：`fixedRowsAtStart:["Mustop"]`，各项 passed，`modesRestored`、`orderRestored`、`frameRestored` 都是 true。第一次跑 `dragPassed:false`：多了一段后菜单栏那几行在 620 高的窗口下面，自检点不到；自检改成期间把窗口拉高 |
| 行为说明 | 保存为隐藏的自签应用，启动后是普通的隐藏行（有控件）；改成显示后 3–4 秒进固定段，之后改回隐藏也留在固定段，重启 YoungBar 才回到普通隐藏行。固定段里模式不是显示、而别的图标都不隐藏时，断言还在，它回不到菜单栏；出口是「全部显示」 | — |
| 没验证 | 浅色、英文界面的固定段没截图；外接屏上没测；ad hoc 签名、Apple Development 证书的应用没试；批量操作（全部隐藏 / 显示）和导入配置之后固定段的表现没单独测 | — |
| 另外看到的 | 每次启动 ••• 有约 2 秒放错：隐藏刚生效时遍历里还留着 Mustop 的旧位置（x1279，在 Stats 的范围里），被当成 « 那一堆，••• 先去 x1277，下一次遍历回到 x1151。和这次修的不是一回事，没改 | `events.log` 04:31:38、04:39:31、04:40:55 的 `JUMP … left of « x1317`，各自 1–2 秒后的 `JUMP … follows Stats x1191` |
| 更正（同日）：一开始就认出自签应用 | ✅ 用户要求：不要等按了「显示」才进固定段。启动后按签名查每个运行中的应用（`anchor apple generic`），没有 Apple 签发签名的图标只要别的图标在隐藏，就直接在固定段和收纳条里，保存的是显示还是隐藏都一样 | `YOUNGBAR_SHUTOUTTEST`：Mustop（保存为显示、保存为隐藏各一次）、Maclean 预览、ad hoc 签名的探针应用都是 `placeAtStart:"fixed"`、`fixedThroughout:true`、每一步 `seen:["fixed"]`、`passed:true`；`knownAfter` 0.10–0.21 秒；设置截图（深色、中文，Mustop 保存为隐藏）：固定段里 Maclean 预览、Mustop、AdHocProbe；`events.log`：`no Apple-issued signature: …` 只有这三个应用，有签名的应用没有被列进去；`codesign -v -R='anchor apple generic' <pid>` 对三个都失败；单元测试 141 passed |
| 更正「行为说明」 | 上面「保存为隐藏的自签应用，启动后是普通的隐藏行…重启 YoungBar 才回到普通隐藏行」不再成立：签名认得出的应用启动后就在固定段，重启也一样。别的图标都不隐藏时（「全部显示」，或没有图标设为隐藏）它是普通的行、在菜单栏上；只有没签名的图标设为隐藏时，它们保留显示 / 隐藏控件 | 「全部显示 / 恢复」见下一行；「只有没签名的图标设为隐藏」只有单元测试（`onlyUnsignedAppsHiddenKeepTheirModes`），没有真机测 |
| 「全部显示」和「恢复」 | ✅ 全部显示后行离开固定段、图标回到菜单栏；恢复后回到固定段 | `YOUNGBAR_SHUTOUT_SHOWALL=1`：`showAllSeen:["fixed","bar"]`、`showAllConcealed:0`、`showAllOnBar:true`、`showAllInStrip:false`、`restoreSeen:["bar","fixed"]`；菜单栏截图 05:10:46 有 Mustop 的图标，05:10:53 没有 |
| YoungBar 启动前就在跑的自签应用 | ✅ 这次发现并修了：设为显示的自签应用在 YoungBar 启动时已经不在菜单栏上，遍历、`concealed`、保存的模式里都没有它，重启 YoungBar 后收纳条和设置里都没有。现在查签名时直接问它有没有状态项 | 探针应用（之前没有保存过模式）：第一次跑自检 `skipped: not running, or no icon known`；修后 `events.log` 启动同一秒 `off the bar since before the first walk: AdHocProbe, Maclean 预览`，自检通过 |
| ad hoc 签名 | ✅ 试了：和自签一样被系统拿掉，从收纳条能点开 | 探针应用 `pressOpened: 1108,40 161x58`、`pressLeftOpen:0` |
| 带固定行时设置的其余操作（重跑） | ✅ | `YOUNGBAR_SETTINGSUITEST=1` + `YOUNGBAR_SETTINGSUI_SHUTOUT=studio.wuyiyang.mustop`：`fixedRowsAtStart:["Maclean 预览","Mustop","AdHocProbe"]`（没有改任何模式），各项 passed，`modesRestored`、`orderRestored`、`frameRestored` 都是 true |
| 这一轮没验证 | Apple Development 证书的应用（过得了签名检查，只能靠原来等证据的那条路）；「只有没签名的图标设为隐藏」的真机表现；浅色、英文界面；外接屏；运行中的应用很多时查签名要多久（这台机器上和启动在同一秒）；Maclean 预览的弹窗这次没有截图确认已关（`pressLeftOpen:1`，和上面一样淡出慢） | — |
| 顺带看到的 | 设为显示的自签图标一回到菜单栏（「全部显示」，或退出时赶上一次刷新），`reconcileVisibleOrder` 会把它在保存顺序里的位置改成真实位置（Mustop 从 Stats 前面到 WeChat 后面）；固定行不能拖，看不出区别，没改。自检里「全部显示」那一步会把顺序放回 | 自检 `orderMovedByShowAll:true`；退出前后导出的 defaults 对比 |
| 启动时 ••• 放错 2 秒 | 04:58 之后 10 次启动没再出现：Mustop 在菜单栏上的旧位置从 x1279 变成了 x1324，不再落在 Stats 的范围里。原因没修，位置回去还会出现 | `events.log` 04:58:51 之后没有 `left of «` |

## 2.13 启动时 ••• 放错约 2 秒（2026-11-10，0.2.0 之后，未发布）

2.10「另外看到的」那一条。隐藏刚生效的头几秒，遍历还列着系统不显示的图标（Mustop）的旧位置，它和左边的 Stats 重叠，两个都被当成 « 那一堆，••• 先压到 Stats 上，约 2 秒后才回到 Stats 左边。只有装了没有 Apple 签名的菜单栏应用才会遇到。

| 项 | 状态 | 证据 |
|---|---|---|
| 修法 | 定位 ••• 和判断「放不下」时不算固定段的图标（`barIcons` 跳过 `fixedKeys`）；启动后第一次签名检查出结果之前 ••• 先不动（`signaturesPending`），结果一到就定位 | — |
| 启动 | ✅ 连续重启 3 次，每次 ••• 只动一次，直接到 Stats 左边，没有 `left of «` | `events.log` 05:56:30、05:56:51、05:57:02：`••• x1115→1151 … follows Stats x1191`；修之前每次启动是两条 `JUMP`（→1245 再 →1141）。菜单栏截图：••• 在 Stats 左边，不压图标 |
| 保存的顺序 | ✅ 第一版修完后，启动时保存的顺序被按 Mustop 的旧位置改写（Mustop 和 Stats 对调）：以前这两个都算「看不见」所以没被拿来学顺序。`reconcileVisibleOrder` 现在也不看固定段的图标 | 放回备份的顺序后重启两次，`itemOrder` 与备份相同（多出的 `com.51young.maclean` 是这期间作者自己打开的应用，被自动收纳） |
| 没验证 | 只在本机这一种排列看过（Mustop 自签、Stats 在它左边）；没跑自检回归，单元测试没有覆盖（改动在 app 层）；「全部显示」时这类图标回到菜单栏后的定位没单独看 | — |

## 3. 验证边界（不许含糊）

- ••• 跟随桌面只在**系统深色**、内建屏上测过。没有测（要改系统设置或要第二块屏）：系统浅色配深色壁纸、同一桌面换壁纸、系统切深浅色的那一刻、「减少透明度」和菜单栏背景设置、第二块屏。这些情况下如果启动时接口和按钮对不上，会回退到按钮；启动之后才出现的不一致，要等重启才会发现。
- **多显示器的真机证据只来自一台 Mac、一块外接屏**（见 2.6）。拔线和合盖只有软件模拟；真插拔、真合盖、关闭「显示器具有单独的空间」（要重新登录）只能作者手动测；4K、竖屏、多块外接屏手头没有，只有单元测试。
- 0.1.8 没测的：① 用户说的 ••• 停在右下角**没有复现**，0.1.7 在同样的排列下也不卡，真实条件未知；② 菜单栏挤满（«）时的外接屏：本机图标没挤满，`OVERFLOWTEST` 判定 `inconclusive`，低分辨率那一步也没挤满；③ 外接屏上在收纳条里拖动排序（拖动测试都在主屏）；④ 每块屏各自跟桌面变外观：`control` + 方向键这次没切动桌面，外接屏又只有一个桌面，`BARLOOK` 只证明没切时外观一致；⑤ 在外接屏的菜单栏上按住 ⌘ 拖图标。
- 溢出只在「把隐藏项全部显示」这一种拥挤方式下实测过一次；被 « 收走的是有道。
  « 菜单里的项从收纳条点开时走 AXPress，没有单独真机点过。
- 键盘测试中收纳条里的按键是直接送给处理函数的（不是真实键盘事件），只有快捷键本身是真实按键。
  第一次跑自定义快捷键时 ⌃⌥⌘Y 有一次没打开，之后 3 轮共 10 次都正常；推测是测试期间有真实鼠标点击把收纳条关了，未确认。
- 系统级快捷键（如输入法切换）会抢在 YoungBar 之前，注册时 macOS 不报冲突，所以这种冲突检测不到。
- 图标间隙需要重启才能看到效果；开机自启动没有真的登出再登录过。
- 一次重启后，两个隐藏项（Figma、iFan）的保存顺序按 macOS 的实际顺序校准了，与测试前备份不同；这是既有的「顺序跟随真实菜单栏」行为。

## 4. 下一步

1. 作者把系统切到浅色，用 `YOUNGBAR_BARLOOKTEST` 切一轮桌面（包括深色壁纸和全屏空间）：••• 跟随桌面还没在系统浅色下测过（见第 3 节）。
2. 过一两天再看 GitHub Contributors 侧栏；`claude` 或 `Youngbar` 还在就由作者找 GitHub Support 清除。
3. 0.1.8 还没验证的：真拔线、长时间合盖、关闭「显示器具有单独的空间」；••• 停在右下角要等用户的诊断信息；剩下的见第 3 节。
4. 从收纳条点开被 « 收走的项。
5. 重启验证图标间隙；登出验证开机自启动。

## 2.10 ••• 压在 Stats 上（2026-11-10，未发布）

作者反馈：Stats 打开新模块后，点两下 ••• 它就和 Stats 重叠。

| 项 | 状态 | 证据 |
|---|---|---|
| 原因 | Stats 每个模块一个状态项，都没有标题；遍历把同一应用里没标题的项都叫 `Stats::Item-0`（Pelmet 的有意取舍：一个图标的应用会列出好几个无标题条目），快照只留其中一个，留哪个每次遍历不一定。留下窄的 GPU 项时，它离微信 140pt，超过 `runGap`，••• 改跟微信，落在磁盘模块上 | AX：GPU 1151..1184、磁盘 1198..1310；`events.log` 03:26–03:27 ••• 在 x1151 / x1277 之间跳，`follows WeChat` 时 Stats 读成 x1144 |
| 修复 | `barIcons`：同一个 id 在这条栏上的每个不同位置都当一个图标（`key#1`…，只用来摆 •••、判断溢出；自己的状态项不拆）。引擎的 `barCopies` 本来就有每个位置 | 单元测试 130 passed（`SameIDIconTests` 2 项） |
| 真机 | ✅ 重启后 ••• 跟 Stats 的 GPU 项（x1098），截图里磁盘模块不再被压；之后 40 秒没有再移动 | 菜单栏截图、`events.log` |
| 没做 | 按 id 存的东西（显示方式、排序、收纳条里点它）仍把 Stats 的几个项当一个；没有真机点两下 ••• 复测 | — |

## 2.11 菜单栏挤满时 ••• 盖住 «（2026-11-10，未发布）

作者反馈：Stats 开了更多模块后菜单栏挤满，•••、« 和新指标叠在一起，很乱。

| 项 | 状态 | 证据 |
|---|---|---|
| 原因 | 挤满时 macOS 把放不下的项堆在左端，« 在这堆的右端，紧挨着第一个可见图标。隐藏生效时 YoungBar 自己的状态项不在遍历里（ad hoc 签名，见 2.9），所以 0.1.8 的「在 « 堆里」规则不触发，••• 照旧放在第一个图标左边 6pt，正好压在 « 上 | AX：« 1066..1083，RAM 模块 1098；••• x1051 w34；截图 |
| 修复 | `ControlLayout.spot` 新增 `.leftOfChevron`：第一个图标左边紧挨着一堆看不见的项时，« 的起点取这堆里起点最靠右的框，••• 放在 « 左边 6pt；刘海留的地方不够就变窄（不窄于 22），再不够才照旧。自己的项在堆里时仍走原来的规则 | 单元测试 134 passed（`ChevronTests` 4 项） |
| 真机 | ✅ 重启后顺序是 ••• « RAM GPU 磁盘，互不重叠，之后 30 秒没再动。启动后第 1 秒有一次误判（« 读成 x1143），2 秒后自己改对 | 菜单栏截图、`events.log` 03:39:09–11 |
| 没做 | ••• 不能直接贴着新指标：« 的位置由 macOS 定，夹在中间 | — |

## 2.12 0.2.0（2026-11-10 已发布）：发布前回归

> [Release v0.2.0](https://github.com/51younglowkey/youngbar/releases/tag/v0.2.0)：`YoungBar-0.2.0.zip` + `.sha256`（SHA-256 `529623f03a87dcda0e4abdbfda34cc612ab2d959171646e5449b82792b6a2a7f`），tag 指向 `e848109`（公开和私有仓库的 main 都在这里），`releases/latest` 指向它，不是草稿也不是预发布。线上下载的 zip 校验通过，和本机测试过的那份逐字节相同。签名 `Authority=YoungBar Local Signing`，满足线上 0.1.8 发布包的 designated requirement。端到端更新：测试版假装 0.1.8 → 找到 0.2.0 → 下载、校验、安装、重新打开（新 PID）；`updatetest.json`：`offered:0.2.0`、`selfAccepted:true`；`update.log`：`installed 0.2.0`；装好的 `build/YoungBar.app` 与发布包 `diff -r` 相同，没有 `*TEST`；重开后弹出中文的「YoungBar 0.2.0 更新内容」（截图）。公开仓库发布事件触发的[安装检查](https://github.com/51younglowkey/youngbar/actions/runs/42763252835)通过，tag 的 [CI](https://github.com/51younglowkey/youngbar/actions/runs/42763235165) 通过（推 tag 触发的那次安装检查照例 cancelled）。没验证：真正的 0.1.8 二进制没有跑过这次更新（`Updater.swift` 的路径只用 0.2.0 的代码假装旧版本跑过）。更新测试后保存的图标顺序又被改写了那三格（Mustop / iBar Pro / Stats），已按备份放回，defaults 与备份无差异。2.7–2.11 标题里的「未发布」都随这一版发布了。

> 内容是 2.7–2.11 和上面两个「2.10」的修复合在一起。真机证据只来自一台 Mac、只有内建屏；这一版没有在外接屏上重跑。

| 项 | 状态 | 证据 |
|---|---|---|
| 单元测试 | ✅ 141 项通过（本机 macOS 27） | `swift test`，2026-11-10 |
| 回归：`SELFTEST`、`ORDER`、`MENU`、`HOTKEY`、`PINNED`、`GEAR`、`SHELFOPEN`（27ms）、`ABOUT`、`KEYBOARD`、`CONFIG`、`OVERFLOW`（`crowded:true`）、`APPEARANCE`、`DISPLAY`（单屏）、`FLIGHT` | ✅ passed | 各自的 json，2026-11-10 05:27–05:31 |
| 回归：`INTERACTION`、`CONCEAL`、`EXTRAS`、`EMPTYSHELF`、`SHELFDRAG`、`NOASSERTION`、`CONTROLY` | ✅ 不写总判定，逐项读了结果，都是预期值（`SHELFDRAG` 这次 `stripReordered`、`savedOrderFollows` 都是 true） | 同上 |
| `AUTOHIDETEST` | ✅ 第一次没走完（`concealed:false`、`shownAgain:false`）：自检挑了 Mustop，它现在是系统不显示的图标，藏不了也显示不回来。自检改成等签名结果、跳过这类图标后，对 Stats 通过（`modeAfter:1`、`concealed`、`inStrip`、`shownAgain`、`restored` 都对）。测试中途 Notion 启动，被自动设为隐藏（`events.log` 05:28:37 `notion.id adopted after launch`），这是真实发生的一次 | `autohidetest.json` |
| `SHUTOUTTEST`、`SETTINGSUITEST` | ✅ 合并前在同一份代码上跑过（合并后的 tree 和 `b6c7b9c` 相同），见 2.10 | — |
| 测试版查更新 | ✅ `upToDate`（当前 0.2.0，线上 0.1.8 不会被当成新版本），自己的签名被接受 | `updatetest.json` |
| 设置有没有被自检改动 | 🟡 显示方式、选项没变；保存的顺序里 Mustop / iBar Pro / Stats 三格被改写（2.10 记过的 `reconcileVisibleOrder`），测完放回。多出来的 `notion.id` 是 Notion 启动带来的，留着 | `defaults export` 前后对比 |
| 没跑 | `LAUNCHTEST`（会退出并重开一个应用）、`DISPLAYCLICKTEST`、`BARLOOKTEST`、外接屏上的任何一项、`display-lab` | — |
| 发布包 | ✅ `make package`：`YoungBar Local Signing` 签名，0.2.0 (10)，`YOUNGBAR_*TEST` 0 处，zip 解开和构建产物 `diff -r` 相同，校验和通过 | `dist/YoungBar-0.2.0.zip`，sha256 `529623f0…a2a7f`（改完自检后重新打的包） |
