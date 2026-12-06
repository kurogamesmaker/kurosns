ALTER TABLE posts ADD COLUMN quote_post_id TEXT;
CREATE INDEX IF NOT EXISTS idx_posts_quote_post_id ON posts(quote_post_id,created_at DESC);
