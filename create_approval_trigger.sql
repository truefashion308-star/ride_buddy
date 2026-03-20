-- Create function to move approved stations to main tables
CREATE OR REPLACE FUNCTION move_approved_station()
RETURNS TRIGGER AS $$
BEGIN
  -- Only process when status changes to 'approved'
  IF NEW.status = 'approved' AND OLD.status = 'pending' THEN
    -- If it's a petrol station, insert into petrol_stations
    IF NEW.type = 'petrol' THEN
      INSERT INTO petrol_stations (name, latitude, longitude, city, rating, reviews, full_address, phone)
      VALUES (
        NEW.name,
        NEW.latitude,
        NEW.longitude,
        NEW.city,
        4.5,  -- Default rating for new suggestions
        0,    -- Default reviews count
        NEW.full_address,
        NEW.phone
      );
    
    -- If it's a service station, insert into service_stations
    ELSIF NEW.type = 'service' THEN
      INSERT INTO service_stations (name, latitude, longitude, city, rating, reviews, full_address, phone)
      VALUES (
        NEW.name,
        NEW.latitude,
        NEW.longitude,
        NEW.city,
        4.5,  -- Default rating for new suggestions
        0,    -- Default reviews count
        NEW.full_address,
        NEW.phone
      );
    END IF;
    
    -- Update the approval timestamp
    NEW.approved_at = NOW();
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger that runs when pending_stations is updated
CREATE TRIGGER pending_approval_trigger
BEFORE UPDATE ON pending_stations
FOR EACH ROW
EXECUTE FUNCTION move_approved_station();
