# Advanced Fuel Tracker - Complete Implementation Guide

## 📋 Overview

You now have a complete, production-ready fuel tracking system with:

✅ **Multi-vehicle support**  
✅ **Comprehensive analytics** (fuel economy, cost analysis)  
✅ **Fuel range prediction**  
✅ **Real-time notifications** (low fuel alerts)  
✅ **Fleet dashboard** (compare multiple vehicles)  
✅ **Charts & visualizations**  

---

## 🏗️ Architecture

### Files Created

```
lib/
├── services/
│   ├── fuel_tracker_service.dart          (original)
│   └── advanced_fuel_tracker_service.dart (new - analytics & notifications)
│
├── screens/
│   ├── fuel_analytics_dashboard.dart      (vehicle analytics)
│   ├── fuel_notifications_panel.dart      (alerts & messages)
│   └── multi_vehicle_dashboard.dart       (fleet comparison)
```

---

## 🗄️ Database Schema Updates

### New Tables

```sql
-- Run in Supabase SQL Editor
-- See FUEL_TRACKER_SCHEMA.sql for complete schema

-- Key additions:
notifications table
├── id (UUID)
├── vehicle_id (FK)
├── type (low_fuel, service_due, price_spike)
├── title, message
├── read (boolean)
└── created_at

-- New column in refill_records:
average_at_fill - stores the average calculated at time of full tank fill
```

---

## 📱 Integration Steps

### Step 1: Update Supabase Schema

```sql
-- 1. Run all commands from FUEL_TRACKER_SCHEMA.sql
-- 2. This creates:
--    - vehicles table (updated)
--    - refill_records table (with new columns)
--    - notifications table (new)
```

### Step 2: Import Services in home.dart

```dart
import 'package:ride_buddy/services/fuel_tracker_service.dart';
import 'package:ride_buddy/services/advanced_fuel_tracker_service.dart';
import 'package:ride_buddy/screens/fuel_analytics_dashboard.dart';
import 'package:ride_buddy/screens/fuel_notifications_panel.dart';
import 'package:ride_buddy/screens/multi_vehicle_dashboard.dart';
```

### Step 3: Initialize Services

```dart
class _HomeScreenState extends State<HomeScreen> {
  late FuelTrackerService _fuelService;
  late AdvancedFuelTrackerService _analyticsService;
  List<Vehicle> vehicles = [];
  Vehicle? selectedVehicle;

  @override
  void initState() {
    super.initState();
    _fuelService = FuelTrackerService();
    _analyticsService = AdvancedFuelTrackerService();
    loadVehicles();
    startNotificationCheck();
  }

  Future<void> loadVehicles() async {
    try {
      final loadedVehicles = await _fuelService.getVehicles();
      setState(() {
        vehicles = loadedVehicles;
        if (vehicles.isNotEmpty) {
          selectedVehicle = vehicles.first;
        }
      });
    } catch (e) {
      print('Error loading vehicles: $e');
    }
  }

  // Check for low fuel every 30 minutes
  void startNotificationCheck() {
    Timer.periodic(const Duration(minutes: 30), (timer) async {
      if (selectedVehicle?.id != null) {
        await _analyticsService.checkAndNotifyLowFuel(selectedVehicle!.id!);
      }
    });
  }
}
```

### Step 4: Create Analytics Navigation

```dart
// Add to AppBar or drawer menu:

ListTile(
  leading: const Icon(Icons.analytics),
  title: const Text('Fuel Analytics'),
  onTap: () {
    if (selectedVehicle?.id != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FuelAnalyticsDashboard(
            vehicleId: selectedVehicle!.id!,
            vehicleName: selectedVehicle!.number,
          ),
        ),
      );
    }
  },
),

// Fleet Dashboard (if multiple vehicles)
if (vehicles.length > 1)
  ListTile(
    leading: const Icon(Icons.groups),
    title: const Text('Fleet Dashboard'),
    onTap: () {
      final vehicleNames = {
        for (var v in vehicles) v.id!: v.number,
      };
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MultiVehicleDashboard(
            vehicleIds: vehicles.map((v) => v.id!).toList(),
            vehicleNames: vehicleNames,
          ),
        ),
      );
    },
  ),

// Notifications
ListTile(
  leading: const Icon(Icons.notifications),
  title: const Text('Notifications'),
  onTap: () {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        child: FuelNotificationsPanel(
          vehicleId: selectedVehicle?.id ?? '',
          onRefresh: () async {
            await loadVehicles();
          },
        ),
      ),
    );
  },
),
```

