-- Database Schema for Ride Buddy App
-- Run these SQL queries in Supabase SQL Editor to create the tables

-- 1. Profiles Table (User Information)
CREATE TABLE profiles
(
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  email TEXT,
  phone_number TEXT,
  date_of_birth DATE,
  gender TEXT,
  avatar_url TEXT,
  created_at TIMESTAMP
  WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP
  WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

  -- 2. User Preferences Table
  CREATE TABLE user_preferences
  (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    language TEXT DEFAULT 'en',
    -- 'en', 'si', 'ta'
    notifications_enabled BOOLEAN DEFAULT true,
    dark_mode BOOLEAN DEFAULT false,
    fuel_price TEXT,
    updated_at TIMESTAMP
    WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  UNIQUE
    (user_id)
);

    -- 3. Fuel Purchases Table
    CREATE TABLE fuel_purchases
    (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
      vehicle TEXT,
      fuel_type TEXT,
      amount TEXT NOT NULL,
      purchase_date TIMESTAMP
      WITH TIME ZONE,
  created_at TIMESTAMP
      WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

      -- 4. Media Posts Table (Photos, Videos, Posts)
      CREATE TABLE media_posts
      (
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
        user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        type TEXT NOT NULL,
        -- 'photo', 'video', 'post'
        title TEXT,
        description TEXT,
        media_url TEXT,
        likes INTEGER DEFAULT 0,
        created_at TIMESTAMP
        WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

        -- 5. Feedback Table
        CREATE TABLE feedback
        (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          status TEXT DEFAULT 'pending',
          -- 'pending', 'reviewed', 'resolved'
          created_at TIMESTAMP
          WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

          -- 6. Reminders Table
          CREATE TABLE reminders
          (
            id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
            user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
            task_name TEXT NOT NULL,
            phone_number TEXT,
            description TEXT,
            expire_date TIMESTAMP
            WITH TIME ZONE NOT NULL,
  email TEXT,
  completed BOOLEAN DEFAULT false,
  created_at TIMESTAMP
            WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

            -- 7. Service Records Table
            CREATE TABLE service_records
            (
              id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
              user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
              vehicle_model TEXT NOT NULL,
              license_plate TEXT NOT NULL,
              current_mileage TEXT,
              last_service_date TEXT,
              next_service_date TEXT,
              notes TEXT,
              created_at TIMESTAMP
              WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

              -- 8. Trip Records Table
              CREATE TABLE trip_records
              (
                id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
                trip_type TEXT,
                -- 'on_way', 'return'
                from_location TEXT NOT NULL,
                to_location TEXT NOT NULL,
                cost TEXT,
                consumption TEXT,
                duration TEXT,
                created_at TIMESTAMP
                WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

                -- 9. Emergency Contacts Table (Default and Custom)
                CREATE TABLE emergency_contacts
                (
                  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
                  contact_name TEXT NOT NULL,
                  phone_number TEXT NOT NULL,
                  icon_type TEXT DEFAULT 'phone',
                  -- 'phone', 'hospital', 'police', 'fire', 'ambulance', 'car', 'bloodtype', 'gas', 'custom'
                  is_default BOOLEAN DEFAULT false,
                  -- true for default contacts, false for custom
                  is_pinned BOOLEAN DEFAULT false,
                  created_at TIMESTAMP
                  WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP
                  WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

                  -- Create indexes for better query performance
                  CREATE INDEX idx_fuel_purchases_user ON fuel_purchases(user_id);
                  CREATE INDEX idx_media_posts_user ON media_posts(user_id);
                  CREATE INDEX idx_feedback_user ON feedback(user_id);
                  CREATE INDEX idx_reminders_user ON reminders(user_id);
                  CREATE INDEX idx_service_records_user ON service_records(user_id);
                  CREATE INDEX idx_trip_records_user ON trip_records(user_id);
                  CREATE INDEX idx_user_preferences_user ON user_preferences(user_id);
                  CREATE INDEX idx_emergency_contacts_user ON emergency_contacts(user_id);
                  CREATE INDEX idx_emergency_contacts_default ON emergency_contacts(is_default);

                  -- Enable Row Level Security (RLS)
                  ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE fuel_purchases ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE media_posts ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE feedback ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE emergency_contacts ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE service_records ENABLE ROW LEVEL SECURITY;
                  ALTER TABLE trip_records ENABLE ROW LEVEL SECURITY;

                  -- RLS Policies
                  -- Allow users to read their own data
                  CREATE POLICY "Users can view their own profile"
  ON profiles FOR
                  SELECT
                    USING (auth.uid() = id);

                  CREATE POLICY "Users can view their own preferences"
  ON user_preferences FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  CREATE POLICY "Users can view their own fuel purchases"
  ON fuel_purchases FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  CREATE POLICY "Users can view their own media posts"
  ON media_posts FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  CREATE POLICY "Users can view their own feedback"
  ON feedback FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  CREATE POLICY "Users can view their own reminders"
  ON reminders FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  CREATE POLICY "Users can view their own service records"
  ON service_records FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  CREATE POLICY "Users can view their own trip records"
  ON trip_records FOR
                  SELECT
                    USING (auth.uid() = user_id);

                  -- Allow users to insert their own data
                  CREATE POLICY "Users can insert their own fuel purchases"
  ON fuel_purchases FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  CREATE POLICY "Users can insert their own media posts"
  ON media_posts FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  CREATE POLICY "Users can insert their own feedback"
  ON feedback FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  CREATE POLICY "Users can insert their own reminders"
  ON reminders FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  CREATE POLICY "Users can insert their own service records"
  ON service_records FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  CREATE POLICY "Users can insert their own trip records"
  ON trip_records FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  -- Allow users to update their own data
                  CREATE POLICY "Users can update their own profile"
  ON profiles FOR
                  UPDATE
  USING (auth.uid()
                  = id);

                  CREATE POLICY "Users can update their own preferences"
  ON user_preferences FOR
                  UPDATE
  USING (auth.uid()
                  = user_id);

                  CREATE POLICY "Users can update their own reminders"
  ON reminders FOR
                  UPDATE
  USING (auth.uid()
                  = user_id);

                  -- Allow users to delete their own data
                  CREATE POLICY "Users can delete their own reminders"
  ON reminders FOR
                  DELETE
  USING (auth.uid
                  () = user_id);

                  CREATE POLICY "Users can delete their own media posts"
  ON media_posts FOR
                  DELETE
  USING (auth.uid
                  () = user_id);

                  -- Emergency Contacts Policies
                  CREATE POLICY "Users can view default emergency contacts"
  ON emergency_contacts FOR
                  SELECT
                    USING (is_default = true OR auth.uid() = user_id);

                  CREATE POLICY "Users can insert their own emergency contacts"
  ON emergency_contacts FOR
                  INSERT
  WITH CHECK (auth.uid() =
                  user_id);

                  CREATE POLICY "Users can update their own emergency contacts"
  ON emergency_contacts FOR
                  UPDATE
  USING (auth.uid()
                  = user_id);

                  CREATE POLICY "Users can delete their own emergency contacts"
  ON emergency_contacts FOR
                  DELETE
  USING (auth.uid
                  () = user_id);
