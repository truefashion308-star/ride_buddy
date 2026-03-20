-- RLS Policies for Ride Buddy (Add to existing tables)
-- Run this in Supabase SQL Editor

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