---

## 🎯 Key Features Explained

### 1. FuelAnalytics

**What it calculates:**
- Best/worst fuel economy
- Average cost per liter and per km
- Days tracked
- Total refills and full tanks

**Usage:**
```dart
final analytics = await _analyticsService.getFuelAnalytics(vehicleId);
print('Current avg: ${analytics.latestAverage} km/L');
print('Total spent: Rs ${analytics.totalCost}');
```

### 2. CostAnalytics

**What it provides:**
- Total spent on fuel
- Cost per trip
- Monthly breakdown
- Monthly projection

**Usage:**
```dart
final costAnalytics = await _analyticsService.getCostAnalytics(vehicleId);
print('This month: Rs ${costAnalytics.totalSpent}');
print('Monthly projection: Rs ${costAnalytics.monthlyProjection}');
```

### 3. FuelRangeData

**What it estimates:**
- Estimated driving range based on current fuel
- Current fuel amount
- Low fuel warning flag

**Usage:**
```dart
final range = await _analyticsService.getFuelRange(vehicleId);
if (range.lowFuel) {
  // Show warning
}
print('Can drive: ${range.estimatedRange} km');
```

### 4. Notifications

**Automatic triggers:**
- Low fuel alert when fuel < 5L
- Once per 24 hours only (to avoid spam)

**Manual creation:**
```dart
await _analyticsService.createNotification(
  vehicleId: vehicleId,
  type: 'low_fuel',
  title: 'Low Fuel Alert',
  message: 'Please refuel soon',
);
```

### 5. Multi-Vehicle Comparison

**Provides:**
- Fleet summary stats
- Vehicle performance comparison
- Ranking by fuel economy
- Best and worst performers

---

## 📊 Widget Usage Examples

### Analytics Dashboard
```dart
FuelAnalyticsDashboard(
  vehicleId: vehicle.id!,
  vehicleName: vehicle.number,
)
```
Shows: Fuel range, economy stats, cost analysis, tracking summary

### Notifications Panel
```dart
FuelNotificationsPanel(
  vehicleId: vehicle.id!,
  onRefresh: () { /* refresh logic */ },
)
```
Shows: Unread notifications with type badges and timestamps

### Multi-Vehicle Dashboard
```dart
MultiVehicleDashboard(
  vehicleIds: ['vehicle-1', 'vehicle-2'],
  vehicleNames: {
    'vehicle-1': 'Honda Civic',
    'vehicle-2': 'Toyota Camry',
  },
)
```
Shows: Fleet summary, vehicle comparison, performance ranking

---

## 🔔 Notification System

### How Low Fuel Notifications Work

1. **Automatic Check**: Runs every 30 minutes
2. **Threshold**: Triggers when fuel < 5L
3. **Cooldown**: Only one notification per 24 hours
4. **Manual Dismiss**: Users can mark as read

### Creating Custom Notifications

```dart
// Service alert example:
await _analyticsService.createNotification(
  vehicleId: vehicleId,
  type: 'service_due',
  title: 'Service Reminder',
  message: 'Next service due in 500 km',
);

// Price spike example:
await _analyticsService.createNotification(
  vehicleId: vehicleId,
  type: 'price_spike',
  title: 'Fuel Price Alert',
  message: 'Fuel prices increased 5%',
);
```

---

## 📈 Charts & Analytics Data

### Getting Chart Data

```dart
// Last 30 days
final chartData = await _analyticsService.getChartData(
  vehicleId,
  daysBack: 30,
);

// ChartDataPoint contains:
// - date, average, mileage, fuelAdded, cost
// Use with fl_chart package for visualization
```

### Example Chart Implementation

```dart
import 'package:fl_chart/fl_chart.dart';

List<FlSpot> spots = chartData
    .map((point) => FlSpot(
      point.date.millisecondsSinceEpoch.toDouble(),
      point.average,
    ))
    .toList();

LineChart(
  LineChartData(
    lineBarsData: [
      LineChartBarData(
        spots: spots,
        isCurved: true,
        color: Colors.blue,
      ),
    ],
  ),
)
```

