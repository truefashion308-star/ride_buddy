# Fuel Price Auto-Update Feature - Setup Guide

## Overview
This feature automatically updates fuel prices daily from real-world data while allowing users to manually override prices when needed. Users won't be bothered daily—prices update automatically in the background.

## 🎯 What It Does
- ✅ **Auto-Updates**: Fetches real fuel prices daily (Petrol & Diesel separately)
- ✅ **Manual Override**: Users can manually set prices anytime from the profile
- ✅ **Last Updated**: Shows when prices were last updated
- ✅ **Price History**: Keeps track of all price changes over time
- ✅ **User Control**: Toggle auto-update on/off per user preference

---

## 📋 Setup Steps

### Step 1: Run SQL Migration in Supabase
1. Go to your Supabase dashboard
2. Navigate to **SQL Editor**
3. Click **New Query**
4. Open `fuel_price_auto_update.sql` and copy all content
5. Paste into the SQL editor and click **Run**

This creates:
- New columns in `user_preferences` table
- `fuel_price_history` table to track price changes

### Step 2: Install Dependencies
Run in terminal:
```bash
flutter pub get
```

This installs the `http` package needed for API calls.

### Step 3: Update the Fuel Price API Endpoint (Optional but Recommended)

Edit `fuel_price_service.dart`:
```dart
static const String FUEL_PRICE_API = 'https://api.example.com/fuel-prices';
```

**Options for Sri Lanka fuel prices:**

1. **Government Energy Board API** (Recommended)
   - Check if Sri Lanka's Energy Board provides an API
   - Replace the URL accordingly

2. **Public APIs**
   - Look for fuel price APIs that cover Sri Lanka
   - Example: GlobalPetrolPrices API

3. **Custom Backend**
   - Create a Supabase Edge Function that scrapes prices
   - Update the API endpoint URL

4. **Default Prices** (Current)
   - Falls back to hardcoded Sri Lankan prices
   - Users can manually override anytime

---

## 🔧 Integration with Your App

### Auto-Update on App Startup
Add this to your `main.dart` after app initialization:

```dart
import 'services/fuel_price_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  // ... existing code ...

  // Auto-update fuel prices on app startup
  final fuelPriceService = FuelPriceService();
  fuelPriceService.autoUpdateAllFuelPrices();

  runApp(
    MultiProvider(
      // ... existing code ...
    ),
  );
}
```

### Auto-Update Periodically (Background Task)
For daily updates without user action, you can use `workmanager` package:

```bash
flutter pub add workmanager
```

Add to `main.dart`:
```dart
import 'package:workmanager/workmanager.dart';

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == 'updateFuelPrices') {
      final fuelService = FuelPriceService();
      await fuelService.autoUpdateAllFuelPrices();
    }
    return Future.value(true);
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize background tasks
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'updateFuelPrices',
    'updateFuelPrices',
    frequency: Duration(days: 1),
    initialDelay: Duration(minutes: 10),
  );

  // ... rest of main ...
}
```

---

## 📱 User Interface

The Fuel Price page now shows:

1. **Last Updated Info Card**
   - Shows when prices were last updated (e.g., "2h ago")
   - Manual "Refresh" button to fetch latest prices

2. **Petrol Price Input**
   - Allows manual override
   - Shows current auto-updated price

3. **Diesel Price Input**
   - Separate tracking for diesel
   - Users can set different prices

4. **Auto-Update Toggle**
   - Turn automatic updates on/off
   - Even with toggle OFF, manual override still works

5. **Info Box**
   - Explains the auto-update system
   - Shows that manual override is always available

---

## 🗄️ Database Schema

### user_preferences (Updated)
```sql
fuel_price_petrol        DECIMAL     -- Current petrol price in LKR
fuel_price_diesel        DECIMAL     -- Current diesel price in LKR
fuel_price_last_updated  TIMESTAMP   -- When prices were last updated
fuel_price_auto_update   BOOLEAN     -- Auto-update toggle (default: true)
```

