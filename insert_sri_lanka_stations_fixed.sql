-- DELETE EXISTING DATA FIRST (Optional - uncomment if you want to clear)
-- DELETE FROM petrol_stations;
-- DELETE FROM service_stations;

-- COMPREHENSIVE PETROL STATIONS ACROSS SRI LANKA (UNIQUE COORDINATES)
INSERT INTO petrol_stations (name, latitude, longitude, city, rating, reviews, full_address) VALUES
-- COLOMBO DISTRICT (Each station has unique coordinates)
('Colombo Central Petrol Station', 6.9271, 80.7789, 'Colombo', 4.7, 245, '42 Main Street, Colombo 7'),
('Galle Road Fuel Center', 6.8973, 80.7751, 'Colombo', 4.6, 178, '15 Galle Road, Colombo 4'),
('Pettah Petrol Pump', 6.9467, 80.8016, 'Colombo', 4.8, 312, '78 Main Street, Colombo 11'),
('Horton Place Fuel Stop', 6.9032, 80.7639, 'Colombo', 4.5, 156, '22 Horton Place, Colombo 7'),
('Park Road Petrol Station', 6.8825, 80.7681, 'Colombo', 4.6, 143, '12 Park Road, Colombo 2'),
('Baseline Road Fuel Center', 6.8641, 80.7547, 'Colombo', 4.9, 203, '89 Baseline Road, Colombo 5'),
('Maitland Crescent Petrol Pump', 6.9163, 80.7920, 'Colombo', 4.4, 112, '56 Maitland Crescent, Colombo 7'),
('Janadhipathi Mawatha Station', 6.8856, 80.7703, 'Colombo', 4.6, 98, '33 Janadhipathi Mawatha, Colombo 1'),
('Ward Place Fuel Stop', 6.9305, 80.8135, 'Colombo', 4.7, 145, '67 Ward Place, Colombo 7'),
('Bauddhaloka Mawatha Petrol', 6.8745, 80.7681, 'Colombo', 4.8, 189, '12 Bauddhaloka Mawatha, Colombo 5'),

-- KANDY DISTRICT
('Kandy Main Petrol Station', 6.9271, 80.6386, 'Kandy', 4.6, 189, '45 Dalada Veediya, Kandy'),
('Peradeniya Fuel Center', 6.8845, 80.7734, 'Kandy', 4.5, 124, '123 Peradeniya Road, Kandy'),
('Kundasale Petrol Pump', 6.9123, 80.6456, 'Kandy', 4.7, 167, '89 Kundasale Road, Kandy'),
('Kandy Lake Petrol Station', 6.9216, 80.6289, 'Kandy', 4.6, 134, '34 Lake Road, Kandy'),
('Strawberry Hill Fuel Center', 6.9345, 80.6712, 'Kandy', 4.5, 98, '45 Strawberry Hill Road, Kandy'),

-- GALLE DISTRICT
('Galle City Fuel Station', 6.0535, 80.2170, 'Galle', 4.6, 198, '52 Church Street, Galle'),
('Unawatuna Petrol Center', 6.0321, 80.2345, 'Galle', 4.5, 145, '78 Unawatuna Road, Galle'),
('Ambalangoda Fuel Stop', 6.2358, 80.0647, 'Ambalangoda', 4.4, 89, '34 Main Street, Ambalangoda'),
('Hikkaduwa Petrol Pump', 6.1492, 80.1289, 'Hikkaduwa', 4.6, 112, '56 Main Street, Hikkaduwa'),
('Thalpe Fuel Center', 6.0156, 80.2895, 'Thalpe', 4.5, 76, '23 Beach Road, Thalpe'),

-- MATARA DISTRICT
('Matara Main Petrol Station', 5.7489, 80.5469, 'Matara', 4.7, 234, '65 Main Street, Matara'),
('Weligama Fuel Center', 5.9637, 80.4239, 'Weligama', 4.5, 112, '45 Beach Road, Weligama'),
('Mirissa Petrol Pump', 5.9475, 80.4739, 'Mirissa', 4.6, 98, '12 Mirissa Road, Mirissa'),
('Diyambaluma Fuel Station', 5.9856, 80.3712, 'Dikwella', 4.5, 67, '78 Main Street, Dikwella'),
('Hakmana Petrol Center', 5.8234, 80.6145, 'Hakmana', 4.4, 54, '34 Highway Road, Hakmana'),

-- JAFFNA DISTRICT
('Jaffna City Petrol Station', 9.6615, 80.7855, 'Jaffna', 4.5, 156, '78 Main Street, Jaffna'),
('Nallur Fuel Center', 9.6789, 80.7923, 'Jaffna', 4.6, 134, '45 Nallur Road, Jaffna'),
('Mullaitivu Petrol Pump', 8.3066, 81.2833, 'Mullaitivu', 4.4, 67, '23 Main Street, Mullaitivu'),
('Vavuniya Fuel Station', 8.7543, 80.4932, 'Vavuniya', 4.6, 123, '56 Main Road, Vavuniya'),

