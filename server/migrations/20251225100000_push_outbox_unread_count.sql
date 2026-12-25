-- Databases created before unread_count was added to push_outbox need this column.
ALTER TABLE push_outbox ADD COLUMN IF NOT EXISTS unread_count INTEGER;