---

## 🛠️ Advanced Configuration

### Change Low Fuel Threshold

In `advanced_fuel_tracker_service.dart`:
```dart
const double LOW_FUEL_THRESHOLD = 5.0; // Change to your preference
```

### Change Default Average

```dart
const double DEFAULT_AVG_KM_PER_LITER = 10.0; // Change if needed
```

### Change Price Per Liter

```dart
const double DEFAULT_PRICE_PER_LITRE = 100.0; // Update for your region
```

---

## 🚀 Best Practices

### 1. Call RefreshAnalytics After Refill
```dart
Future<void> saveRefill() async {
  await _fuelService.addRefill(
    vehicleId: selectedVehicle!.id!,
    currentMileage: mileage,
    fuelCost: cost,
    isManualFull: isFull,
  );
  
  // Check for low fuel notification
  await _analyticsService.checkAndNotifyLowFuel(selectedVehicle!.id!);
  
  // Refresh state
  await loadVehicles();
}
```

### 2. Cache Analytics Results
```dart
// Don't call on every build - cache and refresh on demand
Map<String, FuelAnalytics> _analyticsCache = {};

Future<FuelAnalytics> getAnalyticsWithCache(String vehicleId) async {
  if (_analyticsCache.containsKey(vehicleId)) {
    return _analyticsCache[vehicleId]!;
  }
  
  final analytics = await _analyticsService.getFuelAnalytics(vehicleId);
  _analyticsCache[vehicleId] = analytics;
  return analytics;
}
```

### 3. Handle Errors Gracefully
```dart
try {
  final analytics = await _analyticsService.getFuelAnalytics(vehicleId);
  // Use data
} on PostgrestException catch (e) {
  // Database error
  print('Database error: ${e.message}');
} catch (e) {
  // Other errors
  print('Error: $e');
}
```

---

## 📊 Dashboard Layout Example

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('RideBuddy Dashboard'),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: _showNotifications,
        ),
        PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(child: Text('Analytics')),
            const PopupMenuItem(child: Text('Compare Vehicles')),
            const PopupMenuItem(child: Text('Export Data')),
          ],
        ),
      ],
    ),
    body: SingleChildScrollView(
      child: Column(
        children: [
          // Fuel Range Card (high priority)
          _buildFuelRangeCard(),
          
          // Quick Stats
          _buildQuickStatsRow(),
          
          // Recent Refills
          _buildRecentRefills(),
          
          // Analytics Quick Links
          _buildAnalyticsLinks(),
        ],
      ),
    ),
  );
}
```

---

## 🔍 Troubleshooting

**Q: Notifications not appearing?**
- Check low fuel threshold value
- Verify notification table has data
- Ensure checkAndNotifyLowFuel() is being called

**Q: Analytics showing old data?**
- Clear app cache
- Verify refill records exist in database
- Check vehicle has at least one full tank recorded

**Q: Fleet dashboard not comparing correctly?**
- Ensure all vehicles have refill records
- Verify vehicle IDs are correct
- Check that all vehicles have current_avg calculated

---

## 📱 UI Components Summary

| Component | Location | Purpose |
|-----------|----------|---------|
| FuelAnalyticsDashboard | screens/fuel_analytics_dashboard.dart | View detailed analytics for single vehicle |
| FuelNotificationsPanel | screens/fuel_notifications_panel.dart | Display and manage notifications |
| MultiVehicleDashboard | screens/multi_vehicle_dashboard.dart | Compare and analyze multiple vehicles |
| AdvancedFuelTrackerService | services/advanced_fuel_tracker_service.dart | Backend for all analytics features |

---

## 🎓 Next Steps

1. **Database**: Run SQL schema in Supabase
2. **Services**: Copy fuel_tracker_service.dart & advanced_fuel_tracker_service.dart
3. **Screens**: Copy all dashboard and notification widgets
4. **Integration**: Update home.dart with navigation
5. **Testing**: Test with sample vehicles and refills
6. **Customization**: Adjust thresholds and styling
7. **Deployment**: Push to production

---

## 📞 Support

For issues or questions:
1. Check the troubleshooting section
2. Verify database tables exist
3. Check for errors in console logs
4. Ensure Supabase credentials are correct

**Last Updated**: March 2026  
**Version**: 2.0 (Advanced Edition)
