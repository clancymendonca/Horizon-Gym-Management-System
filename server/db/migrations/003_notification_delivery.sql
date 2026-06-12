ALTER TABLE notification_history
  ADD COLUMN IF NOT EXISTS delivery_status TEXT NOT NULL DEFAULT 'logged';

ALTER TABLE notification_history
  ADD COLUMN IF NOT EXISTS recipient TEXT;
