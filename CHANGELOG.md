# Changelog

## [0.3.0] - 2026-12-05

### Security

- **Joining a workspace is checked on the server.** A new `SECURITY DEFINER` function, `redeem_invite(token)`, checks that the token exists, is unused and has not expired, marks it used and adds the caller as `editor` only. The page calls this function instead of reading and updating the token itself.
- **No more self-insert as owner.** The old `workspace_members` insert policy let any signed-in user add themselves to any workspace with any role, including `owner`. It is gone: the creator of a workspace gets the `owner` row from a new `on_workspace_created` trigger, and the only direct insert still allowed is the workspace's own creator adding themselves as `owner`.
- **Invite tokens are no longer readable by everyone.** The invite `SELECT` policy ended in `OR true`; invites are now visible only to the workspace owner. The open "anyone redeems unused token" `UPDATE` policy is removed.
- Security-definer functions pin `search_path`; `redeem_invite` can be executed only by signed-in users.

Existing installs: run `supabase-setup.sql` again. It is now idempotent (policies are dropped and recreated, realtime tables are added only once) and replaces the old policies.

### Collaboration (reference page)

- Supabase cloud collaboration: email magic-link sign-in, personal workspace, 7-day single-use invite links, realtime multi-user sync, local-first offline use, incremental diff sync.
- Undo / redo, global search, WAI-ARIA keyboard tree navigation, stats bar, 12 field templates, Japanese UI.

### Docs and packaging

- READMEs now start from the method (a tree where every node answers the same questions) and present `index.html` as an optional reference; pricing talk removed.
- English setup guide `SETUP.md`; the Chinese guide moved to `SETUP.zh.md`, and each README links to its own language.
- Removed the stale root `marketplace.json`; the plugin marketplace is `.claude-plugin/marketplace.json`, which now carries the version.
- Added Dependabot for GitHub Actions.
