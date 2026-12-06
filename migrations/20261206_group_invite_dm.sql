-- Store the DM thread and invitation message linked to each group invite.
-- Applied to the production DB_GROUP D1 database on 2026-12-06.
ALTER TABLE group_invites ADD COLUMN conversation_id TEXT;
ALTER TABLE group_invites ADD COLUMN message_id TEXT;
