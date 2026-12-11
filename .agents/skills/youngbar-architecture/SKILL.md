---
name: youngbar-architecture
description: YoungBar 的代码结构和关键机制。讲每个源文件管什么、Pelmet 引擎的两种显示和它不会自己知道的事、多显示器、••• 的外观和跟随菜单栏、刷新节奏、溢出判断、收纳条怎么点图标，以及踩过的坑。改 Sources 或 Vendor 下的任何代码之前先读；排查图标藏不住或收不回、••• 位置或颜色不对、多屏表现异常、刷新耗电这类问题时也读。只改文档、网站或发布说明时不需要。
---

# YoungBar 架构

原来是 `AGENTS.md` 的第 4 节。新弄清楚的机制、新踩的坑追加在这里，不写回 `AGENTS.md`。

```
Sources/YoungBar/
  main.swift            BarApp 的状态、启动/退出、刷新节奏、顺序校准、名称与图标查找（~610 行）
  ControlPanel.swift    ••• 控件（每块屏的菜单栏一个面板，`ControlSlot`；外观跟随各自的菜单栏）、右键菜单、菜单栏按钮图片
  MenuBarLook.swift     问窗口服务器当前桌面的菜单栏是深是浅（SkyLight 私有调用，运行时解析，拿不到就回到按钮的外观）；菜单栏这会儿画没画出来的几个信号（问 MenuBarAgent、菜单栏窗口、前面的窗口是不是全屏）
  Shelf.swift           收纳条的打开与绘制、空收纳条的「点图标收进来」、从收纳条原地打开（AXPress / 显示后点击）
  LayoutActions.swift   显示方式、排序、全部隐藏/显示、交给引擎的模型（currentModel）
  SettingsBridge.swift  设置窗口的回调、权限、登录项、图标间隙
  EngineSync.swift      让引擎跟上外面：运行中的应用、新启动应用的接纳窗口、引擎事件、锁屏时不遍历
  ShelfKeyboard.swift   收纳条键盘导航、数字键 1–9（ShelfPanel，非激活面板也能拿键盘焦点；没有搜索）
  ShelfItems.swift      收纳条图标：拖动排序（只改保存的顺序，不 reveal）、右键改显示方式
  WhatsNew.swift        更新后第一次启动：先「本次更新内容」，再一步步的新功能引导（可跳过）；和使用引导一样跟随 **YoungBar 设置里的语言**。引导页在 `UpdateIntroModel.steps` 里按版本写，没写的版本只显示更新内容
  NotesView.swift       更新内容 / 更新窗口里的说明，按「区块 + 短句」绘制（YoungBarCore 的 ReleaseNotes.blocks）
  HotKey.swift          全局快捷键：组合键走 Carbon；默认「连按两下 ⌘」用全局/本地事件监视器（YoungBarCore 的 DoubleTapDetector）
  NotchOverflow.swift   被 macOS « 收走 / 被刘海挡住的图标（按收纳条所在的屏算）；显示器变化时同步每块屏的控件
  ShutOutIcons.swift    设为显示、但隐藏生效时被 macOS 拿掉的图标（不在 /Applications 的应用）：找出来放进收纳条
  ConfigTransfer.swift  配置导入导出
  Guide.swift           首次启动引导。更新后不再走（用户要求，0.1.6 起）：更新后只显示「更新内容」；更新后权限丢了时，设置窗口的菜单栏页有授权按钮
  Preferences.swift     `Option`：barOptions 的键（磁盘上仍是 [String: Int]）
  BarSettings.swift     设置窗口的 AppKit 外壳，把 SettingsAction 转给 BarApp
  SettingsView.swift    设置窗口内容（SwiftUI）：侧栏、菜单栏 / 外观 / 通用三页（按使用频率排，打开时总是先显示菜单栏页；未授权时授权按钮也在菜单栏页），Form .grouped
  Theme.swift           配色、主题图（缓存）、控件图标
  Diagnostics.swift     运行态 JSON（YOUNGBAR_DIAGNOSTICS=1）；「复制诊断信息」的纯文本报告（摘要 + ••• 的只读检查 + 最近 60 条事件）
  FlightRecorder.swift  飞行记录器：本机 `events.log`（最多 500 行，重启不丢），记 ••• 每次移动和谁移动的（YoungBar 自己 / 外部）、屏幕排列、切桌面、睡眠唤醒、权限、引擎事件。复制诊断信息时带上最近的部分；行文只用英文
  TestHooks.swift       真机自检，只在 TESTHOOKS=1 构建时编译
Sources/YoungBarCore/   纯逻辑（事件日志、••• 的位置与检查（ControlLayout）、排序与落点、溢出判断、快捷键组合与保存值校验、配置文件、更新日志、收纳条内容、图片缩放、默认语言、菜单栏外观值、菜单栏在不在（BarPresence）），有单元测试；Linux 上也能编译
Tests/YoungBarCoreTests/
Vendor/
  PelmetCore            菜单栏模型、策略、ItemID、搜索排序（SearchRanker）
  PelmetEngine          隐藏/展开/排序、MenuBarClientCore 评估接口
```

