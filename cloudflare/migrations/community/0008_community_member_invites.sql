CREATE TABLE IF NOT EXISTS community_member_invites (
  id TEXT PRIMARY KEY,
  community_id TEXT NOT NULL,
  inviter_id TEXT NOT NULL,
  invitee_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','accepted','declined','revoked')),
  conversation_id TEXT,
  message_id TEXT,
  created_at INTEGER NOT NULL,
  responded_at INTEGER
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_community_member_invites_pending
  ON community_member_invites(community_id, invitee_id)
  WHERE status = 'pending';

CREATE INDEX IF NOT EXISTS idx_community_member_invites_invitee
  ON community_member_invites(invitee_id, status, created_at DESC);
