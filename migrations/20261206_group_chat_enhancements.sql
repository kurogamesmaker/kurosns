-- KURO SNS group chat enhancements
-- Applied to the production DB_GROUP D1 database on 2026-12-06.

CREATE TABLE IF NOT EXISTS group_member_settings (
  group_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  muted INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (group_id, user_id)
);

CREATE TABLE IF NOT EXISTS group_invites (
  id TEXT PRIMARY KEY,
  group_id TEXT NOT NULL,
  inviter_id TEXT NOT NULL,
  invitee_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  created_at INTEGER NOT NULL,
  responded_at INTEGER
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_group_invites_pending
  ON group_invites (group_id, invitee_id)
  WHERE status = 'pending';

CREATE INDEX IF NOT EXISTS idx_group_invites_invitee
  ON group_invites (invitee_id, status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_group_pins_group_created
  ON group_pins (group_id, created_at DESC);
