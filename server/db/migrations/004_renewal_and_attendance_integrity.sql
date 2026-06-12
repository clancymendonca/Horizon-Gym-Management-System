ALTER TABLE member_details
  ADD COLUMN IF NOT EXISTS last_renewal_date DATE;

-- Close duplicate open check-ins (keep the most recent one per member) so the
-- unique index below can be created on existing data.
UPDATE attendance_records a
SET check_out_at = NOW()
WHERE a.check_out_at IS NULL
  AND EXISTS (
    SELECT 1 FROM attendance_records b
    WHERE b.member_id = a.member_id
      AND b.check_out_at IS NULL
      AND b.id > a.id
  );

-- At most one open check-in per member, enforced at the database level so
-- concurrent check-in requests cannot both succeed.
CREATE UNIQUE INDEX IF NOT EXISTS uniq_attendance_open_per_member
  ON attendance_records(member_id)
  WHERE check_out_at IS NULL;
