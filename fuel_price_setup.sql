-- Fuel Price Auto-Update Feature - Complete Setup
-- Run this in Supabase SQL Editor

-- Step 1: Create user_preferences table if it doesn't exist
CREATE TABLE IF NOT EXISTS user_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  language TEXT DEFAULT 'en',
  notifications_enabled BOOLEAN DEFAULT true,
  dark_mode BOOLEAN DEFAULT false,
  fuel_price_petrol DECIMAL(10, 2),
  fuel_price_diesel DECIMAL(10, 2),
  fuel_price_last_updated TIMESTAMP WITH TIME ZONE,
  fuel_price_auto_update BOOLEAN DEFAULT true,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id)
);

-- Step 2: Add fuel price columns to existing table (if table exists but columns don't)
ALTER TABLE user_preferences ADD COLUMN IF NOT EXISTS fuel_price_petrol DECIMAL(10, 2);
ALTER TABLE user_preferences ADD COLUMN IF NOT EXISTS fuel_price_diesel DECIMAL(10, 2);
ALTER TABLE user_preferences ADD COLUMN IF NOT EXISTS fuel_price_last_updated TIMESTAMP WITH TIME ZONE;
ALTER TABLE user_preferences ADD COLUMN IF NOT EXISTS fuel_price_auto_update BOOLEAN DEFAULT true;

-- Step 3: Create fuel_price_history table
CREATE TABLE IF NOT EXISTS fuel_price_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  fuel_type TEXT NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  source TEXT DEFAULT 'auto_update',
  updated_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
  recorded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Step 4: Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_fuel_price_history_fuel_type ON fuel_price_history(fuel_type);
CREATE INDEX IF NOT EXISTS idx_fuel_price_history_recorded_at ON fuel_price_history(recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_preferences_user_id ON user_preferences(user_id);

-- Done! All tables and columns are ready for auto-updating fuel prices