- 更新器（`Updater.swift`）：启动 10 秒后、之后每天一次后台查 GitHub（始终开启，没有开关）；有新版本只在右键菜单第一行加「有新版本」（和控件的提示文字），菜单栏上不加圆点（用户要求），**不自动安装**。点「检查更新」时立即查。安装：下载 zip + .sha256 → 校验 → 解压 → 版本号、bundle id、签名（`SecStaticCodeCheckValidity` 对照本 app 的 designated requirement）→ 起一个 sh 脚本等本进程退出后换 bundle、`open`。**不要在 Swift 并发任务里直接调 `NSApp.terminate`**：`applicationShouldTerminate` 返回 `.terminateLater` 后 AppKit 在嵌套事件循环里等回复，而回复也是 main actor 任务，会死锁；用 `NSApp.perform(#selector(NSApplication.terminate(_:)), with: nil, afterDelay: 0)`。
- **引擎的两种「显示」**：`reveal(_ sections)` 由 `conceal()` 收回；`reveal(items:)` **只有** `conceal(items:)` / `conceal(releasing:)` 收得回，`conceal()` 不管它。没收回的单个图标会一直留在菜单栏，改成隐藏也藏不住（0.1.4 及之前排序、改显示方式、导入都踩过）。每个 `reveal(items:)` 都要有配对的收回；清空 `shownUntil` 时用 `conceal(releasing: 那些项)`。
- **引擎不会自己知道外面发生了什么**：运行中的应用要 `setRunningBundles` 推给它（EngineSync 用 KVO 盯 `runningApplications`；`didLaunchApplicationNotification` 不保证覆盖只有菜单栏图标的应用）；隐藏生效时 macOS 把新注册的菜单栏图标停在屏幕外，要 `openAdoptionWindow` 才会落位（会闪一下：只对「显示」的应用在启动时开，「隐藏」的等第一次按它时再开；这期间它不在引擎的快照里，靠 `parkedKeys` 留在收纳条和设置里）；`engine.events` 要读，断言被撤掉时重新 `setModel`，但同一布局反复失败要停（藏不住的图标会让引擎一直重建断言）。后台同步用 `syncing` 标记，不要用 `busy`（`busy` 会让点击和快捷键直接被忽略）。
- **断言只放行装在 `/Applications` 里的应用（子文件夹也算），跟签名无关**（2026-11-27 更正，issue #11）：macOS 按 bundle 认 `/Applications` 里的应用，别处的按可执行文件路径认（`group.com.apple.controlcenter` 的 `trackedApplications` 里是 `adhocBinary`）；后者即使在放行名单里，隐藏生效时 macOS 照样不显示它的图标，MenuBarAgent 的 AX 树里也没有它（YoungBar 自己的状态项同理）。让它回到菜单栏的办法没有（试过先隐藏再放行、写位置），所以 `shutOutKeys`（`ShutOutIcons.swift`，判断在 `YoungBarCore/ShutOut.swift`）把这类图标放进收纳条和设置，模式不改。**按位置，一开始就认**（用户要求：不要等按了「显示」才进固定段）：`checkLocations` 对每个运行中的非 Apple 应用按 pid 查一次 `bundleURL`（`ShutOut.isInApplications`，没有路径按在里面算），结果在 `inApplications`；`~/Applications`、dmg、下载文件夹、App Translocation 都算在外面；界面一律看 `fixedKeys`（`ShutOut.fixed` 算出来的），不直接看 `shutOutKeys`。在外面的应用的图标什么时候固定：引擎的 `concealed` 里有别的图标（隐藏真的在生效）；或者遍历已经不列它，而它设为显示、或还有别的图标设为隐藏。不能只看遍历：隐藏生效后头 4 秒左右遍历还列着它的旧位置。「全部显示」时 `concealed` 是空的、遍历又列出它，它就是普通的行；只有在外面的图标设为隐藏时它们保留模式（不然没有控件能改回显示）。YoungBar 启动前就在跑、设为显示的外面的应用，第一次遍历时已经不在菜单栏上，哪个列表都没有它（曾经重启 YoungBar 后收纳条和设置里都没有）：`checkLocations` 直接问它的 AX 树有没有状态项（`hasStatusItem`），有就 `rememberUnlistedApp`。下面靠证据的 `shutOutKeys` 还留着，管位置看不出来的情况；在 `/Applications` 里却丢了的图标先 `landMissing` 落位（同一应用 10 分钟最多 3 次）。**证据认出来之后就不再看模式**：只有遍历重新列出它（一个图标都不隐藏了）或它的应用退出，才离开 `shutOutKeys`；设置里它在单独一段「系统不显示：固定在收纳条里」，没有显示/隐藏控件、不能拖，收纳条右键也没有模式项，点它一律原地 AXPress（reveal 对它没用）。曾经按「模式是显示」过滤，用户把它点成隐藏后两段都没有它，也没有行可以点回来。位置没看出来时还有一条路：保存为隐藏的这类应用启动时被正常藏起来（这时它是普通的隐藏行），一改成显示就同时离开 `concealed` 和遍历；`unlistedKeys`（上次刷新还在列表、这次哪都不在、应用还在跑）让它留着行，3 秒后去问它自己的 AX 树（`Watch.eagerPatience`；`setMode` 里 `shutOutWatch.forget` 让改模式后重新问）。查「图标不见了」先看那个应用装在哪里（`ps -o comm= -p <pid>`），不要先怀疑 «。
- 「全部隐藏」是 `bulkHiddenKeys`：叠在保存的模式上（只含应用图标，不含系统图标），收纳条列出它们，`currentModel()` 带上它们，「全部显示」「恢复」或改任何一个图标时清掉。
- **多显示器（0.1.8）**：macOS 给每块屏画一条菜单栏，同一个状态项每条栏上各有一份（`engine.barCopies()`），`EngineSnapshot` 只留主屏那份。所以：① 每块有菜单栏的屏一个 •••（`controlSlots`，关掉「显示器具有单独的空间」时只有主屏有）；② ••• 只看自己那条栏上的图标（`barIcons` → `ControlLayout`），判断在不在某条栏要同时看 x 和 y（上下摆放的屏 x 完全重叠）；③ ••• 的纵坐标永远从那块屏的菜单栏算，不保留旧值（曾经只更新 x，用户那边 ••• 停在屏幕右下方）；被外部移出菜单栏时不等下一次遍历，当场放回（`controlDidMove`）；④ 收纳条开在点击的 ••• 或鼠标所在的屏（`anchorDisplayID`，关闭后回到主屏）；从外接屏点系统图标要点那条栏的副本（`pressAim`），AXPress 只在图标位置就在这块屏时才用。不要用「在屏幕右半边」这类判断：窄屏或图标多时不成立。
- ••• 的颜色：控件面板的 `appearance` 取当前桌面的菜单栏外观（`MenuBarLook`，`SLSGetMenuAppearanceThemeOnSpace`：0 浅、1 深；不建状态项，不要屏幕录制），不跟 `NSApp.appearance`（用户在 YoungBar 里选的外观）。切桌面（`activeSpaceDidChangeNotification`）和每次刷新都同步。YoungBar 状态项按钮的外观**启动后不再变**，只用来回退：接口没了，或者第一次刷新时和按钮对不上（`checkMenuBarTheme`：调用失败也读成 0，宁可不跟桌面，也不要在深色栏上画深色 •••）。面板用 `.vibrantDark` / `.aqua` 这一对：`.darkAqua` 比旁边的图标暗，`.vibrantLight` 比旁边的图标淡。
- **••• 跟着菜单栏走**（`BarPresence`，2026-12-02）：••• 是浮在菜单栏上的独立窗口，菜单栏收起时它要跟着收起（透明、不接鼠标），画出来时跟着回来，自己的收纳条开着时一直在。菜单栏会收起的三种情况：应用全屏（桌面类型 `SLSSpaceGetType` 为 4）、系统「自动隐藏和显示菜单栏」（`_HIHideMenuBar`）、前台应用自己隐藏菜单栏（`NSApp.currentSystemPresentationOptions` 里有 autoHideMenuBar / hideMenuBar：IINA 的旧式全屏、游戏；原生全屏时这个值是 0）。三种都不成立时什么都不问，••• 一定显示。成立时**问 MenuBarAgent**：`AXUIElementCopyElementAtPosition(MenuBarAgent 的应用元素, 图标位置)`，菜单栏画着时答图标，收起时答「未实现」（-25208），和菜单栏本身差不到 0.1 秒；只问它，不打扰前台应用。问的位置是这条栏右端看得见的图标（每次遍历算；Apple 自己的优先，不到 1 毫秒；第三方图标每次 20–30 毫秒，连续慢就少问）。**「没有」只在这个图标答过「有」之后才算数**（`provenSpots`，活动栏和非活动栏分开记）：答不出来的屏幕或系统上，••• 不能因此凭空消失（issue #10 的教训）。问不出来时退回旧信号：桌面空间看窗口服务器有没有列出这块屏的菜单栏窗口（24 层；收起时不在屏幕列表里，滑动时位置在变），全屏空间看前面窗口的 `AXFullScreen` 加鼠标在不在菜单栏那一条（全屏空间里菜单栏窗口一直报在原位，用不了）。菜单栏可能收起期间每 0.2 秒看一次（`barWatch`）；已经收起、鼠标不在顶部附近时每 0.5 秒问一次。量过、没用的：窗口列表里 MenuBarAgent 自己的窗口（始终标成不在屏幕上）、菜单栏窗口的透明度和变换（不变）、图标的 AX 位置（收起时也不变）。
- 刷新：每次刷新是一次完整 AX 遍历，耗 CPU。收纳条/设置打开或有定时展开时 1 秒一次，空闲 4 秒一次；应用启动退出、唤醒、显示器变化立即刷新。设置窗口不可见时不要重建它的模型。
- 溢出：macOS 27 菜单栏满时在左端（刘海右侧）放一个 «，放不下的项 AX 位置互相重叠地堆在那里。判断规则在 `YoungBarCore/Overflow.swift`（与 Pelmet `PlacementGeometry.overflowTrapped` 相同）。

