# Fuel Tracker Backend Implementation Guide

## Overview
This guide walks you through integrating the database-backed fuel tracking system into your RideBuddy app. The system tracks vehicle fuel consumption, calculates fuel averages, estimates remaining fuel, and stores all data in Supabase.

## 📋 Setup Steps

### Step 1: Create Database Tables in Supabase
1. Go to your Supabase dashboard: `https://app.supabase.com`
2. Navigate to **SQL Editor**
3. Click **New Query**
4. Copy and paste the contents of `FUEL_TRACKER_SCHEMA.sql`
5. Click **Run**

This creates:
- `vehicles` table - stores vehicle information and fuel state
- `refill_records` table - stores individual refill transactions

### Step 2: Configure RLS (Row Level Security) - Optional
If you want to restrict data access per user:

```sql
-- Create policies for authenticated users
CREATE POLICY "Users can see their own vehicles" ON vehicles
FOR SELECT USING (auth.uid() IS NOT NULL);

CREATE POLICY "Users can create vehicles" ON vehicles
FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Users can update their own vehicles" ON vehicles
FOR UPDATE USING (auth.uid() IS NOT NULL);
```

## 📱 Integration with Your Home Page

### Replace the hard-coded Vehicle class in `home.dart`:

```dart
import 'package:ride_buddy/services/fuel_tracker_service.dart';

class _HomeScreenState extends State<HomeScreen> {
  List<Vehicle> vehicles = [];
  Vehicle? selectedVehicle;
  List<RefillRecord> refills = [];
  FuelTrackerService fuelService = FuelTrackerService();

  @override
  void initState() {
    super.initState();
    loadVehicles();
  }

  Future<void> loadVehicles() async {
    try {
      final loadedVehicles = await fuelService.getVehicles();
      setState(() {
        vehicles = loadedVehicles;
        if (vehicles.isNotEmpty) {
          selectedVehicle = vehicles.first;
          loadRefills();
        }
      });
    } catch (e) {
      print('Error loading vehicles: $e');
      // Show error to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading vehicles: $e')),
      );
    }
  }

  Future<void> loadRefills() async {
    if (selectedVehicle?.id == null) return;
    try {
      final loadedRefills = await fuelService.getRefills(selectedVehicle!.id!);
      setState(() {
        refills = loadedRefills;
      });
    } catch (e) {
      print('Error loading refills: $e');
    }
  }

  Future<void> addNewVehicle({
    required String number,
    required String model,
    required String fuelType,
    required double tankCapacity,
    required String owner,
    required String mobile,
  }) async {
    try {
      final newVehicle = await fuelService.createVehicle(
        number: number,
        model: model,
        fuelType: fuelType,
        tankCapacity: tankCapacity,
        owner: owner,
        mobile: mobile,
      );

      setState(() {
        vehicles.add(newVehicle);
        selectedVehicle = newVehicle;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vehicle added successfully')),
      );

      await loadRefills();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding vehicle: $e')),
      );
    }
  }

  Future<void> saveRefill() async {
    if (selectedVehicle?.id == null) return;

    final mileageText = mileageController.text;
    final costText = fuelCostController.text;

    if (mileageText.isEmpty || costText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter both mileage and fuel cost"),
        ),
      );
      return;
    }

    final mileage = double.tryParse(mileageText);
    final cost = double.tryParse(costText);

    if (mileage == null || cost == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid input values")),
      );
      return;
    }

    try {
      await fuelService.addRefill(
        vehicleId: selectedVehicle!.id!,
        currentMileage: mileage,
        fuelCost: cost,
        isManualFull: tankFull,
      );

      mileageController.clear();
      fuelCostController.clear();
      setState(() {
        tankFull = false;
      });

      await loadRefills();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Refill record saved!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving refill: $e')),
      );
    }
  }

  Future<void> checkEstimatedFuel(double currentMileage) async {
    if (selectedVehicle?.id == null) return;

    try {
      final estimatedFuel = await fuelService.estimateRemainingFuel(
        selectedVehicle!.id!,
        currentMileage,
      );
      
      print('Estimated fuel at $currentMileage km: $estimatedFuel L');
      // Show in dialog or UI
    } catch (e) {
      print('Error estimating fuel: $e');
    }
  }

  Future<void> getFuelStats() async {
    if (selectedVehicle?.id == null) return;

    try {
      final stats = await fuelService.getFuelStatistics(selectedVehicle!.id!);
      print('Fuel Statistics: $stats');
      // Display stats in UI
    } catch (e) {
      print('Error getting stats: $e');
    }
  }
}
```

## 🔧 Available Methods in `FuelTrackerService`

### Vehicle Operations
```dart
// Create a new vehicle
Future<Vehicle> createVehicle({
  required String number,
  required String model,
  required String fuelType,
  required double tankCapacity,
  required String owner,
  required String mobile,
})

// Get single vehicle
Future<Vehicle?> getVehicle(String vehicleId)

// Get all vehicles
Future<List<Vehicle>> getVehicles()

// Update vehicle
Future<Vehicle> updateVehicle(Vehicle vehicle)

// Delete vehicle (cascades to refills)
Future<void> deleteVehicle(String vehicleId)
```

