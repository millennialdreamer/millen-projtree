---
name: millen-projtree
description: "A way of thinking about structure, not a required app: break any team, goal or project into a recursive tree where every node answers the same few questions (what it is, who owns it, why it exists, how much is in it, how healthy it is), then build that tree in whatever the user already works in: a Markdown outline, a spreadsheet, Notion, a diagram, their own code, or the optional bundled single-file web page, which they are free to change. Use when the user wants an org chart, an OKR breakdown, a project decomposition (WBS), a customer pipeline tree, a content calendar tree, or any hierarchy of teams, roles, deliverables and status. Triggers: Chinese 组织树 / 团队架构 / OKR 树 / 项目分解 / WBS / 客户管理树 / 内容矩阵 / 项目树; English org chart / OKR breakdown / project decomposition / team structure / content tree / org tree."
---

# projtree: the tree idea

projtree is an idea first. The bundled `index.html` is one way to use it, not the way. Never push the user into the page: start from the idea, build it in the tool they already use, and change anything that does not fit them.

## The idea

1. **One tree, any depth.** The top is the whole thing (a company, a goal, a launch). Each child is a piece of its parent. Keep splitting until every leaf is something one owner can act on.
2. **Every node answers the same questions.** The default set is five fields:
   - **name**: what this piece is called;
   - **lead**: the single person who owns it;
   - **desc**: one line on why it exists;
   - **people** (or any number): how much is in it, such as headcount, hours or budget;
   - **status**: how healthy it is.
3. **Health is a small scale the team agrees on.** The default has three steps (fine / partly / missing). What each step means changes with the use case, so write the meanings down once.
4. **Look at the gaps, not the boxes.** The tree is useful because it shows where a node has no owner, no people or a bad status, and how that rolls up.

All of this is adjustable. Rename the fields, drop some, add others (deadline, budget, link, priority), use four status steps instead of three. Keep only the rule that every node at a level answers the same questions, so the tree can be compared and rolled up.

## How to work with the user

1. Ask what the tree is for and where they want to keep it. Default to what they already use; offer the bundled page only if they have nothing or want a quick visual.
2. Agree on the fields and the status scale before filling nodes. [references/templates.md](references/templates.md) has field meanings for common cases (org chart, OKR, WBS, customer pipeline, content calendar). Use them as starting points and edit freely.
3. Fill top down, one node at a time: name, lead, desc, number, status. Keep extra context in notes rather than adding fields too early.
4. When the tree is filled, point out the gaps: leaves without a lead, bad statuses, branches whose numbers do not add up.

## Ways to build it (pick one, or the user's own)

| Where | How the tree looks |
|---|---|
| Markdown or plain text | nested bullet list with fields after the name, e.g. `- Frontend · Lead: Ana · 4 · partial · builds shared UI` |
| Spreadsheet | one row per node with `id`, `parent_id` and one column per field; filter by status to see gaps |
| Notion, Obsidian, Feishu or another wiki | nested pages or toggles, or a database with a parent relation |
| Diagram | Mermaid `flowchart TD` or a mind map, with status as colour |
| Their own code | the JSON shape below, or their own schema |
| The bundled page | copy `index.html` and open it in a browser; works offline |

## The bundled page (optional, made to be changed)

`index.html` is a single file with no build step and no dependencies. It stores data in the browser, imports and exports JSON, has 12 field templates, notes, search, undo and three languages (`?lang=zh|en|ja`). There is no hosted copy and no shared backend: whoever uses it runs their own copy.

The user may change it any way they like (MIT licence). [CUSTOMIZE.md](CUSTOMIZE.md) shows where to change field names, status names, templates, colours, the storage key and the cloud backend. When the user asks for something the page does not do, edit their copy of the file instead of telling them it cannot.

Live multi-user editing is opt-in: they create their own Supabase project and fill `SUPABASE_CONFIG` in their copy ([SETUP.md](SETUP.md)). Never reuse someone else's project, and never paste a service_role key.

## JSON shape (a suggestion)

```json
{
  "name": "...",
  "lead": "...",
  "desc": "...",
  "people": 3,
  "status": "fine",
  "notes": "optional multi-line annotation",
  "children": [ ... ]
}
```

`children` is recursive. Rename or add keys to suit the user's fields. The bundled page uses its own internal names (each project has a flat `nodes` list linked by `parent_id`; `director` is lead, `subtitle` is desc, `meta.people`, `meta.notes`, and `meta.badge` = `have` / `partial` / `gap` is status) inside `{"format": "projtree", "version": 2, "projects": [...]}`; each project keeps its `template` id so the field meanings travel with the data. Convert between the two when moving data in or out.

## Source

GitHub: https://github.com/millennialdreamer/millen-projtree (MIT)
