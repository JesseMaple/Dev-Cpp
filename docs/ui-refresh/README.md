# Fluent Light 界面刷新

![Fluent Light 设计预览](fluent-light-preview.png)

> 上图是按新配色和标签方案制作的设计预览，**不是运行截图**。当前制作环境没有 Delphi/RAD Studio 编译器，因此尚未编译出可运行的新版 `devcpp.exe`；请在项目原本使用的 RAD Studio 版本中打开 `Source/devcpp.dproj` 做最终构建验证。

## 这次改了什么

- 新增 **Fluent Light** 外观：白色/浅灰蓝表面、更轻的边框、深蓝灰文字和 #2563EB 强调蓝。
- 统一 toolbar/menu 图标的蓝灰色调，并保留其它已有主题供用户随时切回。
- 重绘编辑器标签：浅色圆角活动页签、细分隔线、强调色下划线和更轻量的关闭图标。
- 标签关闭按钮、内边距和圆角会随系统 DPI 缩放；非活动标签文字也加深到可读的蓝灰色。
- 欢迎页的版本号和 Documentation 链接在 Fluent Light 下使用强调蓝，不再使用刺眼的红色。
- 环境选项的 Appearance 页与首次运行向导都增加 `Fluent Light` 项；同时修正了原先主题预览使用“当前主题”而不是“当前选中项”判断的问题。
- 全新的用户配置（或重置配置）默认使用 Fluent Light；已有配置不会被强制覆盖。

## 如何启用

1. 在 RAD Studio 中重新构建 `Source/devcpp.dproj`（Debug 或 Release）。
2. 如果你已有旧配置：打开 **Tools → Environment Options → Appearance**，选择 **Fluent Light**，点击 **OK**。
3. 想回到原主题：在同一列表选择其它样式并确认即可。`Windows Classic` 仍保留。

## 实现说明

- `Source/ModernUI.pas` 在运行时从项目已有的 `Flat UI Light` VCL 样式派生 Fluent Light（找不到时回退到 `Windows10`），设置调色板后注册成独立样式。这样不需要提交二进制 `.vsf`，也不改变现有的 VCL 样式分发方式。
- 主题构建失败时会静默回退到 `Windows10`，不会阻止 IDE 启动。临时 `.vsf` 在加载后立即清理。
- 新的配色常量集中在 `ModernUI.pas` 顶部；编辑器标签在 Fluent Light 下走新的绘制分支，其它主题仍使用原绘制逻辑。
- `Source/ModernUI.pas` 已加入 `Source/devcpp.dpr` 与 `Source/devcpp.dproj`。
- 独立打包管理器 `Packman.exe` 仍只支持旧的 0..3 样式：主程序传给它的新样式索引会安全映射到 Windows10，`Packman` 源码也增加了参数范围和非法数字的保护。
- Fluent Light 的派生依赖仓库已有的 `vcl-styles-utils` 样式克隆能力；升级 RAD Studio 大版本时应优先实测这条路径。

## 验证状态

已完成的静态检查：

- `cDelphiStyle`、`cSVGColor`、环境选项的 `ListBoxStyle` 与首次运行向导的 `cmbTheme` 均为 10 项，索引 9 对应 `Fluent Light`；首启预览图复用索引 7（Flat UI Light）的图片。
- 新单元调用的 `TStyleColor` / `TStyleFont` 枚举项均在项目自带的 `Vcl.Styles.Ext.pas` 支持列表中。
- 核对所有新增 `uses`、`dpr`/`dproj` 引用和文件编码；原有 CRLF/BOM 与文件尾换行保持不变。
- `git diff --check`（按该仓库 CRLF 约定）通过；设计预览已实际渲染并检查。

仍待编译器验证：

- 当前机器没有 `dcc32`、RAD Studio 或 Embarcadero 工具链，未能执行 Delphi 编译、链接或启动级 UI 交互测试。
- 首次在 Delphi 中构建时，建议重点检查 `ModernUI.pas` 的 `TStyleManager` 样式派生逻辑，以及 Fluent Light 下编辑器标签的点击关闭区域是否与当前 RAD Studio 的 `TPageControl` 度量一致。
