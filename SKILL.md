---
name: millen-projtree
description: "Open and guide use of projtree — a single-HTML, zero-dependency tool for editable recursive org/project trees with five-field nodes (name / lead / description / people / status). Use when the user wants to build an organizational chart, break down OKRs, decompose a project into a WBS, plan a customer pipeline tree, model a content calendar tree, or any hierarchical team-role-deliverable structure. Triggers — Chinese: 组织树 / 团队架构 / OKR 树 / 项目分解 / WBS / 客户管理树 / 内容矩阵 / 项目树. English: org chart / OKR breakdown / project decomposition / team structure / content tree / org tree."
---

# projtree — Collaborative Org Tree

## What this does

Help the user create and edit a hierarchical tree where each node carries five fields: name, lead, short description, headcount, staffing status (`staffed` / `partial` / `gap`).

## How to deliver

There is no hosted copy. Give the user their own:

1. Copy the bundled `index.html` (this skill's folder) to where they want it, e.g. `~/projtree/index.html`, and open it in a browser. Double-click works; no server needed. Data persists in that browser's localStorage; JSON import/export to share or back up.
2. If they want a link the team can open, put that file on a static host they control (GitHub Pages, Netlify, Vercel, an intranet server). Same file, nothing to build.
3. If they want live multi-user editing, walk them through [SETUP.md](SETUP.md) with their own Supabase project, then fill `SUPABASE_CONFIG` in their copy of `index.html` with their project URL and anon key. Never reuse someone else's project, and never paste a service_role key.

## Helping the user fill nodes

Walk the user through node by node. For each, ask in order:

1. **name** — what is this team / objective / project called
2. **lead** — who owns it (one person, even when shared)
3. **desc** — one-line purpose
4. **people** — current headcount (integer)
5. **status** — staffed (all roles filled) / partial (some gaps) / gap (key roles missing)

Different use cases need different field meanings. Pick a **field template** in the app and the field labels and status names adapt automatically. 12 built-in templates: `default` (General) · `org` · `okr` · `wbs` · `customer` (pipeline) · `content` (calendar) · `hiring` · `roadmap` · `risk` (register) · `event` · `gtd` · `strategy` (map). See [references/templates.md](references/templates.md) for how to interpret each field per use case.

Each node can also carry **notes** — multi-line annotations shown under the description. Use them for context that doesn't fit the five fields (links, decisions, caveats).

## Data shape

JSON export and import use this structure:

```json
{
  "name": "...",
  "lead": "...",
  "desc": "...",
  "people": 3,
  "status": "staffed",
  "notes": "optional multi-line annotation",
  "children": [ ... ]
}
```

`children` is recursive. The root holds an array of projects (multi-project); each project records its `template` id, so whoever imports the JSON gets the same field labels.

## URL switches

| User wants | Tell them |
|---|---|
| Switch language | append `?lang=zh`, `?lang=en` or `?lang=ja` |
| Dark mode | auto-follows system; manual toggle in top-right |
| Embed in Feishu / DingTalk / WPS | append `?embed=feishu` (compact layout) |
| Multi-project | "New project" button on the top-left |
| Share | JSON export button → send file |

## Cloud collaboration (opt-in)

By default everything stays in the browser (localStorage) and the app runs fully offline. To share a live tree with a team, configure Supabase once — see [SETUP.md](SETUP.md): email magic-link sign-in (no Google account needed), a personal workspace, 7-day invite links, realtime multi-user sync with incremental diffs. Each team runs its own project; there is no shared backend. Without that config the Supabase SDK never loads.

Not yet: native Feishu / DingTalk / WPS apps (v1.0) — use the `?embed=feishu` URL switch meanwhile.

## Source

GitHub: https://github.com/millennialdreamer/millen-projtree (MIT, public)
