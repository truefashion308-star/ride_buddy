-- Fuel Price Auto-Update Feature
-- Run this in Supabase SQL Editor

-- Update user_preferences table to track fuel prices with timestamps
ALTER TABLE user_preferences 
ADD COLUMN fuel_price_petrol DECIMAL
(10, 2),
ADD COLUMN fuel_price_diesel DECIMAL
(10, 2),
ADD COLUMN fuel_price_last_updated TIMESTAMP
WITH TIME ZONE,
ADD COLUMN fuel_price_auto_update BOOLEAN DEFAULT true;

-- Create fuel_price_history table to track price changes over time
CREATE TABLE fuel_price_history
(
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fuel_type TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    source TEXT DEFAULT 'auto_update',
    updated_by UUID REFERENCES profiles(id) ON DELETE SET NULL,
    recorded_at TIMESTAMP
    WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP
    WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create index for efficient queries
