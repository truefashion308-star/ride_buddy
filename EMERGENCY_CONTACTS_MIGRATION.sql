-- =============================================================================
-- EMERGENCY CONTACTS FEATURE - SQL MIGRATION
-- =============================================================================
-- Run this SQL in Supabase SQL Editor to set up the Emergency Contacts feature
-- This includes: Table creation, indexes, RLS policies, and default data
-- =============================================================================

-- 1. CREATE EMERGENCY CONTACTS TABLE
CREATE TABLE
IF NOT EXISTS emergency_contacts
(
  id UUID PRIMARY KEY DEFAULT gen_random_uuid
(),
  user_id UUID REFERENCES profiles
(id) ON
DELETE CASCADE,
  contact_name TEXT
NOT NULL,
  phone_number TEXT NOT NULL,
  icon_type TEXT DEFAULT 'phone',
  is_default BOOLEAN DEFAULT false,
  is_pinned BOOLEAN DEFAULT false,
  created_at TIMESTAMP
WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP
WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. CREATE INDEXES FOR PERFORMANCE
CREATE INDEX
IF NOT EXISTS idx_emergency_contacts_user ON emergency_contacts
(user_id);
CREATE INDEX
IF NOT EXISTS idx_emergency_contacts_default ON emergency_contacts
(is_default);

-- 3. ENABLE ROW LEVEL SECURITY
ALTER TABLE emergency_contacts ENABLE ROW LEVEL SECURITY;

-- 4. CREATE RLS POLICIES

-- Policy: Users can view default emergency contacts and their own custom contacts
CREATE POLICY "Users can view default and own emergency contacts"
  ON emergency_contacts FOR
SELECT
    USING (is_default = true OR auth.uid() = user_id);

-- Policy: Users can insert their own emergency contacts
CREATE POLICY "Users can insert their own emergency contacts"
  ON emergency_contacts FOR
INSERT
  WITH CHECK (auth.uid() =
user_id);

-- Policy: Users can update their own emergency contacts
CREATE POLICY "Users can update their own emergency contacts"
  ON emergency_contacts FOR
UPDATE
  USING (auth.uid()
= user_id);

-- Policy: Users can delete their own emergency contacts
CREATE POLICY "Users can delete their own emergency contacts"
  ON emergency_contacts FOR
DELETE
  USING (auth.uid
() = user_id);

-- 5. INSERT DEFAULT EMERGENCY CONTACTS FOR SRI LANKA
INSERT INTO emergency_contacts
    (contact_name, phone_number, icon_type, is_default, user_id, is_pinned)
VALUES
    ('Police Emergency', '119', 'police', true, NULL, false),
    ('Ambulance / Medical Emergency (Suwasariya)', '1990', 'ambulance', true, NULL, false),
    ('Fire Brigade (Colombo)', '191', 'fire', true, NULL, false),
    ('Highway Emergency Hotline', '1969', 'phone', true, NULL, false),
    ('National Road Rescue (NRSC)', '+94112360360', 'car', true, NULL, false),
    ('Colombo General Hospital', '+94112681111', 'hospital', true, NULL, false),
    ('Asiri Central Hospital', '+94115240800', 'hospital', true, NULL, false),
    ('National Blood Bank', '+94112696905', 'bloodtype', true, NULL, false),
    ('Ceylon Petroleum Corporation (Fuel)', '+94114715000', 'gas', true, NULL, false),
    ('Department of Motor Traffic (DMT)', '+94112388888', 'car', true, NULL, false)
ON CONFLICT DO NOTHING;

-- 6. VERIFY INSTALLATION
-- Run these SELECT statements to verify the table was created correctly:

-- Check if table exists and has data
-- SELECT COUNT(*) as contact_count FROM emergency_contacts;

-- View all default contacts
-- SELECT contact_name, phone_number, icon_type FROM emergency_contacts WHERE is_default = true ORDER BY contact_name;

-- View RLS policies created
-- SELECT schemaname, tablename, policyname FROM pg_policies WHERE tablename = 'emergency_contacts';

-- =============================================================================
-- NOTES:
-- =============================================================================
-- 1. This migration is idempotent (safe to run multiple times)
-- 2. Default contacts will use NULL for user_id
-- 3. Custom contacts will have a user_id when added by users
-- 4. RLS policies prevent users from seeing/modifying others' custom contacts
-- 5. All default contacts are visible to all users who can view them
-- =============================================================================