### fuel_price_history (New)
```sql
id              UUID        -- Primary key
fuel_type       TEXT        -- 'petrol' or 'diesel'
price           DECIMAL     -- Price in LKR
source          TEXT        -- 'auto_update' or 'manual'
updated_by      UUID        -- User who updated (for manual changes)
recorded_at     TIMESTAMP   -- When the change was recorded
created_at      TIMESTAMP   -- Record creation time
```

---

## 🔄 How It Works

### User Journey
1. User first opens the app → auto-update checks if prices need updating
2. If last update was > 24 hours ago → fetches new prices from API
3. User opens Profile → Fuel Prices page shows:
   - Last update time
   - Current petrol & diesel prices
   - Toggle to enable/disable auto-updates
4. User can click "Refresh" button to manually fetch latest prices
5. User can manually enter different prices (override auto-update)
6. When user saves manual prices → marked as "manual" in history

### Price Update Flow
```
Auto-Update Enabled
    ↓
Check if > 24h since last update
    ↓
Fetch from API (or use defaults)
    ↓
Update user_preferences table
    ↓
Record in fuel_price_history
    ↓
User sees updated prices next time they open the app

Manual Override
    ↓
User enters price manually
    ↓
Click "Save"
    ↓
Update user_preferences
    ↓
Record in fuel_price_history (source: 'manual')
```

---

## 🚀 Features Added

### FuelPriceService Methods
- `fetchFuelPrices()` - Fetch from API or return defaults
- `updateFuelPrice()` - Update user's fuel price
- `autoUpdateAllFuelPrices()` - Update all users with auto-update enabled
- `getUserFuelPrices()` - Get current prices for a user
- `setAutoUpdate()` - Toggle auto-update on/off
- `getFuelPriceHistory()` - Get price change history
- `shouldUpdatePrices()` - Check if update is needed (>24h old)

---

## 💡 Usage Examples

### In Your App Code
```dart
final fuelService = FuelPriceService();

// Get user's current prices
var prices = await fuelService.getUserFuelPrices(userId);
double petrolPrice = prices['fuel_price_petrol'];
double dieselPrice = prices['fuel_price_diesel'];

// Manually update prices
await fuelService.updateFuelPrice(
  userId: userId,
  fuelType: 'petrol',
  price: 410.00,
  source: 'manual',
);

// Toggle auto-update
await fuelService.setAutoUpdate(userId: userId, enabled: true);
```

---

## 🔗 Next Steps

1. **Run the SQL migration** (`fuel_price_auto_update.sql`)
2. **Get http package** (`flutter pub get`)
3. **Update the API endpoint** if you have a real prices API
4. **Add auto-update to main.dart** (see Integration section)
5. **Test with the new Fuel Price UI**

---

## 📝 Testing

1. Open the app → Prices auto-update on startup
2. Go to Profile → Fuel Prices
3. Click "Refresh" button → Fetches latest prices
4. Enter manual prices → Click Save → Verify price history
5. Toggle auto-update on/off → Check it persists
6. Close and reopen app → Auto-update still works

---

## ❓ Troubleshooting

**Q: Prices not updating from API?**
- Check if API endpoint is correct
- Verify network connectivity
- Check Firestore logs for errors
- Falls back to default Sri Lankan prices if API fails

**Q: Manual prices not saving?**
- Ensure user is logged in
- Check Supabase RLS policies (should allow updates)
- Check browser console/app logs for errors

**Q: Auto-update toggle not working?**
- Verify `setAutoUpdate()` call succeeds
- Check `fuel_price_auto_update` column exists in database
- Restart app to reload preferences

---

## 📊 Price History Analytics

You can query `fuel_price_history` to:
- Track price changes over time
- See which prices were manual vs automatic
- Generate price trend reports
- Identify when fuel prices changed

Example SQL:
```sql
SELECT fuel_type, price, source, recorded_at
FROM fuel_price_history
ORDER BY recorded_at DESC
LIMIT 30;
```

---

## 🔐 Security Notes

- Prices are stored per user (RLS policies isolate data)
- Manual overrides record the user ID for audit trail
- History table keeps permanent record of all changes
- Update frequency limited to once per 24 hours (configurable in `shouldUpdatePrices()`)
