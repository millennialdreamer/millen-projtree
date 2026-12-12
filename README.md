[中文](./README.zh.md) · **English** · 日本語 (in-app, `?lang=ja`)

# millen-projtree (Project Tree)

**projtree is a way to break things down, not an app you have to adopt.** Take any team, goal or project and split it into a tree of any depth, where every node answers the same few questions: what it is, who owns it, why it exists, how much is in it, and how healthy it is. Keep splitting until every leaf is something one person can act on.

You can do that in whatever you already use — a Markdown outline, a spreadsheet with a `parent_id` column, Notion, a diagram, your own code. Fields, statuses, templates and storage are all yours to change: see [CUSTOMIZE.md](CUSTOMIZE.md).

> Outliners (Workflowy/Roam/Tana) are for personal notes; mind maps (Xmind/Miro) are for drawing. The gap projtree fills is a **shared tree where people, roles, deliverables and status all hang on the nodes**.

## Install

**Claude Code**, as a plugin:

```bash
claude plugin marketplace add millennialdreamer/millen-projtree
claude plugin install millen-projtree@millen-projtree
```

Then in any Claude Code / Claude Cowork session just say "build me an OKR tree" / "lay out our team org chart" / "decompose this project into a WBS" — Claude will lay out the tree in the tool you already use, or in the bundled page if you want it.

## Optional: the reference web page

This repo also ships `index.html`, a single-file page that implements the idea. It is a reference, not a requirement — copy it, change it, or ignore it.

Download it and double-click it. No server, no account, no hosted copy: data lives in your browser (localStorage), survives refresh, and exports to JSON anytime.

For a shared link, put the same file on any static host you control (GitHub Pages, Netlify, your intranet); for live collaboration, point it at your own Supabase project — see [SETUP.md](SETUP.md). There is no central service; every team runs its own copy.

![preview](./screenshots/preview.png)

## What the reference page does (v0.3)

- **Editable recursive tree** — unlimited depth, full CRUD
- **Undo / redo** — 60-step history, `⌘Z` / `⌘⇧Z`, toolbar buttons (collab-safe: cleared on remote sync)
- **Global search** — `/` or `⌘K`, live filter with match highlight, keeps the ancestor path visible
- **Keyboard-first & accessible** — full WAI-ARIA tree navigation (↑↓ move, ←→ collapse/expand, Enter edit, Delete remove), roving tabindex, focus ring, screen-reader labels; shortcuts panel via `?`
- **Multi-project** — start from scratch or import JSON
- **Five-field nodes** — name / lead / description / people / status (staffed / partial / gap)
- **Field-template system** — 12 built-in templates (General · Org Chart · OKR · WBS · Customer Pipeline · Content Calendar · Hiring · Roadmap · Risk Register · Event · GTD · Strategy Map) — field labels and status names adapt to the use case; template travels with JSON export as a shared baseline
- **Node annotations** — multi-line notes per node, rendered inline below the description
- **Stats bar** — live node count + status breakdown, follows the active search
- **Cloud collaboration** — Email magic link sign-in via Supabase (no Google account required), personal workspace auto-created on first login, invite members via 7-day link, realtime multi-user sync (~300ms), local-first (works offline). **Incremental diff sync**: only changed rows are pushed and deletes propagate, so a collaborator's concurrent edits to other nodes are never clobbered
- **Apple aesthetics** — light + auto dark, Liquid Glass topbar, 18px squircle, SF font stack, tabular-nums
- **i18n** — Chinese / Japanese / English, switch on the fly (`?lang=` URL param supported)
- **Persistent** — localStorage primary, Supabase cloud secondary (800ms debounce)
- **JSON import / export** — human-readable, shareable
- **iframe-friendly** — `?embed=feishu/dingtalk/wps` for compact embedded layout

## Roadmap

- ✅ **v0.1** — single-HTML MVP, five-field nodes, Apple UI, i18n, localStorage, JSON import/export
- ✅ **v0.2** — field-template system (6 templates) · node annotations · baseline specs in JSON export
- ✅ **v0.3** — Supabase cloud collaboration: email magic link login (no Google account required), workspace, invite link, realtime multi-user sync, local-first offline
- **Next** — Feishu / DingTalk / WPS embedded layouts

See [CHANGELOG.md](CHANGELOG.md) for details.

## Use cases

OKR breakdown · Org charts · Product requirement trees (WBS) · Knowledge management · Customer pipeline tree · Personal GTD · Team intro pages · Roadmaps

## Cloud setup

> Cloud features are **opt-in**. When `SUPABASE_CONFIG.url` is empty the app runs 100% offline — the Supabase SDK never loads.

See **[SETUP.md](./SETUP.md)** for the Supabase configuration guide.

## Tech stack

Vanilla HTML5 + CSS3 + ES6+ · LocalStorage (primary) · Supabase (optional cloud) · zero build tool · zero bundler

## Contributing

Issues and pull requests are welcome: [open an issue](https://github.com/millennialdreamer/millen-projtree/issues).

## License

MIT. See [LICENSE](LICENSE).

<!-- more-from-author:start -->

## If it helped

A ⭐ on [millen-projtree](https://github.com/millennialdreamer/millen-projtree) is how other people find it. Questions, ideas, or what you made with it: [open a discussion](https://github.com/millennialdreamer/millen-projtree/discussions).

More from the same author:

- [millen-prism](https://github.com/millennialdreamer/millen-prism): rank social posts by save-rate instead of likes (Xiaohongshu, Bilibili, Douyin)
- [millen-cheaplane](https://github.com/millennialdreamer/millen-cheaplane): an MCP server that hands grunt work to cheap models and keeps your premium quota
- [millen-reels](https://github.com/millennialdreamer/millen-reels): three skills that make a short explainer video: structure, video, music
- [millen-plotreel](https://github.com/millennialdreamer/millen-plotreel): story structure and voiceover, line by line, from a one-line idea
- [millen-vfreel](https://github.com/millennialdreamer/millen-vfreel): a news topic in, a sourced vertical explainer video out (Remotion)
- [millen-tunereel](https://github.com/millennialdreamer/millen-tunereel): score a video with music that already exists
- [millen-mirage](https://github.com/millennialdreamer/millen-mirage): know when your browser automation is being throttled, before you are banned

<!-- more-from-author:end -->
