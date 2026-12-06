-- Community chat and participation features
CREATE TABLE IF NOT EXISTS community_channel_settings (
  channel_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  muted INTEGER NOT NULL DEFAULT 0,
  last_read_at INTEGER,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (channel_id, user_id)
);
CREATE INDEX IF NOT EXISTS idx_community_channel_settings_user
  ON community_channel_settings (user_id, channel_id);
CREATE TABLE IF NOT EXISTS community_message_reads (
  message_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  read_at INTEGER NOT NULL,
  PRIMARY KEY (message_id, user_id)
);
CREATE INDEX IF NOT EXISTS idx_community_message_reads_message
  ON community_message_reads (message_id, read_at DESC);
CREATE TABLE IF NOT EXISTS community_pins (
  channel_id TEXT NOT NULL,
  message_id TEXT NOT NULL,
  pinned_by TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (channel_id, message_id)
);
CREATE INDEX IF NOT EXISTS idx_community_pins_channel_created
  ON community_pins (channel_id, created_at DESC);
CREATE TABLE IF NOT EXISTS community_join_requests (
  id TEXT PRIMARY KEY,
  community_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  created_at INTEGER NOT NULL,
  responded_at INTEGER,
  reviewed_by TEXT
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_community_join_requests_pending
  ON community_join_requests (community_id, user_id)
  WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS idx_community_join_requests_community_status
  ON community_join_requests (community_id, status, created_at DESC);
CREATE TABLE IF NOT EXISTS community_polls (
  id TEXT PRIMARY KEY,
  community_id TEXT NOT NULL,
  channel_id TEXT NOT NULL,
  created_by TEXT NOT NULL,
  question TEXT NOT NULL,
  options_json TEXT NOT NULL,
  allow_multiple INTEGER NOT NULL DEFAULT 0,
  ends_at INTEGER,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_community_polls_channel_created
  ON community_polls (channel_id, created_at DESC);
CREATE TABLE IF NOT EXISTS community_poll_votes (
  poll_id TEXT NOT NULL,
  option_index INTEGER NOT NULL,
  user_id TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  PRIMARY KEY (poll_id, option_index, user_id)
);
CREATE INDEX IF NOT EXISTS idx_community_poll_votes_user
  ON community_poll_votes (poll_id, user_id);
CREATE TABLE IF NOT EXISTS community_events (
  id TEXT PRIMARY KEY,
  community_id TEXT NOT NULL,
  channel_id TEXT NOT NULL,
  created_by TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  location TEXT NOT NULL DEFAULT '',
  starts_at INTEGER NOT NULL,
  ends_at INTEGER,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_community_events_channel_start
  ON community_events (channel_id, starts_at);
CREATE TABLE IF NOT EXISTS community_event_rsvps (
  event_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  status TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (event_id, user_id)
);
CREATE INDEX IF NOT EXISTS idx_community_event_rsvps_status
  ON community_event_rsvps (event_id, status);
