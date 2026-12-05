-- Official KURO SNS community membership opt-outs and idempotent bootstrap state.
CREATE TABLE IF NOT EXISTS community_opt_outs (
  community_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  left_at INTEGER NOT NULL,
  PRIMARY KEY (community_id, user_id)
);
CREATE INDEX IF NOT EXISTS idx_community_opt_outs_user
  ON community_opt_outs(user_id, community_id);
CREATE TABLE IF NOT EXISTS community_system_state (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL DEFAULT '',
  updated_at INTEGER NOT NULL
);