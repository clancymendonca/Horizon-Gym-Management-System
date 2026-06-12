CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO admin_users (username, password_hash, role)
VALUES ('admin', crypt('admin123', gen_salt('bf')), 'admin')
ON CONFLICT (username) DO NOTHING;

INSERT INTO package_details (package_name, package_price, package_duration)
VALUES
  ('GENERAL MEMBERSHIP - 1 MONTH', 1200.00, '1 MONTH'),
  ('GENERAL MEMBERSHIP - 3 MONTHS', 3300.00, '3 MONTHS'),
  ('PERSONAL TRAINING - 1 MONTH', 6000.00, '1 MONTH')
ON CONFLICT (package_name) DO NOTHING;
