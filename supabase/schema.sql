-- Horizon Gym Management System Database Schema
-- Run this in your Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Admin Users Table
CREATE TABLE IF NOT EXISTS admin_users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Package Details Table
CREATE TABLE IF NOT EXISTS package_details (
    packageid SERIAL PRIMARY KEY,
    package_name VARCHAR(100) NOT NULL,
    package_price DECIMAL(10, 2) NOT NULL,
    package_duration VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Member Details Table
CREATE TABLE IF NOT EXISTS member_details (
    memberId SERIAL PRIMARY KEY,
    memberImage TEXT,
    memberName VARCHAR(100) NOT NULL,
    joinDate DATE NOT NULL,
    membershipPackage VARCHAR(100) NOT NULL,
    memberPhone VARCHAR(20),
    memberEmail VARCHAR(100),
    memberAge INTEGER,
    memberAddress TEXT,
    memberGender VARCHAR(10),
    packageExpiry DATE NOT NULL,
    dateOfBirth DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Admin user will be created using the setup script
-- Run: node scripts/setup-admin.js
-- Or manually insert with a bcrypt hash of your password

-- Insert default packages
INSERT INTO package_details (package_name, package_price, package_duration) VALUES
('GENERAL MEMBERSHIP', 1200.00, '1 MONTH'),
('GENERAL MEMBERSHIP', 3300.00, '3 MONTHS'),
('PERSONAL TRAINING', 6000.00, '1 MONTH')
ON CONFLICT DO NOTHING;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_member_email ON member_details(memberEmail);
CREATE INDEX IF NOT EXISTS idx_member_package ON member_details(membershipPackage);
CREATE INDEX IF NOT EXISTS idx_member_expiry ON member_details(packageExpiry);
CREATE INDEX IF NOT EXISTS idx_package_name ON package_details(package_name);

-- Enable Row Level Security (RLS) - Optional, for additional security
ALTER TABLE admin_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE package_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE member_details ENABLE ROW LEVEL SECURITY;

-- Create policies (adjust based on your security needs)
-- For now, we'll use service role key for admin operations
-- In production, you should set up proper RLS policies