- 收纳条显示**应用图标**（系统项用 SF Symbol），打开时不临时 reveal 任何东西。截图方案（缓存菜单栏像素、显示拍摄时间、AX 实时文字）试过并被用户否决：分辨率低、发糊；会变的数值应该留在菜单栏常显区。
- 点收纳条里的第三方项：对隐藏状态下的 AXMenuBarItem 直接 AXPress（不 reveal、不动鼠标、••• 不漂移）；系统项没有 AXPress，才 reveal + 点击，点击时隐藏光标。
- **AXPress 返回成功不等于打开了**（2026-12-11，小红书反馈）：哔哩哔哩的状态项对 AXPress 回 0、什么都不做，只有真实点击才开窗口。所以原地按之后 1 秒内要看到结果（应用的窗口集合变了、它到前台、按下被菜单挡住 ≥0.3 秒、系统焦点到了它的进程；状态项的菜单不一定出现在 CGWindowList 里，所以焦点那条不能省），没有就走 `revealAndClick`，并把应用记进 `pressIgnoredBundles`（只在内存，本次运行有效）。查「点了没反应」先看 `events.log` 里的 `pressed in place` / `showed nothing` 行；外部可以用 `AXUIElementPerformAction` 直接按那个应用 `AXExtrasMenuBar` 的子项来验证。
- 日期与控制中心位置由 macOS 固定，不能拖；**可以隐藏**。
