# Deskrawl Local Adventure（Windows 本地单机原型）

这是基于 Godot 4.7.2 的原生 Windows x64 桌面项目，不是 HTML 包装程序。游戏使用本地存档，没有账号登录、在线服务、遥测、分析或远程 CDN 资源。

## 下载 Windows 版

前往 [GitHub Releases](https://github.com/Long778899/file/releases)，下载 `Deskrawl-Local-Windows-v0.2.0-x64.zip`。解压后运行 `Deskrawl-Local-Windows.exe`。

## 当前内容

- 四个职业及每个职业八项主动/被动技能列表。
- 本地沙盒设置：当前角色等级、技能点、新旅程预设、攻击/掉落/经验/金币倍率。
- 装备掉落、品质颜色、背包、穿戴/出售、自动穿戴及本地存档。
- 简化路线节点和自动战斗。
- 原游戏资源包中的部分美术与特效贴图。

## 尚未完成

这是早期原生原型，不是 1:1 复刻。原 Unity 的骨骼动画控制器、完整逻辑，以及逐技能匹配的攻击/法术动画效果尚未移植完成。目前战斗以人物/怪物立绘、程序化短位移和少量序列帧特效表现。Windows EXE 在 Linux 导出并检查过 PE32+ x64 格式，但未在 Windows 机器上实际启动验证。

构建方式见 [`docs/BUILD.md`](docs/BUILD.md)，变更见 [`CHANGELOG.md`](CHANGELOG.md)，第三方声明见 [`THIRD-PARTY-NOTICES.txt`](THIRD-PARTY-NOTICES.txt)。
