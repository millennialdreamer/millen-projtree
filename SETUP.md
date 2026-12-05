# projtree v0.3 · Supabase collaboration setup

**English** · [中文](./SETUP.zh.md)

This is optional. The reference page works fully offline without it. Five steps, about 10 minutes.

---

## Step 1: Create a Supabase project

1. Open [https://supabase.com](https://supabase.com) → sign in → **New project**
2. Enter a project name (for example `projtree`), a database password, and the region closest to you
3. Wait for the project to finish initialising (about a minute)

---

## Step 2: Run the database setup script

1. In the Supabase dashboard sidebar → **SQL Editor**
2. Click **New query**
3. Paste the whole of `supabase-setup.sql` and click **Run**
4. `Success. No rows returned` means it worked. The script is safe to run again; when upgrading from an older version, run it once more to replace the old, looser access rules

---

## Step 3: Set the sign-in redirect URL

Supabase enables email sign-in by default, so magic links work without any OAuth setup. You only need to tell it where to send people back after they sign in:

1. Dashboard → **Authentication → URL Configuration**
2. **Site URL**: the address where you host the file, for example `https://<your-username>.github.io/<repo>/`; for local use only, `http://localhost:8742`
3. **Redirect URLs**: add the same address (and `http://localhost:8742` for local testing)
4. Save. Users click sign in → enter their email → receive a magic link → click it and land back on your page. No Google account needed

---

## Step 4: Put the config into index.html

In `index.html`, find this block (around line 1660):

```javascript
const SUPABASE_CONFIG = {
  url: '',   // your own project, e.g. 'https://xxxxxxxxxxxx.supabase.co'
  key: '',   // its anon / public key (never the service_role key)
};
```

- `url`: Dashboard → **Project Settings → API → Project URL**
- `key`: same page → **Project API keys → anon / public** (this key is meant to be public and can live in the page)

Save the file.

---

## Step 5: Test

1. Serve the folder locally with `python3 -m http.server 8742` (or deploy it to GitHub Pages)
2. Open `http://localhost:8742`; a **Sign in** button should appear on the right of the top bar
3. Click it → enter your email → open the magic link → you are signed in
4. Click **Invite members** → copy the link → open it in another browser → sign in with a different email → you join the workspace
5. Edit in both browsers at once; changes sync within about 300 ms

---

## Notes

- **Offline mode**: with `SUPABASE_CONFIG.url` empty, cloud features are off and the Supabase SDK never loads; double-clicking the file still works
- **Migration**: on first sign-in, data already in the browser is pushed to the cloud
- **Roles**: a workspace owner can invite members and delete projects; an editor can create, edit and delete nodes
- **Run your own**: there is no public site or shared backend; each team uses its own static hosting and its own Supabase project. Free Supabase projects pause after a week without activity; resume them from the dashboard
- **anon key safety**: the anon key is public; data is protected by Supabase row-level security. Only members of a workspace can read or write its data, and only the workspace owner can see its invite tokens
- **Joining a workspace**: invitees join through the database function `redeem_invite(token)`. Whether the token exists, has been used or has expired is checked on the server, and joining always grants the `editor` role; nobody can write themselves into someone else's workspace directly