-- BATTICALOA DISTRICT
('Batticaloa Main Petrol Station', 7.7089, 81.6956, 'Batticaloa', 4.6, 145, '56 Main Street, Batticaloa'),
('Kalkudah Fuel Center', 7.4809, 81.5642, 'Kalkudah', 4.5, 98, '34 Beach Road, Kalkudah'),
('Kaluthara Petrol Pump', 6.4371, 80.4179, 'Kaluthara', 4.7, 189, '67 Main Street, Kaluthara'),

-- TRINCOMALEE DISTRICT
('Trincomalee City Petrol Station', 8.5711, 81.2335, 'Trincomalee', 4.6, 167, '45 Main Street, Trincomalee'),
('Uppuveli Fuel Center', 8.5900, 81.2350, 'Uppuveli', 4.5, 112, '23 Beach Road, Uppuveli'),
('Anuradhapura Petrol Pump', 8.3352, 80.4048, 'Anuradhapura', 4.7, 201, '78 Main Street, Anuradhapura'),

-- BADULLA DISTRICT
('Badulla Main Petrol Station', 6.9906, 81.2683, 'Badulla', 4.5, 134, '56 Main Street, Badulla'),
('Kandy-Badulla Highway Fuel Stop', 7.0506, 81.0183, 'Badulla', 4.6, 145, '45 Highway Road, Badulla'),
('Nuwara Eliya Petrol Pump', 6.9497, 80.7861, 'Nuwara Eliya', 4.7, 178, '34 Main Street, Nuwara Eliya'),

-- KEGALLE DISTRICT
('Kegalle City Petrol Station', 7.2556, 80.8419, 'Kegalle', 4.6, 156, '67 Main Street, Kegalle'),
('Mawanella Fuel Center', 6.7542, 80.7231, 'Mawanella', 4.5, 112, '45 Main Road, Mawanella'),

-- RATNAPURA DISTRICT
('Ratnapura Main Petrol Station', 6.7128, 80.3961, 'Ratnapura', 4.6, 143, '56 Main Street, Ratnapura'),
('Kuruwita Fuel Center', 6.6358, 80.5214, 'Kuruwita', 4.5, 98, '23 Main Road, Kuruwita'),

-- PUTTALAM DISTRICT
('Puttalam Main Petrol Station', 8.0281, 79.8308, 'Puttalam', 4.6, 134, '45 Main Street, Puttalam'),
('Chilaw Fuel Center', 7.1431, 79.8016, 'Chilaw', 4.5, 112, '34 Main Road, Chilaw'),
('Kurunegala Petrol Pump', 7.4818, 80.6337, 'Kurunegala', 4.7, 189, '78 Main Street, Kurunegala');

-- COMPREHENSIVE SERVICE STATIONS ACROSS SRI LANKA (UNIQUE COORDINATES)
INSERT INTO service_stations (name, latitude, longitude, city, rating, reviews, full_address) VALUES
-- COLOMBO DISTRICT
('Premier Auto Service Center', 6.9271, 80.7789, 'Colombo', 4.8, 267, '42 Main Street, Colombo 7'),
('Colombo Motor Repairs', 6.8973, 80.7751, 'Colombo', 4.6, 198, '15 Galle Road, Colombo 4'),
('City Garage & Services', 6.9467, 80.8016, 'Colombo', 4.7, 234, '78 Main Street, Colombo 11'),
('Expert Auto Care Center', 6.9032, 80.7639, 'Colombo', 4.5, 167, '22 Horton Place, Colombo 7'),
('Colombo Tire Shop', 6.8825, 80.7681, 'Colombo', 4.6, 143, '12 Park Road, Colombo 2'),
('Premium Auto Service', 6.8641, 80.7547, 'Colombo', 4.9, 203, '89 Baseline Road, Colombo 5'),
('Colombo Oil Change Center', 6.9163, 80.7920, 'Colombo', 4.4, 112, '56 Maitland Crescent, Colombo 7'),
('Speedwell Service Station', 6.8856, 80.7703, 'Colombo', 4.6, 98, '33 Janadhipathi Mawatha, Colombo 1'),
('Tech Auto Repair', 6.9305, 80.8135, 'Colombo', 4.7, 145, '67 Ward Place, Colombo 7'),
('Prime Service Hub', 6.8745, 80.7681, 'Colombo', 4.8, 189, '12 Bauddhaloka Mawatha, Colombo 5'),

-- KANDY DISTRICT
('Kandy Auto Service Center', 6.9271, 80.6386, 'Kandy', 4.7, 212, '45 Dalada Veediya, Kandy'),
('Kandy Motor Repairs', 6.8845, 80.7734, 'Kandy', 4.5, 156, '123 Peradeniya Road, Kandy'),
('Peradeniya Service Hub', 6.9123, 80.6456, 'Kandy', 4.6, 178, '89 Kundasale Road, Kandy'),
('Kandy Tire Center', 6.9216, 80.6289, 'Kandy', 4.5, 145, '34 Lake Road, Kandy'),
('Kandy Brake Service', 6.9345, 80.6712, 'Kandy', 4.7, 134, '45 Strawberry Hill Road, Kandy'),

