import requests
import json
from datetime import datetime

def fetch_osm_fuel_stations():
    """Fetch all petrol/fuel stations in Sri Lanka from OpenStreetMap"""
    print("⛽ Fetching petrol stations from OpenStreetMap...")
    
    # Overpass API query for fuel stations in Sri Lanka
    # Bounding box: [lat_min, lng_min, lat_max, lng_max] = [5, 79, 10, 82]
    query = """
    [bbox:5,79,10,82];
    (
      node["amenity"="fuel"];
      way["amenity"="fuel"];
      relation["amenity"="fuel"];
    );
    out center;
    """
    
    url = "http://overpass-api.de/api/interpreter"
    
    try:
        response = requests.post(url, data=query, timeout=120)
        data = response.json()
        
        stations = []
        if 'elements' in data:
            for element in data['elements']:
                try:
                    # Get coordinates
                    if 'center' in element:
                        lat = element['center']['lat']
                        lon = element['center']['lon']
                    elif 'lat' in element and 'lon' in element:
                        lat = element['lat']
                        lon = element['lon']
                    else:
                        continue
                    
                    tags = element.get('tags', {})
                    name = tags.get('name', 'Petrol Station')
                    address = tags.get('addr:full', tags.get('addr:street', ''))
                    city = tags.get('addr:city', 'Sri Lanka')
                    
                    station = {
                        "name": name,
                        "latitude": round(lat, 8),
                        "longitude": round(lon, 8),
                        "address": address,
                        "city": city if city else 'Sri Lanka',
                        "rating": 4.5,
                        "reviews": 0
                    }
                    stations.append(station)
                except Exception as e:
                    continue
        
        print(f"✅ Found {len(stations)} petrol stations")
        return stations
    except Exception as e:
        print(f"❌ Error fetching fuel stations: {e}")
        return []

def fetch_osm_car_repair():
    """Fetch all car repair shops in Sri Lanka from OpenStreetMap"""
    print("🔧 Fetching car repair shops from OpenStreetMap...")
    
    # Overpass API query for car repair shops in Sri Lanka
    query = """
    [bbox:5,79,10,82];
    (
      node["shop"="car_repair"];
      way["shop"="car_repair"];
      relation["shop"="car_repair"];
    );
    out center;
    """
    
    url = "http://overpass-api.de/api/interpreter"
    
    try:
        response = requests.post(url, data=query, timeout=120)
        data = response.json()
        
        shops = []
        if 'elements' in data:
            for element in data['elements']:
                try:
                    # Get coordinates
                    if 'center' in element:
                        lat = element['center']['lat']
                        lon = element['center']['lon']
                    elif 'lat' in element and 'lon' in element:
                        lat = element['lat']
                        lon = element['lon']
                    else:
                        continue
                    
                    tags = element.get('tags', {})
                    name = tags.get('name', 'Car Repair')
                    address = tags.get('addr:full', tags.get('addr:street', ''))
                    city = tags.get('addr:city', 'Sri Lanka')
                    
                    shop = {
                        "name": name,
                        "latitude": round(lat, 8),
                        "longitude": round(lon, 8),
                        "address": address,
                        "city": city if city else 'Sri Lanka',
                        "rating": 4.5,
                        "reviews": 0
                    }
                    shops.append(shop)
                except Exception as e:
                    continue
        
        print(f"✅ Found {len(shops)} car repair shops")
        return shops
    except Exception as e:
        print(f"❌ Error fetching car repair shops: {e}")
        return []

def generate_sql(fuel_stations, repair_shops):
    """Generate SQL INSERT statements from OSM data"""
    timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
    sql_file = f"insert_osm_stations_{timestamp}.sql"
    
    with open(sql_file, 'w', encoding='utf-8') as f:
        # Petrol Stations
        f.write("-- PETROL STATIONS FROM OPENSTREETMAP\n")
        f.write("-- Insert all fuel stations\n\n")
        f.write("INSERT INTO petrol_stations (name, latitude, longitude, city, rating, reviews, full_address) VALUES\n")
        
        if fuel_stations:
            for i, station in enumerate(fuel_stations):
                name = station['name'].replace("'", "''")
                address = station['address'].replace("'", "''")
                city = station['city'].replace("'", "''")
                
                comma = "," if i < len(fuel_stations) - 1 else ";"
                f.write(f"('{name}', {station['latitude']}, {station['longitude']}, '{city}', {station['rating']}, {station['reviews']}, '{address}'){comma}\n")
        
        f.write("\n")
        
        # Repair Shops
        f.write("-- SERVICE STATIONS FROM OPENSTREETMAP\n")
        f.write("-- Insert all car repair shops\n\n")
        f.write("INSERT INTO service_stations (name, latitude, longitude, city, rating, reviews, full_address) VALUES\n")
        
        if repair_shops:
            for i, shop in enumerate(repair_shops):
                name = shop['name'].replace("'", "''")
                address = shop['address'].replace("'", "''")
                city = shop['city'].replace("'", "''")
                
                comma = "," if i < len(repair_shops) - 1 else ";"
                f.write(f"('{name}', {shop['latitude']}, {shop['longitude']}, '{city}', {shop['rating']}, {shop['reviews']}, '{address}'){comma}\n")
    
    return sql_file

def main():
    print("\n" + "="*60)
    print("🚀 OpenStreetMap Data Fetcher for Sri Lanka")
    print("="*60 + "\n")
    
    # Fetch data
    fuel_stations = fetch_osm_fuel_stations()
    repair_shops = fetch_osm_car_repair()
    
    # Generate SQL
    if fuel_stations or repair_shops:
        sql_file = generate_sql(fuel_stations, repair_shops)
        
        print(f"\n" + "="*60)
        print(f"📊 SUMMARY")
        print("="*60)
        print(f"✅ Petrol Stations: {len(fuel_stations)}")
        print(f"✅ Repair Shops: {len(repair_shops)}")
        print(f"✅ Total: {len(fuel_stations) + len(repair_shops)} stations")
        print(f"\n📁 SQL file created: {sql_file}")
        print(f"\n📋 Next steps:")
        print(f"   1. Open your Supabase SQL Editor")
        print(f"   2. Open the {sql_file} file")
        print(f"   3. Copy ALL the SQL content")
        print(f"   4. Paste into Supabase SQL Editor")
        print(f"   5. Click 'RUN' button")
        print("="*60 + "\n")
    else:
        print("❌ No data fetched. Check your internet connection.")

if __name__ == "__main__":
    main()
