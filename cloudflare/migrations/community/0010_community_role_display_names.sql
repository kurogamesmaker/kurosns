-- Allow community owners to rename visible built-in role labels without changing
-- the stable role names used by authorization checks.
ALTER TABLE community_roles ADD COLUMN display_name TEXT;
