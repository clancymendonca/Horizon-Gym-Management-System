INSERT INTO admin_users (username, password_hash, role)
VALUES
  ('owner', crypt('owner123', gen_salt('bf')), 'owner'),
  ('staff', crypt('staff123', gen_salt('bf')), 'staff'),
  ('trainer', crypt('trainer123', gen_salt('bf')), 'trainer')
ON CONFLICT (username) DO NOTHING;
