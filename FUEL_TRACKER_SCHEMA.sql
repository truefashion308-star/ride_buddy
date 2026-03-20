-- Create vehicles table
CREATE TABLE
IF NOT EXISTS vehicles
(
  id UUID DEFAULT gen_random_uuid
() PRIMARY KEY,
  number VARCHAR
(50) NOT NULL UNIQUE,
  model VARCHAR
(100) NOT NULL,
  fuel_type VARCHAR
(50) NOT NULL,
  tank_capacity DECIMAL
(10, 2) NOT NULL DEFAULT 30.0,
  previous_mileage DECIMAL
(12, 2) NOT NULL DEFAULT 0.0,
  first_avg DECIMAL
(8, 1),
  previous_avg DECIMAL
(8, 1),
  current_avg DECIMAL
(8, 1),
  fuel_remaining DECIMAL
(10, 2) NOT NULL DEFAULT 0.0,
  total_distance_accumulated DECIMAL
(12, 2) NOT NULL DEFAULT 0.0,
  total_fuel_added_accumulated DECIMAL
(10, 2) NOT NULL DEFAULT 0.0,
  owner VARCHAR
(100) NOT NULL,
  mobile VARCHAR
(20) NOT NULL,
  created_at TIMESTAMP
WITH TIME ZONE DEFAULT NOW
(),
  updated_at TIMESTAMP
WITH TIME ZONE DEFAULT NOW
()
);

-- Create refill_records table
CREATE TABLE
IF NOT EXISTS refill_records
(
  id UUID DEFAULT gen_random_uuid
() PRIMARY KEY,
  vehicle_id UUID NOT NULL REFERENCES vehicles
(id) ON
DELETE CASCADE,
  mileage DECIMAL(12, 2)
NOT NULL,
  fuel_added DECIMAL
(10, 2) NOT NULL,
  tank_full BOOLEAN NOT NULL DEFAULT FALSE,
  fuel_cost DECIMAL
(10, 2) NOT NULL,
  price_per_litre DECIMAL
(8, 2) NOT NULL DEFAULT 100.0,
  average_at_fill DECIMAL
(8, 1),
  current_avg DECIMAL
(8, 1),
  created_at TIMESTAMP
WITH TIME ZONE DEFAULT NOW
()
);

-- Create indexes for better query performance
CREATE INDEX idx_refill_records_vehicle_id ON refill_records(vehicle_id);
CREATE INDEX idx_refill_records_created_at ON refill_records(created_at);
CREATE INDEX idx_refill_records_tank_full ON refill_records(tank_full);
CREATE INDEX idx_vehicles_number ON vehicles(number);

-- Create notifications table
CREATE TABLE
IF NOT EXISTS notifications
(
  id UUID DEFAULT gen_random_uuid
() PRIMARY KEY,
  vehicle_id UUID NOT NULL REFERENCES vehicles
(id) ON
DELETE CASCADE,
  type VARCHAR(50)
NOT NULL,
  title VARCHAR
(255) NOT NULL,
  message TEXT NOT NULL,
  read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP
WITH TIME ZONE DEFAULT NOW
()
);

CREATE INDEX idx_notifications_vehicle_id ON notifications(vehicle_id);
CREATE INDEX idx_notifications_read ON notifications
(read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at);

-- Enable Row Level Security (RLS)
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE refill_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- RLS Policies for authenticated users
-- Vehicles table policies
CREATE POLICY vehicles_authenticated_select ON vehicles FOR
SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY vehicles_authenticated_insert ON vehicles FOR
INSERT 
  WITH CHECK (auth.role() = 'authenticated')
;

CREATE POLICY vehicles_authenticated_update ON vehicles FOR
UPDATE 
  USING (auth.role()
= 'authenticated')
  WITH CHECK
(auth.role
() = 'authenticated');

CREATE POLICY vehicles_authenticated_delete ON vehicles FOR
DELETE 
  USING (auth.role
() = 'authenticated');

-- Refill records table policies
CREATE POLICY refill_records_authenticated_select ON refill_records FOR
SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY refill_records_authenticated_insert ON refill_records FOR
INSERT 
  WITH CHECK (auth.role() = 'authenticated')
;

CREATE POLICY refill_records_authenticated_update ON refill_records FOR
UPDATE 
  USING (auth.role()
= 'authenticated')
  WITH CHECK
(auth.role
() = 'authenticated');

CREATE POLICY refill_records_authenticated_delete ON refill_records FOR
DELETE 
  USING (auth.role
() = 'authenticated');

-- Notifications table policies
CREATE POLICY notifications_authenticated_select ON notifications FOR
SELECT
  USING (auth.role() = 'authenticated');

CREATE POLICY notifications_authenticated_insert ON notifications FOR
INSERT 
  WITH CHECK (auth.role() = 'authenticated')
;

CREATE POLICY notifications_authenticated_update ON notifications FOR
UPDATE 
  USING (auth.role()
= 'authenticated')
  WITH CHECK
(auth.role
() = 'authenticated');

CREATE POLICY notifications_authenticated_delete ON notifications FOR
DELETE 
  USING (auth.role
() = 'authenticated');

-- Create a trigger to auto-update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column
()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW
();
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_vehicles_updated_at BEFORE
UPDATE
ON vehicles FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column
();
