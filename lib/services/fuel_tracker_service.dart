import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';

// Constants
const double DEFAULT_AVG_KM_PER_LITER = 10.0;
const int AVERAGE_DECIMAL_PLACES = 1;

class Vehicle {
  final String? id;
  final String number;
  final String model;
  final String fuelType;
  final double tankCapacity;
  final double previousMileage;
  final double? firstAvg;
  final double? previousAvg;
  final double? currentAvg;
  final double fuelRemaining;
  final double totalDistanceAccumulated;
  final double totalFuelAddedAccumulated;
  final String owner;
  final String mobile;
  final DateTime createdAt;
  final DateTime updatedAt;

  Vehicle({
    this.id,
    required this.number,
    required this.model,
    required this.fuelType,
    this.tankCapacity = 30.0,
    this.previousMileage = 0.0,
    this.firstAvg,
    this.previousAvg,
    this.currentAvg,
    this.fuelRemaining = 0.0,
    this.totalDistanceAccumulated = 0.0,
    this.totalFuelAddedAccumulated = 0.0,
    required this.owner,
    required this.mobile,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'model': model,
    'fuel_type': fuelType,
    'tank_capacity': tankCapacity,
    'previous_mileage': previousMileage,
    'first_avg': firstAvg,
    'previous_avg': previousAvg,
    'current_avg': currentAvg,
    'fuel_remaining': fuelRemaining,
    'total_distance_accumulated': totalDistanceAccumulated,
    'total_fuel_added_accumulated': totalFuelAddedAccumulated,
    'owner': owner,
    'mobile': mobile,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    try {
      return Vehicle(
        id: json['id'] as String?,
        number: json['number'] as String? ?? 'UNKNOWN',
        model: json['model'] as String? ?? 'UNKNOWN',
        fuelType: json['fuel_type'] as String? ?? 'Unknown',
        tankCapacity: (json['tank_capacity'] as num?)?.toDouble() ?? 30.0,
        previousMileage: (json['previous_mileage'] as num?)?.toDouble() ?? 0.0,
        firstAvg: json['first_avg'] != null
            ? (json['first_avg'] as num).toDouble()
            : null,
        previousAvg: json['previous_avg'] != null
            ? (json['previous_avg'] as num).toDouble()
            : null,
        currentAvg: json['current_avg'] != null
            ? (json['current_avg'] as num).toDouble()
            : null,
        fuelRemaining: (json['fuel_remaining'] as num?)?.toDouble() ?? 0.0,
        totalDistanceAccumulated:
            (json['total_distance_accumulated'] as num?)?.toDouble() ?? 0.0,
        totalFuelAddedAccumulated:
            (json['total_fuel_added_accumulated'] as num?)?.toDouble() ?? 0.0,
        owner: json['owner'] as String? ?? 'Unknown',
        mobile: json['mobile'] as String? ?? 'Unknown',
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to parse Vehicle: $e');
    }
  }

  Vehicle copyWith({
    String? id,
    String? number,
    String? model,
    String? fuelType,
    double? tankCapacity,
    double? previousMileage,
    double? firstAvg,
    double? previousAvg,
    double? currentAvg,
    double? fuelRemaining,
    double? totalDistanceAccumulated,
    double? totalFuelAddedAccumulated,
    String? owner,
    String? mobile,
    DateTime? updatedAt,
  }) => Vehicle(
    id: id ?? this.id,
    number: number ?? this.number,
    model: model ?? this.model,
    fuelType: fuelType ?? this.fuelType,
    tankCapacity: tankCapacity ?? this.tankCapacity,
    previousMileage: previousMileage ?? this.previousMileage,
    firstAvg: firstAvg ?? this.firstAvg,
    previousAvg: previousAvg ?? this.previousAvg,
    currentAvg: currentAvg ?? this.currentAvg,
    fuelRemaining: fuelRemaining ?? this.fuelRemaining,
    totalDistanceAccumulated:
        totalDistanceAccumulated ?? this.totalDistanceAccumulated,
    totalFuelAddedAccumulated:
        totalFuelAddedAccumulated ?? this.totalFuelAddedAccumulated,
    owner: owner ?? this.owner,
    mobile: mobile ?? this.mobile,
    createdAt: createdAt,
    updatedAt: updatedAt ?? DateTime.now(),
  );
}

class RefillRecord {
  final String? id;
  final String vehicleId;
  final double mileage;
  final double fuelAdded;
  final bool tankFull;
  final double fuelCost;
  final double pricePerLitre;
  final DateTime createdAt;

  RefillRecord({
    this.id,
    required this.vehicleId,
    required this.mileage,
    required this.fuelAdded,
    required this.tankFull,
    required this.fuelCost,
    this.pricePerLitre = 100.0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'vehicle_id': vehicleId,
    'mileage': mileage,
    'fuel_added': fuelAdded,
    'tank_full': tankFull,
    'fuel_cost': fuelCost,
    'price_per_litre': pricePerLitre,
    'created_at': createdAt.toIso8601String(),
  };

  factory RefillRecord.fromJson(Map<String, dynamic> json) {
    try {
      return RefillRecord(
        id: json['id'] as String?,
        vehicleId: json['vehicle_id'] as String? ?? '',
        mileage: (json['mileage'] as num?)?.toDouble() ?? 0.0,
        fuelAdded: (json['fuel_added'] as num?)?.toDouble() ?? 0.0,
        tankFull: json['tank_full'] as bool? ?? false,
        fuelCost: (json['fuel_cost'] as num?)?.toDouble() ?? 0.0,
        pricePerLitre: (json['price_per_litre'] as num?)?.toDouble() ?? 100.0,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to parse RefillRecord: $e');
    }
  }
}

class FuelTrackerService {
  late final SupabaseClient _supabase;
  static const String vehiclesTable = 'vehicles';
  static const String refillsTable = 'refill_records';
  static const double pricePerLitre = 100.0;

  FuelTrackerService() {
    _supabase = Supabase.instance.client;
  }

  // ===== VEHICLE OPERATIONS =====

  /// Create a new vehicle in database
  Future<Vehicle> createVehicle({
    required String number,
    required String model,
    required String fuelType,
    required double tankCapacity,
    required String owner,
    required String mobile,
  }) async {
    try {
      final response = await _supabase.from(vehiclesTable).insert({
        'number': number,
        'model': model,
        'fuel_type': fuelType,
        'tank_capacity': tankCapacity,
        'previous_mileage': 0.0,
        'fuel_remaining': 0.0,
        'total_distance_accumulated': 0.0,
        'total_fuel_added_accumulated': 0.0,
        'owner': owner,
        'mobile': mobile,
      }).select();

      if (response.isEmpty) throw Exception('Failed to create vehicle');
      return Vehicle.fromJson(response.first);
    } catch (e) {
      throw Exception('Error creating vehicle: $e');
    }
  }

  /// Get a vehicle by ID
  Future<Vehicle?> getVehicle(String vehicleId) async {
    try {
      final response = await _supabase
          .from(vehiclesTable)
          .select()
          .eq('id', vehicleId)
          .single();

      return Vehicle.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') return null; // Not found
      throw Exception('Error loading vehicle: $e');
    } catch (e) {
      throw Exception('Error loading vehicle: $e');
    }
  }

  /// Get all vehicles for current user
  Future<List<Vehicle>> getVehicles() async {
    try {
      final response = await _supabase.from(vehiclesTable).select();
      return (response as List).map((v) => Vehicle.fromJson(v)).toList();
    } catch (e) {
      throw Exception('Error loading vehicles: $e');
    }
  }

  /// Update vehicle
  Future<Vehicle> updateVehicle(Vehicle vehicle) async {
    try {
      if (vehicle.id == null) throw Exception('Vehicle ID is required');

      final response = await _supabase
          .from(vehiclesTable)
          .update(vehicle.toJson())
          .eq('id', vehicle.id!)
          .select();

      if (response.isEmpty) throw Exception('Failed to update vehicle');
      return Vehicle.fromJson(response.first);
    } catch (e) {
      throw Exception('Error updating vehicle: $e');
    }
  }

  // ===== REFILL OPERATIONS =====

  /// Get all refills for a vehicle
  Future<List<RefillRecord>> getRefills(String vehicleId) async {
    try {
      final response = await _supabase
          .from(refillsTable)
          .select()
          .eq('vehicle_id', vehicleId)
          .order('created_at', ascending: false);

      return (response as List).map((r) => RefillRecord.fromJson(r)).toList();
    } catch (e) {
      throw Exception('Error loading refills: $e');
    }
  }

  /// Add a new refill record
  Future<RefillRecord> addRefill({
    required String vehicleId,
    required double currentMileage,
    required double fuelCost,
    required bool isManualFull,
    double fuelPrice = 300.0,
  }) async {
    try {
      // Load current vehicle state
      final vehicle = await getVehicle(vehicleId);
      if (vehicle == null) throw Exception('Vehicle not found');

      final refills = await getRefills(vehicleId);

      // Calculate fuel added using the provided fuel price
      double fuelAdded = fuelCost / fuelPrice;

      // Validate mileage
      if (currentMileage <= vehicle.previousMileage) {
        throw Exception(
          'Current mileage ($currentMileage) must be greater than previous mileage (${vehicle.previousMileage})',
        );
      }

      // Calculate distance
      double distance = currentMileage - vehicle.previousMileage;

      // Consume fuel from previous trip
      double avgForCalc = vehicle.currentAvg ?? DEFAULT_AVG_KM_PER_LITER;
      double fuelConsumed = distance / avgForCalc;
      double newFuelRemaining = vehicle.fuelRemaining - fuelConsumed;
      if (newFuelRemaining < 0) newFuelRemaining = 0;

      // Determine if tank is full
      bool isFull =
          isManualFull ||
          (newFuelRemaining + fuelAdded >= vehicle.tankCapacity);
      bool hadFullBefore = refills.any((r) => r.tankFull);

      double newTotalDistance = vehicle.totalDistanceAccumulated + distance;
      double newTotalFuel = vehicle.totalFuelAddedAccumulated + fuelAdded;
      double finalFuelRemaining = newFuelRemaining + fuelAdded;
      double? newFirstAvg = vehicle.firstAvg;
      double? newPreviousAvg = vehicle.previousAvg;
      double? newCurrentAvg = vehicle.currentAvg;

      // Handle full tank
      if (isFull) {
        if (!hadFullBefore) {
          // First full tank - just set baseline
          finalFuelRemaining = vehicle.tankCapacity;
          newTotalDistance = 0;
          newTotalFuel = 0;
        } else {
          // Calculate new average
          if (newTotalFuel > 0) {
            double calculatedAvg = newTotalDistance / newTotalFuel;
            calculatedAvg = double.parse(
              calculatedAvg.toStringAsFixed(AVERAGE_DECIMAL_PLACES),
            );

            newFirstAvg ??= calculatedAvg;
            newPreviousAvg = newCurrentAvg;
            newCurrentAvg = calculatedAvg;
          }

          finalFuelRemaining = vehicle.tankCapacity;
          newTotalDistance = 0;
          newTotalFuel = 0;
        }
      } else {
        // Partial refill
        if (finalFuelRemaining > vehicle.tankCapacity) {
          finalFuelRemaining = vehicle.tankCapacity;
        }
      }

      // Update vehicle in database
      final updatedVehicle = vehicle.copyWith(
        previousMileage: currentMileage,
        fuelRemaining: finalFuelRemaining,
        totalDistanceAccumulated: newTotalDistance,
        totalFuelAddedAccumulated: newTotalFuel,
        firstAvg: newFirstAvg,
        previousAvg: newPreviousAvg,
        currentAvg: newCurrentAvg,
      );

      await updateVehicle(updatedVehicle);

      // Create refill record
      final response = await _supabase.from(refillsTable).insert({
        'vehicle_id': vehicleId,
        'mileage': currentMileage,
        'fuel_added': fuelAdded,
        'tank_full': isFull,
        'fuel_cost': fuelCost,
        'price_per_litre': fuelPrice,
      }).select();

      if (response.isEmpty) throw Exception('Failed to save refill');
      return RefillRecord.fromJson(response.first);
    } catch (e) {
      throw Exception('Error adding refill: $e');
    }
  }

  /// Estimate remaining fuel at given mileage
  Future<double> estimateRemainingFuel(
    String vehicleId,
    double currentMileage,
  ) async {
    try {
      final vehicle = await getVehicle(vehicleId);
      if (vehicle == null) throw Exception('Vehicle not found');

      final refills = await getRefills(vehicleId);
      if (refills.isEmpty) {
        // No refill history - return tank capacity
        return vehicle.tankCapacity;
      }

      // Find the MOST RECENT FULL TANK refill by mileage (highest mileage with tankFull=true)
      RefillRecord? lastFullRefill;
      double maxMileage = -1;

      for (final refill in refills) {
        if (refill.tankFull && refill.mileage <= currentMileage) {
          if (refill.mileage > maxMileage) {
            maxMileage = refill.mileage;
            lastFullRefill = refill;
          }
        }
      }

      if (lastFullRefill == null) {
        // No full tank recorded yet - return stored fuelRemaining
        return vehicle.fuelRemaining;
      }

      // Get all refills AFTER the last full tank (including partial refills)
      final refillsAfterLastFull = refills
          .where((r) => r.mileage > lastFullRefill!.mileage)
          .toList();

      // Start with full tank
      double currentFuel = vehicle.tankCapacity;

      // Subtract fuel consumed from driving
      double distanceSinceFullTank = currentMileage - lastFullRefill.mileage;
      if (distanceSinceFullTank < 0) {
        // Current mileage is before last full refill (shouldn't happen)
        return vehicle.fuelRemaining;
      }

      double avgForCalc = vehicle.currentAvg ?? DEFAULT_AVG_KM_PER_LITER;
      double fuelConsumed = distanceSinceFullTank / avgForCalc;
      currentFuel -= fuelConsumed;

      // Add back any partial refills after the last full tank
      for (final refill in refillsAfterLastFull) {
        if (!refill.tankFull) {
          // This is a partial refill - add the fuel
          currentFuel += refill.fuelAdded;
        }
      }

      // Make sure result is within valid range
      if (currentFuel < 0) currentFuel = 0;
      if (currentFuel > vehicle.tankCapacity) {
        currentFuel = vehicle.tankCapacity;
      }

      return currentFuel;
    } catch (e) {
      throw Exception('Error estimating fuel: $e');
    }
  }

  /// Get fuel statistics for a vehicle
  Future<Map<String, dynamic>> getFuelStatistics(String vehicleId) async {
    try {
      final vehicle = await getVehicle(vehicleId);
      if (vehicle == null) throw Exception('Vehicle not found');

      final refills = await getRefills(vehicleId);

      double totalFuelSpent = refills.fold(0, (sum, r) => sum + r.fuelCost);
      double totalFuelAdded = refills.fold(0, (sum, r) => sum + r.fuelAdded);
      int fullTanks = refills.where((r) => r.tankFull).length;

      return {
        'total_fuel_spent': totalFuelSpent,
        'total_fuel_added': totalFuelAdded,
        'full_tanks': fullTanks,
        'refill_count': refills.length,
        'current_fuel': vehicle.fuelRemaining,
        'average_km_per_liter': vehicle.currentAvg ?? 'N/A',
        'first_average': vehicle.firstAvg ?? 'N/A',
        'previous_average': vehicle.previousAvg ?? 'N/A',
      };
    } catch (e) {
      throw Exception('Error getting statistics: $e');
    }
  }

  /// Delete a vehicle
  Future<void> deleteVehicle(String vehicleId) async {
    try {
      // Delete refills first
      await _supabase.from(refillsTable).delete().eq('vehicle_id', vehicleId);

      // Delete vehicle
      await _supabase.from(vehiclesTable).delete().eq('id', vehicleId);
    } catch (e) {
      throw Exception('Error deleting vehicle: $e');
    }
  }
}
