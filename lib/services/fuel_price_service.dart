import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FuelPriceService {
  static final FuelPriceService _instance = FuelPriceService._internal();

  factory FuelPriceService() {
    return _instance;
  }

  FuelPriceService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  // Sri Lanka government fuel price endpoint (example - adjust based on available API)
  static const String FUEL_PRICE_API =
      'https://api.example.com/fuel-prices'; // Replace with real API

  // Default prices for Sri Lanka (in LKR) - Use these if API is unavailable
  static const Map<String, double> DEFAULT_FUEL_PRICES = {
    'petrol': 410.00,
    'diesel': 430.00,
    'super_petrol': 470.00,
  };

  /// Fetch current fuel prices from API or defaults
  Future<Map<String, double>> fetchFuelPrices() async {
    try {
      // Try to fetch from API
      final response = await http
          .get(Uri.parse(FUEL_PRICE_API))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => http.Response('', 504),
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'petrol': (data['petrol'] as num).toDouble(),
          'diesel': (data['diesel'] as num).toDouble(),
          'super_petrol': (data['super_petrol'] as num).toDouble(),
        };
      }
    } catch (e) {
      print('Error fetching fuel prices from API: $e');
    }

    // Fallback to default prices
    return DEFAULT_FUEL_PRICES;
  }

  /// Update fuel price in user preferences and save to history
  Future<bool> updateFuelPrice({
    required String userId,
    required String fuelType, // 'petrol', 'diesel', 'super_petrol'
    required double price,
    required String source, // 'auto_update' or 'manual'
  }) async {
    try {
      // Update user_preferences
      if (fuelType == 'diesel') {
        await _client.from('user_preferences').upsert({
          'user_id': userId,
          'fuel_price_diesel': price,
          'fuel_price_last_updated': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id');
      } else {
        // petrol and super_petrol both update petrol price
        await _client.from('user_preferences').upsert({
          'user_id': userId,
          'fuel_price_petrol': price,
          'fuel_price_last_updated': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id');
      }

      // Record in price history
      await _client.from('fuel_price_history').insert({
        'fuel_type': fuelType,
        'price': price,
        'source': source,
        'updated_by': userId,
        'recorded_at': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Error updating fuel price: $e');
      return false;
    }
  }

  /// Auto-update fuel prices for all users who have it enabled
  /// This should be called periodically (e.g., on app startup, every 24 hours)
  Future<bool> autoUpdateAllFuelPrices() async {
    try {
      // Fetch current fuel prices
      final prices = await fetchFuelPrices();

      // Get all users who have auto-update enabled
      final response = await _client
          .from('user_preferences')
          .select('user_id')
          .eq('fuel_price_auto_update', true);

      // Update each user
      for (var preference in response) {
        final userId = preference['user_id'];

        // Update both petrol and diesel if available
        if (prices.containsKey('petrol')) {
          await updateFuelPrice(
            userId: userId,
            fuelType: 'petrol',
            price: prices['petrol']!,
            source: 'auto_update',
          );
        }

        if (prices.containsKey('diesel')) {
          await updateFuelPrice(
            userId: userId,
            fuelType: 'diesel',
            price: prices['diesel']!,
            source: 'auto_update',
          );
        }
      }

      return true;
    } catch (e) {
      print('Error auto-updating fuel prices: $e');
      return false;
    }
  }

  /// Get current fuel prices for a user
  Future<Map<String, dynamic>?> getUserFuelPrices(String userId) async {
    try {
      final response = await _client
          .from('user_preferences')
          .select()
          .eq('user_id', userId)
          .single();

      print('✓ User preferences loaded: $response');

      // Handle case where columns might not exist
      final petrolPrice =
          response['fuel_price_petrol'] ?? response['fuel_price'] ?? 300.0;
      final dieselPrice = response['fuel_price_diesel'] ?? 300.0;
      final lastUpdated = response['fuel_price_last_updated'];

      final result = {
        'fuel_price_petrol': petrolPrice,
        'fuel_price_diesel': dieselPrice,
        'fuel_price_last_updated': lastUpdated,
      };

      print('Processed fuel prices: $result');
      return result;
    } catch (e) {
      print('❌ Error fetching user fuel prices: $e');
      print('This might be because:');
      print(
        '1. The columns (fuel_price_petrol, fuel_price_diesel) do not exist in user_preferences table',
      );
      print('2. The user_preferences table does not exist');
      print('3. The user_id does not exist in user_preferences');
      print('Solution: Run the SQL migration in fuel_price_setup.sql');
      return null;
    }
  }

  /// Enable/Disable auto-update for a user
  Future<bool> setAutoUpdate({
    required String userId,
    required bool enabled,
  }) async {
    try {
      await _client.from('user_preferences').upsert({
        'user_id': userId,
        'fuel_price_auto_update': enabled,
      }, onConflict: 'user_id');
      return true;
    } catch (e) {
      print('Error setting auto-update: $e');
      return false;
    }
  }

  /// Get fuel price history for a user
  Future<List<Map<String, dynamic>>> getFuelPriceHistory({
    required String fuelType,
    int limit = 30,
  }) async {
    try {
      final response = await _client
          .from('fuel_price_history')
          .select()
          .eq('fuel_type', fuelType)
          .order('recorded_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching fuel price history: $e');
      return [];
    }
  }

  /// Check if prices need updating (haven't been updated in last 24 hours)
  bool shouldUpdatePrices(DateTime? lastUpdated) {
    if (lastUpdated == null) return true;
    final now = DateTime.now();
    final difference = now.difference(lastUpdated);
    return difference.inHours >= 24;
  }
}
