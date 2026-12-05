-- ===========================================================
-- projtree v0.3 · Supabase database setup
-- Paste into Supabase Dashboard → SQL Editor and run.
-- Safe to run again: tables, functions, policies and triggers are
-- created or replaced idempotently, so re-running it on an older
-- install also replaces the old, looser policies.
-- ===========================================================

-- ---------------------------------------------------------------
-- 1. Tables
-- ---------------------------------------------------------------

-- Workspaces: every user gets a personal workspace on sign-up
CREATE TABLE IF NOT EXISTS public.workspaces (
  id         uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  name       text        NOT NULL,
  owner_id   uuid        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- Workspace members (including the creator)
CREATE TABLE IF NOT EXISTS public.workspace_members (
  workspace_id uuid NOT NULL REFERENCES public.workspaces(id) ON DELETE CASCADE,
  user_id      uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role         text NOT NULL DEFAULT 'editor'
                   CHECK (role IN ('owner','editor')),
  joined_at    timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (workspace_id, user_id)
);

-- Projects (the `project` objects kept in localStorage)
CREATE TABLE IF NOT EXISTS public.projects (
  id           uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id uuid        NOT NULL REFERENCES public.workspaces(id) ON DELETE CASCADE,
  name         text        NOT NULL,
  template     text        NOT NULL DEFAULT 'default',
  sort_order   integer     NOT NULL DEFAULT 0,
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);

-- Nodes (stored flat; parent_id builds the tree)
CREATE TABLE IF NOT EXISTS public.nodes (
  id          uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id  uuid        NOT NULL REFERENCES public.projects(id) ON DELETE CASCADE,
  parent_id   uuid        REFERENCES public.nodes(id) ON DELETE CASCADE,
  name        text        NOT NULL DEFAULT '',
  director    text,
  subtitle    text,
  sort_order  integer     NOT NULL DEFAULT 0,
  meta        jsonb       NOT NULL DEFAULT '{}',
  created_at  timestamptz NOT NULL DEFAULT now(),
  updated_at  timestamptz NOT NULL DEFAULT now(),
  updated_by  uuid        REFERENCES auth.users(id),
  rev         integer     NOT NULL DEFAULT 0   -- optimistic-lock revision (reserved)
);
-- Older installs whose nodes table predates the rev column:
ALTER TABLE public.nodes ADD COLUMN IF NOT EXISTS rev integer NOT NULL DEFAULT 0;

-- Invite tokens (valid 7 days, single use, always grant 'editor')
CREATE TABLE IF NOT EXISTS public.invite_tokens (
  token        text        PRIMARY KEY DEFAULT encode(gen_random_bytes(18), 'hex'),
  workspace_id uuid        NOT NULL REFERENCES public.workspaces(id) ON DELETE CASCADE,
  role         text        NOT NULL DEFAULT 'editor' CHECK (role IN ('editor')),
  created_by   uuid        NOT NULL REFERENCES auth.users(id),
  used_by      uuid        REFERENCES auth.users(id),
  used_at      timestamptz,
  expires_at   timestamptz NOT NULL DEFAULT now() + interval '7 days',
  created_at   timestamptz NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------
-- 2. Helper functions (SECURITY DEFINER avoids RLS recursion)
-- ---------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.is_workspace_member(wid uuid)
RETURNS boolean LANGUAGE sql SECURITY DEFINER STABLE
SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.workspace_members
    WHERE workspace_id = wid AND user_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION public.is_workspace_owner(wid uuid)
RETURNS boolean LANGUAGE sql SECURITY DEFINER STABLE
SET search_path = '' AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.workspace_members
    WHERE workspace_id = wid AND user_id = auth.uid() AND role = 'owner'
  );
$$;

-- Workspace of a project (used by the node policies)
CREATE OR REPLACE FUNCTION public.project_workspace_id(pid uuid)
RETURNS uuid LANGUAGE sql SECURITY DEFINER STABLE
SET search_path = '' AS $$
  SELECT workspace_id FROM public.projects WHERE id = pid;
$$;

-- ---------------------------------------------------------------
-- 3. Row Level Security
-- ---------------------------------------------------------------

ALTER TABLE public.workspaces         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_members  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.nodes              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invite_tokens      ENABLE ROW LEVEL SECURITY;

-- workspaces
DROP POLICY IF EXISTS "members see workspace" ON public.workspaces;
CREATE POLICY "members see workspace"
  ON public.workspaces FOR SELECT
  USING (owner_id = auth.uid() OR public.is_workspace_member(id));

DROP POLICY IF EXISTS "auth users create workspace" ON public.workspaces;
CREATE POLICY "auth users create workspace"
  ON public.workspaces FOR INSERT
  WITH CHECK (owner_id = auth.uid());

DROP POLICY IF EXISTS "owner updates workspace" ON public.workspaces;
CREATE POLICY "owner updates workspace"
  ON public.workspaces FOR UPDATE
  USING (public.is_workspace_owner(id))
  WITH CHECK (public.is_workspace_owner(id));

DROP POLICY IF EXISTS "owner deletes workspace" ON public.workspaces;
CREATE POLICY "owner deletes workspace"
  ON public.workspaces FOR DELETE
  USING (public.is_workspace_owner(id));

-- workspace_members
DROP POLICY IF EXISTS "members see members" ON public.workspace_members;
CREATE POLICY "members see members"
  ON public.workspace_members FOR SELECT
  USING (public.is_workspace_member(workspace_id));

-- Membership rows are not inserted freely:
--   * the creator's 'owner' row is added by the on_workspace_created trigger (section 5);
--   * invitees join through public.redeem_invite(token), which only grants 'editor'.
-- The old "insert self as member" policy let any signed-in user add themselves
-- to any workspace with any role, including 'owner', so it is dropped here.
DROP POLICY IF EXISTS "insert self as member" ON public.workspace_members;
-- The only direct insert allowed: the workspace's own creator, for themselves, as 'owner'.
DROP POLICY IF EXISTS "creator inserts self as owner" ON public.workspace_members;
CREATE POLICY "creator inserts self as owner"
  ON public.workspace_members FOR INSERT
  WITH CHECK (
    user_id = auth.uid()
    AND role = 'owner'
    AND EXISTS (
      SELECT 1 FROM public.workspaces w
      WHERE w.id = workspace_id AND w.owner_id = auth.uid()
    )
  );

DROP POLICY IF EXISTS "owner removes members" ON public.workspace_members;
CREATE POLICY "owner removes members"
  ON public.workspace_members FOR DELETE
  USING (public.is_workspace_owner(workspace_id) OR user_id = auth.uid());

-- projects
DROP POLICY IF EXISTS "members see projects" ON public.projects;
CREATE POLICY "members see projects"
  ON public.projects FOR SELECT
  USING (public.is_workspace_member(workspace_id));

DROP POLICY IF EXISTS "members create projects" ON public.projects;
CREATE POLICY "members create projects"
  ON public.projects FOR INSERT
  WITH CHECK (public.is_workspace_member(workspace_id));

DROP POLICY IF EXISTS "members update projects" ON public.projects;
CREATE POLICY "members update projects"
  ON public.projects FOR UPDATE
  USING (public.is_workspace_member(workspace_id))
  WITH CHECK (public.is_workspace_member(workspace_id));

DROP POLICY IF EXISTS "owner deletes projects" ON public.projects;
CREATE POLICY "owner deletes projects"
  ON public.projects FOR DELETE
  USING (public.is_workspace_owner(workspace_id));

-- nodes
DROP POLICY IF EXISTS "members see nodes" ON public.nodes;
CREATE POLICY "members see nodes"
  ON public.nodes FOR SELECT
  USING (public.is_workspace_member(public.project_workspace_id(project_id)));

DROP POLICY IF EXISTS "members create nodes" ON public.nodes;
CREATE POLICY "members create nodes"
  ON public.nodes FOR INSERT
  WITH CHECK (public.is_workspace_member(public.project_workspace_id(project_id)));

DROP POLICY IF EXISTS "members update nodes" ON public.nodes;
CREATE POLICY "members update nodes"
  ON public.nodes FOR UPDATE
  USING (public.is_workspace_member(public.project_workspace_id(project_id)))
  WITH CHECK (public.is_workspace_member(public.project_workspace_id(project_id)));

DROP POLICY IF EXISTS "members delete nodes" ON public.nodes;
CREATE POLICY "members delete nodes"
  ON public.nodes FOR DELETE
  USING (public.is_workspace_member(public.project_workspace_id(project_id)));

-- invite_tokens: only workspace owners create, see and delete invites.
-- Redeeming goes through public.redeem_invite(token); there is no UPDATE policy.
DROP POLICY IF EXISTS "owner creates invite" ON public.invite_tokens;
CREATE POLICY "owner creates invite"
  ON public.invite_tokens FOR INSERT
  WITH CHECK (public.is_workspace_owner(workspace_id) AND created_by = auth.uid());

-- The old "members see invites" policy ended in `OR true`, so every token was
-- readable by everyone; it is replaced by an owner-only policy.
DROP POLICY IF EXISTS "members see invites" ON public.invite_tokens;
DROP POLICY IF EXISTS "owner sees invites" ON public.invite_tokens;
CREATE POLICY "owner sees invites"
  ON public.invite_tokens FOR SELECT
  USING (public.is_workspace_owner(workspace_id));

DROP POLICY IF EXISTS "anyone redeems unused token" ON public.invite_tokens;

DROP POLICY IF EXISTS "owner deletes invite" ON public.invite_tokens;
CREATE POLICY "owner deletes invite"
  ON public.invite_tokens FOR DELETE
  USING (public.is_workspace_owner(workspace_id));

-- ---------------------------------------------------------------
-- 4. Redeem an invite (checked on the server)
-- ---------------------------------------------------------------
-- Checks that the token exists, is unused and has not expired, marks it used
-- and adds the caller as 'editor'. Returns the workspace id.
-- Errors (the message text): not_authenticated, invite_invalid,
-- invite_used, invite_expired.

CREATE OR REPLACE FUNCTION public.redeem_invite(p_token text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER VOLATILE
SET search_path = '' AS $$
DECLARE
  uid uuid := auth.uid();
  tk  public.invite_tokens%ROWTYPE;
BEGIN
  IF uid IS NULL THEN
    RAISE EXCEPTION 'not_authenticated' USING ERRCODE = '28000';
  END IF;

  SELECT * INTO tk FROM public.invite_tokens
  WHERE token = p_token
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'invite_invalid';
  END IF;

  -- Already a member (for example the link was opened twice):
  -- nothing to do, and the token is not consumed.
  IF EXISTS (SELECT 1 FROM public.workspace_members
             WHERE workspace_id = tk.workspace_id AND user_id = uid) THEN
    RETURN tk.workspace_id;
  END IF;

  IF tk.used_by IS NOT NULL THEN
    RAISE EXCEPTION 'invite_used';
  END IF;
  IF tk.expires_at <= now() THEN
    RAISE EXCEPTION 'invite_expired';
  END IF;

  UPDATE public.invite_tokens
     SET used_by = uid, used_at = now()
   WHERE token = tk.token;

  INSERT INTO public.workspace_members (workspace_id, user_id, role)
  VALUES (tk.workspace_id, uid, 'editor')
  ON CONFLICT (workspace_id, user_id) DO NOTHING;

  RETURN tk.workspace_id;
END;
$$;

REVOKE ALL ON FUNCTION public.redeem_invite(text) FROM PUBLIC;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    EXECUTE 'REVOKE ALL ON FUNCTION public.redeem_invite(text) FROM anon';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    EXECUTE 'GRANT EXECUTE ON FUNCTION public.redeem_invite(text) TO authenticated';
  END IF;
END;
$$;

-- ---------------------------------------------------------------
-- 5. Triggers: whoever creates a workspace becomes its owner;
--    a new user gets a personal workspace
-- ---------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.handle_new_workspace()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = '' AS $$
BEGIN
  INSERT INTO public.workspace_members (workspace_id, user_id, role)
  VALUES (NEW.id, NEW.owner_id, 'owner')
  ON CONFLICT (workspace_id, user_id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_workspace_created ON public.workspaces;
CREATE TRIGGER on_workspace_created
  AFTER INSERT ON public.workspaces
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_workspace();

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = '' AS $$
DECLARE
  display_name text;
BEGIN
  -- Display name: OAuth full_name / name, else the part of the email before @
  display_name := COALESCE(
    NEW.raw_user_meta_data->>'full_name',
    NEW.raw_user_meta_data->>'name',
    SPLIT_PART(NEW.email, '@', 1)
  );

  -- Personal workspace; on_workspace_created adds the 'owner' membership
  INSERT INTO public.workspaces (name, owner_id)
  VALUES (display_name || ' 的工作区', NEW.id);

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ---------------------------------------------------------------
-- 6. Realtime (subscribe to changes; skipped if already added)
-- ---------------------------------------------------------------

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                 WHERE pubname = 'supabase_realtime'
                   AND schemaname = 'public' AND tablename = 'projects') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.projects;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                 WHERE pubname = 'supabase_realtime'
                   AND schemaname = 'public' AND tablename = 'nodes') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.nodes;
  END IF;
END;
$$;

-- ---------------------------------------------------------------
-- Done. Next: Authentication → URL Configuration (see SETUP.md).
-- ---------------------------------------------------------------
