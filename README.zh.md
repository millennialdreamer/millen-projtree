# 项目树 (ProjTree)

[English](./README.md) · **中文** · 日本語（网页内，`?lang=ja`）

**项目树首先是一种拆东西的方法，不是非用不可的工具。** 把任何团队、目标或项目拆成一棵任意深的树，每个节点回答同样几个问题：是什么、谁负责、为什么有它、里面有多少、健不健康。一直拆到每片叶子都能落到一个人手上去做。

这个方法可以放进你本来就在用的任何工具：Markdown 大纲、带 `parent_id` 列的表格、Notion、流程图、你自己的代码。字段、状态、模板和存储都可以随便改，见 [CUSTOMIZE.md](CUSTOMIZE.md)。

> 大纲工具（Workflowy/Roam/Tana）偏个人笔记，脑图工具（Xmind/Miro）偏画图。项目树补的空位是：**一棵多人共用、人员、角色、交付物和状态都挂在节点上的树**。

## 可选：参考网页

仓库里还附了一个 `index.html`，是这个方法的一份单文件参考实现。它只是参考，不是必需：可以照抄、改掉，也可以完全不用。

下载后双击打开即可。不用服务器、不用注册，也没有公共网址：数据保存在你自己的浏览器里（localStorage），刷新不丢，随时导出 JSON。

团队要共用一个链接，就把同一个文件放到你自己的静态托管（GitHub Pages、Netlify、公司内网都行）；要多人实时协作，再接上你自己的 Supabase 项目，见 [SETUP.zh.md](SETUP.zh.md)。没有中心服务，每个团队各架一份。

![项目树界面预览](./screenshots/preview.png)

## 参考网页能做什么（v0.3）

*   **零部署架构**：单 HTML 文件交付，无外部 CDN 依赖，双击即可运行，保障数据隐私与安全。
*   **递归树编辑**：支持无限层级节点搭建，可自由展开、折叠、新增或删除项目节点，灵活适应复杂结构。
*   **撤销 / 重做**（v0.3）：60 步历史快照，⌘Z 撤销、⌘⇧Z 重做，工具栏按钮联动；协作收到远端改动时自动清栈，绝不回退掉同伴的改动。
*   **全局搜索**（v0.3）：`/` 或 ⌘K 唤起，实时过滤并高亮命中，自动保留祖先路径上下文。
*   **键盘优先 · 无障碍**（v0.3）：完整 WAI-ARIA 树导航（↑↓ 移动、←→ 折叠展开、Enter 编辑、Delete 删除），roving tabindex、可见焦点环、屏幕阅读器朗读标签，`?` 唤出快捷键面板，达 WCAG 基线。
*   **五字段节点**：每个节点包含名称、负责人、简介、人数及状态（在岗/部分/缺口），满足基础管理需求。
*   **字段模板系统**（v0.2）：内置十二种场景模板——通用 / 组织架构 / OKR / 项目分解 / 客户管道 / 内容日历 / 招聘管线 / 路线图 / 风险登记 / 活动筹备 / GTD / 战略地图，字段标签与状态名随模板自动适配；模板随 JSON 导出携带，团队导入即对齐规范基线。
*   **节点批注**（v0.2）：每个节点可添加多行批注，直接展示在卡片内容区下方，补充上下文与备忘信息。
*   **底部统计条**（v0.3）：实时显示节点总数与在岗/部分/缺口分布，随搜索自动联动。
*   **Apple 设计美学**：界面遵循 Apple 设计规范，支持浅色/深色自动切换，采用 Liquid Glass 效果、Squircle 大圆角及 SF 字体。
*   **多语言支持**：内置中文、日文、英文三种语言包，可无缝切换界面语言，适应国际化团队。
*   **云端协作**（v0.3）：邮箱 Magic Link 登录（无需 Google 账号），自动创建个人工作区，生成 7 天有效邀请链接，成员实时同步（~300ms），Local-first 架构断网全功能可用。**增量 diff 同步**：仅推送有改动的行并同步删除，同伴对其他节点的并发编辑绝不会被覆盖丢失。
*   **数据持久化**：localStorage 主写入（零延迟），Supabase 后台异步同步（800ms 防抖），支持 JSON 格式导入导出。
*   **嵌入友好**：支持 iframe 紧凑布局模式（?embed 参数），预留飞书、钉钉、WPS 等企业 IM 集成接口。

## 作为 Claude Skill 安装

```bash
claude plugin marketplace add millennialdreamer/millen-projtree
claude plugin install millen-projtree@millen-projtree
```

装完后在 Claude Code / Claude Cowork 里直接说"帮我建一棵 OKR 树"/"拆解这个项目的 WBS"/"画下团队的组织架构"——Claude 会在你本来用的工具里把树排出来，想用附带的网页也可以。

## 开发路线图

*   ✅ **v0.1**：单 HTML MVP，五字段节点，Apple 设计，三语言，localStorage，JSON 导入导出。
*   ✅ **v0.2**：字段模板系统（六种场景）· 节点批注 · 规范基线随 JSON 携带。
*   ✅ **v0.3**：接入 Supabase 实现云协作，支持邮箱 Magic Link 登录（无需 Google 账号）、个人工作区、邀请链接、实时多人同步（~300ms）、Local-first 离线全功能。
*   **下一步**：飞书、钉钉、WPS 嵌入式布局。

详细改动见 [CHANGELOG.md](CHANGELOG.md)。

## 应用场景

*   **个人项目规划**：拆解任务层级，追踪进度状态。
*   **团队组织架构**：可视化人员分布与在岗情况。
*   **OKR 目标管理**：利用模板系统对齐目标与关键结果。
*   **客户资源管理**：记录客户层级关系与跟进状态。

## 云端配置

> 云端功能**默认关闭**。`SUPABASE_CONFIG.url` 为空时网页完全离线运行，Supabase SDK 不会加载。

配置步骤见 **[SETUP.zh.md](./SETUP.zh.md)**。

## 技术栈

*   原生 HTML5 / CSS3 / JavaScript (ES6+)
*   LocalStorage API
*   无构建工具，无第三方依赖

## 开源协议

MIT License

<!-- more-from-author:start -->

## 觉得有用

给 [millen-projtree](https://github.com/millennialdreamer/millen-projtree) 点个 ⭐，别人才搜得到它。有问题、想法，或者用它做了什么，欢迎[发个讨论](https://github.com/millennialdreamer/millen-projtree/discussions)。

同一作者的其他项目：

- [millen-prism](https://github.com/millennialdreamer/millen-prism): 按收藏率而不是点赞给小红书、B站、抖音内容排序
- [millen-cheaplane](https://github.com/millennialdreamer/millen-cheaplane): MCP 服务：把杂活交给便宜模型，省下主力模型的额度
- [millen-reels](https://github.com/millennialdreamer/millen-reels): 三个技能合起来做一条解说短片：结构、画面、配乐
- [millen-plotreel](https://github.com/millennialdreamer/millen-plotreel): 一句想法排成故事结构，逐句写口播
- [millen-vfreel](https://github.com/millennialdreamer/millen-vfreel): 给一个话题，出一条每句都有出处的竖屏解说片（Remotion）
- [millen-tunereel](https://github.com/millennialdreamer/millen-tunereel): 给视频挑一首现成的配乐并铺好
- [millen-mirage](https://github.com/millennialdreamer/millen-mirage): 浏览器自动化被限流时提前知道，别等到封号

<!-- more-from-author:end -->
