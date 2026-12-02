# YoungBar 0.2.4 更新日志

## 修复

- 菜单栏自动隐藏时，••• 跟着一起收起
- 播放器自己的全屏里，••• 不再留在画面上

## 优化

- ••• 和菜单栏同时收起、同时回来

## 要求

- macOS 27 或更新，Apple 芯片的 Mac；更早的系统（macOS 26 及以前）打不开
- 设备控制与数据访问（辅助功能）权限；不需要屏幕录制

## 说明

- 以前只有应用进了系统的全屏（单独占一个桌面）时，••• 才跟菜单栏一起收起。另外两种收起方式没管：系统设置里的「自动隐藏和显示菜单栏」，和应用自己把菜单栏藏起来（IINA 的「旧式全屏」、一些播放器和游戏）。这两种情况下 ••• 会独自留在屏幕顶部（小红书用户反馈）
- 现在 ••• 跟着菜单栏本身走：菜单栏收起它就收起，鼠标移到屏幕顶部、菜单栏滑下来时一起回来；收纳条开着时它一直在
- 在一台刘海屏 MacBook（单屏）上实测过：系统设为自动隐藏、应用自己隐藏菜单栏、IINA 的两种全屏、系统全屏。外接显示器、多显示器、分屏全屏没有测；如果 ••• 该在的时候不在，或者该收的时候没收，请右键 ••• →「复制诊断信息」发给我，诊断里现在会写 ••• 是按什么收起的
- 文档更正：FAQ 第 7 条以前说图标设成「显示」却不在菜单栏是因为签名，实际是因为应用不在「应用程序」文件夹（0.2.3 已经按这个处理，文档当时漏改）

# English

## Fixed

- With an auto-hiding menu bar, the ••• hides with it
- In a player's own full screen, the ••• no longer stays on screen

## Improved

- The ••• leaves and returns together with the menu bar

## Requirements

- macOS 27 or later on an Apple silicon Mac; earlier systems (macOS 26 and before) can't open it
- Device Control and Data Access (Accessibility) permission; no screen recording

## Notes

- Until now the ••• left with the menu bar only when an app went into the system's full screen (a desktop of its own). Two other ways a bar goes away were not handled: "Automatically hide and show the menu bar" in System Settings, and an app hiding the bar for itself (IINA's "legacy full screen", some players and games). In both the ••• stayed alone at the top of the screen (reported by a user on Xiaohongshu)
- Now the ••• goes by the menu bar itself: it leaves when the bar does and comes back when the pointer reaches the top of the screen and the bar slides down; it stays while its strip is open
- Checked on one notched MacBook (a single display): the system set to hide the bar, an app hiding the bar for itself, both of IINA's full-screen modes, the system's full screen. Not checked: external or multiple displays, split-view full screen. If the ••• is missing when it should be there, or stays when it shouldn't, right-click ••• → Copy Diagnostics and send it over; the report now says what the ••• goes by
- A correction to the docs: FAQ item 7 used to say an icon set to Show stays off the bar because of the app's signature. The reason is that the app isn't in the Applications folder (0.2.3 already works that way; the FAQ was missed then)

## 校验 / Checksum

```sh
shasum -a 256 -c YoungBar-0.2.4.zip.sha256
```

对应源码 / Corresponding source：本 tag（`v0.2.4`）的源码归档 / this tag's source archive.
