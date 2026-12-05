CREATE TABLE IF NOT EXISTS notification_preferences (
  user_id TEXT PRIMARY KEY NOT NULL,
  preferences_json TEXT NOT NULL DEFAULT '{}',
  muted_words_json TEXT NOT NULL DEFAULT '[]',
  updated_at INTEGER NOT NULL
);