-- GALLE DISTRICT
('Galle City Auto Services', 6.0535, 80.2170, 'Galle', 4.7, 201, '52 Church Street, Galle'),
('Unawatuna Tire Center', 6.0321, 80.2345, 'Galle', 4.5, 134, '78 Unawatuna Road, Galle'),
('Ambalangoda Motor Repairs', 6.2358, 80.0647, 'Ambalangoda', 4.6, 112, '34 Main Street, Ambalangoda'),
('Hikkaduwa Service Center', 6.1492, 80.1289, 'Hikkaduwa', 4.5, 89, '56 Main Street, Hikkaduwa'),
('Thalpe Auto Care', 6.0156, 80.2895, 'Thalpe', 4.6, 76, '23 Beach Road, Thalpe'),

-- MATARA DISTRICT
('Matara Main Auto Services', 5.7489, 80.5469, 'Matara', 4.8, 256, '65 Main Street, Matara'),
('Weligama Service Center', 5.9637, 80.4239, 'Weligama', 4.6, 145, '45 Beach Road, Weligama'),
('Mirissa Auto Care', 5.9475, 80.4739, 'Mirissa', 4.5, 123, '12 Mirissa Road, Mirissa'),
('Dikwella Motor Repairs', 5.9856, 80.3712, 'Dikwella', 4.5, 98, '78 Main Street, Dikwella'),
('Hakmana Service Center', 5.8234, 80.6145, 'Hakmana', 4.4, 67, '34 Highway Road, Hakmana'),

-- JAFFNA DISTRICT
('Jaffna City Auto Services', 9.6615, 80.7855, 'Jaffna', 4.6, 178, '78 Main Street, Jaffna'),
('Nallur Motor Repairs', 9.6789, 80.7923, 'Jaffna', 4.5, 145, '45 Nallur Road, Jaffna'),
('Mullaitivu Service Center', 8.3066, 81.2833, 'Mullaitivu', 4.7, 156, '23 Main Street, Mullaitivu'),
('Vavuniya Auto Service', 8.7543, 80.4932, 'Vavuniya', 4.6, 134, '56 Main Road, Vavuniya'),

-- BATTICALOA DISTRICT
('Batticaloa Main Auto Services', 7.7089, 81.6956, 'Batticaloa', 4.6, 189, '56 Main Street, Batticaloa'),
('Kalkudah Tire Shop', 7.4809, 81.5642, 'Kalkudah', 4.5, 134, '34 Beach Road, Kalkudah'),
('Kaluthara Service Hub', 6.4371, 80.4179, 'Kaluthara', 4.7, 201, '67 Main Street, Kaluthara'),

-- TRINCOMALEE DISTRICT
('Trincomalee Auto Services', 8.5711, 81.2335, 'Trincomalee', 4.6, 167, '45 Main Street, Trincomalee'),
('Uppuveli Motor Repairs', 8.5900, 81.2350, 'Uppuveli', 4.5, 123, '23 Beach Road, Uppuveli'),
('Anuradhapura Service Center', 8.3352, 80.4048, 'Anuradhapura', 4.7, 212, '78 Main Street, Anuradhapura'),

-- BADULLA DISTRICT
('Badulla Main Auto Services', 6.9906, 81.2683, 'Badulla', 4.6, 145, '56 Main Street, Badulla'),
('Kandy-Badulla Auto Hub', 7.0506, 81.0183, 'Badulla', 4.5, 156, '45 Highway Road, Badulla'),
('Nuwara Eliya Service Center', 6.9497, 80.7861, 'Nuwara Eliya', 4.7, 189, '34 Main Street, Nuwara Eliya'),

-- KEGALLE DISTRICT
('Kegalle City Auto Services', 7.2556, 80.8419, 'Kegalle', 4.6, 167, '67 Main Street, Kegalle'),
('Mawanella Motor Repairs', 6.7542, 80.7231, 'Mawanella', 4.5, 134, '45 Main Road, Mawanella'),

-- RATNAPURA DISTRICT
('Ratnapura Main Auto Services', 6.7128, 80.3961, 'Ratnapura', 4.6, 156, '56 Main Street, Ratnapura'),
('Kuruwita Service Center', 6.6358, 80.5214, 'Kuruwita', 4.5, 112, '23 Main Road, Kuruwita'),

-- PUTTALAM DISTRICT
('Puttalam Auto Services', 8.0281, 79.8308, 'Puttalam', 4.6, 145, '45 Main Street, Puttalam'),
('Chilaw Motor Repairs', 7.1431, 79.8016, 'Chilaw', 4.5, 123, '34 Main Road, Chilaw'),
('Kurunegala Service Hub', 7.4818, 80.6337, 'Kurunegala', 4.7, 201, '78 Main Street, Kurunegala');
