CREATE TABLE IF NOT EXISTS admin_users (
  id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'admin',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS package_details (
  packageid BIGSERIAL PRIMARY KEY,
  package_name TEXT NOT NULL UNIQUE,
  package_price NUMERIC(10, 2) NOT NULL,
  package_duration TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS member_details (
  member_id BIGSERIAL PRIMARY KEY,
  member_name TEXT NOT NULL,
  join_date DATE NOT NULL,
  membership_package TEXT NOT NULL,
  member_phone TEXT,
  member_email TEXT,
  member_address TEXT,
  member_gender TEXT,
  date_of_birth DATE,
  member_age INT,
  member_image TEXT,
  package_expiry DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_member_details_expiry ON member_details(package_expiry);
