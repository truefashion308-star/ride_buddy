-- Create table for user-suggested stations (pending admin approval)
CREATE TABLE pending_stations (
  id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
  name VARCHAR(255) NOT NULL,
  latitude DECIMAL(10, 8) NOT NULL,
  longitude DECIMAL(11, 8) NOT NULL,
  city VARCHAR(100) NOT NULL,
  full_address TEXT,
  phone VARCHAR(20),
  type VARCHAR(50) NOT NULL, -- 'petrol' or 'service'
  suggested_by VARCHAR(255),
  status VARCHAR(50) DEFAULT 'pending', -- pending, approved, rejected
  admin_notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  approved_at TIMESTAMP,
  reviewed_by VARCHAR(255)
);

-- Create index for faster queries
CREATE INDEX idx_pending_status ON pending_stations(status);
CREATE INDEX idx_pending_type ON pending_stations(type);
CREATE INDEX idx_pending_created ON pending_stations(created_at);