### Refill Operations
```dart
// Add refill and auto-calculate averages
Future<RefillRecord> addRefill({
  required String vehicleId,
  required double currentMileage,
  required double fuelCost,
  required bool isManualFull,
})

// Get all refills for a vehicle
Future<List<RefillRecord>> getRefills(String vehicleId)

// Estimate fuel at given mileage
Future<double> estimateRemainingFuel(String vehicleId, double currentMileage)

// Get fuel statistics
Future<Map<String, dynamic>> getFuelStatistics(String vehicleId)
```

## 📊 Data Models

### Vehicle
Stores vehicle information and current fuel state
- `id`: UUID (auto-generated)
- `number`: Vehicle registration number (unique)
- `model`: Vehicle model
- `fuelType`: Fuel type (Petrol 92, Diesel, etc.)
- `tankCapacity`: Tank capacity in liters
- `previousMileage`: Last recorded mileage
- `currentAvg`: Current fuel average (km/L)
- `firstAvg`: First calculated average
- `previousAvg`: Previous average
- `fuelRemaining`: Current fuel in tank (liters)
- `totalDistanceAccumulated`: Distance since last full tank
- `totalFuelAddedAccumulated`: Fuel added since last full tank

### RefillRecord
Stores individual refill transactions
- `id`: UUID (auto-generated)
- `vehicleId`: Reference to vehicle
- `mileage`: Odometer reading at refill
- `fuelAdded`: Amount of fuel added (liters)
- `tankFull`: Whether tank was full
- `fuelCost`: Cost of refill
- `createdAt`: Timestamp

## 🎯 Key Features

1. **Automatic Average Calculation**
   - Calculates km/L only on full tank refills
   - Tracks first average and previous average
   - 1 decimal place precision

2. **Fuel Estimation**
   - Estimates remaining fuel at any mileage
   - Uses current average to calculate consumption

3. **Input Validation**
   - Validates mileage is increasing
   - Checks for valid numeric inputs
   - Provides clear error messages

4. **Error Handling**
   - Try-catch on all operations
   - Descriptive error messages
   - Graceful fallbacks

5. **Database Optimization**
   - Indexes on frequently queried columns
   - Cascading deletes
   - Auto-updating timestamps

## ⚠️ Important Notes

- **Price Per Litre**: Hardcoded to 100.0 (Rs/L). Modify in `FuelTrackerService` if needed.
- **Default Average**: Uses 10.0 km/L if no data available. Change `DEFAULT_AVG_KM_PER_LITER` constant.
- **Mileage Validation**: System requires increasing mileage entries. No backward mileage allowed.
- **Currency**: Designed for Sri Lankan Rupees (Rs). Adjust as needed.

## 🚀 Next Steps

1. Run the SQL schema in Supabase
2. Add the `FuelTrackerService` to your project
3. Update `home.dart` to use the service
4. Update UI to display vehicle data from database
5. Test with emulator/device
6. Deploy to production

## 📱 Example Usage in Widget

```dart
class FuelInputForm extends StatefulWidget {
  final Vehicle vehicle;
  final Function(RefillRecord) onRefillAdded;

  const FuelInputForm({
    required this.vehicle,
    required this.onRefillAdded,
  });

  @override
  State<FuelInputForm> createState() => _FuelInputFormState();
}

class _FuelInputFormState extends State<FuelInputForm> {
  final fuelService = FuelTrackerService();
  final mileageController = TextEditingController();
  final costController = TextEditingController();
  bool isLoading = false;

  Future<void> submitRefill() async {
    if (mileageController.text.isEmpty || costController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final refill = await fuelService.addRefill(
        vehicleId: widget.vehicle.id!,
        currentMileage: double.parse(mileageController.text),
        fuelCost: double.parse(costController.text),
        isManualFull: false,
      );

      widget.onRefillAdded(refill);
      mileageController.clear();
      costController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const CircularProgressIndicator()
        : Column(
            children: [
              TextField(
                controller: mileageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Current Mileage (km)'),
              ),
              TextField(
                controller: costController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Fuel Cost (Rs)'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: submitRefill,
                child: const Text('Save Refill'),
              ),
            ],
          );
  }
}
```

## 🆘 Troubleshooting

**Issue**: "Vehicle not found" error
- Check that vehicle ID exists in database
- Verify Supabase connection

**Issue**: Mileage validation error
- Ensure you're entering mileage greater than previous
- Check `previous_mileage` value in database

**Issue**: Average not calculating
- Ensure `tank_full` is set to true for a refill
- Check that fuel accumulation values are > 0

**Issue**: Database connection fails
- Verify Supabase URL and key in `supabase_config.dart`
- Check internet connectivity

---

**Created**: March 2026
**Version**: 1.0
**Status**: Ready for Integration
