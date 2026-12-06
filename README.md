# 英语早读机（English Morning Reader）

Windows 桌面版「英语早读机」：面向英语早读/课堂默写的便携式绿色软件，作者 **2026计算机1班 喻灵智**。

- 官网/下载：见右侧 Releases（Velopack 安装包与增量包）
- 更新机制：软件内「设置 → 关于与维护 → 🔄 检查更新」直接从本仓库 Releases 检查并更新
- 数据目录：程序目录下 `UserData/`（词库、录音、日志），升级不会丢失

## 功能一览

| 模块 | 说明 |
| --- | --- |
| 早读主界面 | 大字朗读、音标、词性+中文分行显示、卡拉 OK 进度、连续朗读/伴奏/录音 |
| 词库 | 文件夹树 + 三态勾选 + 实时预览（词性/英文/音标/中文）、类型过滤、候选短语 |
| 默写 | 选词 → 全屏默写（英默中 / 中默英），5×4 自适应占格、不截断 |
| 听写 | 左侧题库格子（单击/框选）+ 右侧双环播放器：读两遍 → 停 1 秒 → 再读 → 等 N×语音时长 → 下一题 |
| 单词检测 | 看中文说英文 / 看英文说中文，点卡片显示答案，支持顺序/乱序与滑动翻页 |
| 小工具 | 设置 → 小工具：默写 / 听写 / 检测 / 抽取学号（默认 1–54，记住最大学号） |
| 更新 | 设置 → 关于与维护 → 检查更新（GitHub Releases + Velopack 增量更新） |

## 技术栈

- .NET 8（WPF，自包含 win-x64）
- SQLite（`Microsoft.Data.Sqlite`）本地词库；ECDICT 离线词典
- AVALONEDIT 编辑器；NAudio 录音/回放；WebView2 兜底 TTS
- Velopack 打包与增量更新（Setup.exe / Portable.zip / delta nupkg）
- 语音：Piper（英文本地）、系统中文语音（SAPI）、有道/浏览器兜底

## 目录结构

```
src/EnglishMorningReader          # 主程序（WPF）
  Core/                           # 路径、更新、TTS 等基础设施
  Data/                           # SQLite 仓储与设置
  Models/ Parsing/ Tts/ Ui/       # 模型、解析、语音、界面
Vendor/                           # 第三方依赖（piper 运行时、离线词典等，不直接入库）
Template/                         # 内置词库模板（HTML）
tools/                            # 打包与发布脚本
docs/                             # 发布说明、更新机制说明
```

> 说明：`Vendor/`、`ecdict_compact.db`、`*.onnx` 等大文件不入库；发布包通过 Releases 提供。

## 构建（开发者）

1. 安装 .NET 8 SDK；
2. 把 Piper 运行时（`piper.exe`/`espeak-ng-data` 等）与 `en_US-lessac-medium.onnx` 放到 `Vendor/` 对应位置；
3. 还原并构建：

```powershell
$env:NUGET_PACKAGES = "D:\nuget-packages"
dotnet restore
dotnet build src/EnglishMorningReader/EnglishMorningReader.csproj -c Release
```

## 打包与发布

Velopack 打包脚本：`tools/pack_versioned.ps1 -Version 2.10.0`，产物在 `D:\EarlyReaderPublish\Releases`：

- `EnglishMorningReader-<ver>-full.nupkg`
- `EnglishMorningReader-<ver>-delta.nupkg`（增量）
- `EnglishMorningReader-win-Setup.exe`
- `EnglishMorningReader-win-Portable.zip`

发布到 GitHub Releases 的步骤见 [docs/发布说明.md](docs/发布说明.md)。

## 许可

仅用于教学练习；第三方组件遵循各自许可证（Piper / Velopack / AvalonEdit / NAudio / WebView2 等）。
