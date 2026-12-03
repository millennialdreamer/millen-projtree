# Make it yours

projtree is an idea (a recursive tree where every node answers the same questions), and `index.html` is one small, editable way to use it. Nothing here is required. Copy the file, change what you like, keep what you don't touch. It is MIT licensed and has no build step: edit, save, reload.

Don't want a web page at all? Use the same idea in a Markdown outline, a spreadsheet with a `parent_id` column, a wiki or a diagram. See the table in [SKILL.md](SKILL.md).

Line numbers below are approximate; search for the name in the file.

## Fields and status names

| What | Where in `index.html` |
|---|---|
| Default field labels (Lead, Description, People, Notes) and status names | the `I18N` object: keys `f_director`, `f_subtitle`, `f_people`, `f_notes`, `b_have`, `b_partial`, `b_gap`, one block per language (`zh`, `ja`, `en`) |
| Labels per use case | `TEMPLATE_LABELS`: each template overrides the same keys |
| Which templates exist and their order | `TEMPLATE_IDS` |
| Template names in the picker | `tmpl_<id>` keys in `I18N` |

### Add your own template

1. Add an id to `TEMPLATE_IDS`, e.g. `'research'`.
2. Add its labels to `TEMPLATE_LABELS.research` for each language you use (`zh`, `en`, `ja`; a missing language falls back to the `zh` labels, and a missing key to the default label).
3. Add `tmpl_research: "Research"` to each `I18N` block.

### More or different fields

The node edit form is `#nodeModal` (inputs `fName`, `fDir`, `fSub`, `fPpl`, `fBadge`, notes); the card is built in `renderNode`. Extra values fit in `node.meta` (it already holds `people`, `notes`, `badge`), so local save, JSON import and export keep them without other changes. If you use cloud sync, `meta` is a `jsonb` column in `supabase-setup.sql`, so it is stored as well; give it a quick test after your change.

### More or fewer status steps

Status is `meta.badge` with the values `have`, `partial`, `gap`. To add one, add a value, a label key (e.g. `b_review`), a colour class (`.b-review`, next to `.b-have`), an `<option>` in `#fBadge`, a case in `ariaLabelFor`, and count it in the stats bar (search `badge==='have'`).

## Look and feel

- Colours: CSS variables at the top of the file (`--accent`, `--green` and the dark-mode block).
- Font, radius, spacing: the same `:root` block.
- Language: `?lang=zh|en|ja`; add a language by copying an `I18N` block.
- Compact embed layout: `?embed=feishu`.

## Data

- Browser storage key: `STORE_KEY` (`projtree-v1`). Change it to run two separate copies on the same host.
- Export format: `exportJson` / `importJsonText`. Each project has a flat `nodes` list linked by `parent_id`.

## Cloud (optional)

- Leave `SUPABASE_CONFIG` empty and the page never loads the cloud SDK.
- To collaborate, create your own Supabase project, run `supabase-setup.sql`, and fill `SUPABASE_CONFIG` with its URL and anon key ([SETUP.md](SETUP.md)).
- Prefer another backend? The cloud code is one block (search `v0.3: Supabase`). Replace it with your own sync, or remove it.

## Host it anywhere

It is one static file. Put it on GitHub Pages, Netlify, Vercel, an intranet server or a shared drive, or just double-click it.
