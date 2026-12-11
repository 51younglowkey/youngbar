# YoungBar 0.2.5 更新日志

## 修复

- 收纳条里有的图标点了没反应

## 要求

- macOS 27 或更新，Apple 芯片的 Mac；更早的系统（macOS 26 及以前）打不开
- 设备控制与数据访问（辅助功能）权限；不需要屏幕录制

## 说明

- 从收纳条点第三方应用的图标时，YoungBar 先不把它放回菜单栏，直接「按」一下（不动鼠标、菜单栏不跳）。有的应用对这一下回答「好了」，却什么都不做（本机复现的是哔哩哔哩），于是点多少次都打不开（小红书用户反馈）
- 现在按下后 1 秒内没看到这个应用弹出菜单或窗口，就把图标临时放回菜单栏、真的点一下；之后再点这个应用直接这样点，不再等
- 用户说的「重启后才能点开」没有在本机复现：同一个图标走哪种点法要看它当时在菜单栏上的位置，所以可能时好时坏，这是推断。如果更新后还有点不开的图标，请先点一下它，再右键 •••「复制诊断信息」发给我，诊断里现在会写这一下是怎么点的
- 在一台刘海屏 MacBook（macOS 27.0.1，单屏）上实测过；macOS 27.2 和外接显示器没有测

# English

## Fixed

- Some icons in the strip did nothing when clicked

## Requirements

- macOS 27 or later on an Apple silicon Mac; earlier systems (macOS 26 and before) can't open it
- Device Control and Data Access (Accessibility) permission; no screen recording

## Notes

- When you click a third-party app's icon in the strip, YoungBar first "presses" it without putting it back on the menu bar (the pointer doesn't move and the bar doesn't shift). Some apps answer that press with "done" and do nothing (the one reproduced here is bilibili), so no number of clicks opened them (reported by a user on Xiaohongshu)
- Now, if the app shows no menu or window within a second of the press, YoungBar puts the icon back on the bar for a moment and really clicks it; later clicks on that app go straight to the click, without the wait
- The report that it only works again after a restart was not reproduced here. Which way an icon is clicked depends on where it sits on the bar at that moment, so it can work one time and not the next; that is an inference. If an icon still won't open after the update, click it once, then right-click ••• → Copy Diagnostics and send it over; the report now says how the click was made
- Checked on one notched MacBook (macOS 27.0.1, a single display); not checked on macOS 27.2 or with external displays

## 校验 / Checksum

```sh
shasum -a 256 -c YoungBar-0.2.5.zip.sha256
```

对应源码 / Corresponding source：本 tag（`v0.2.5`）的源码归档 / this tag's source archive.
