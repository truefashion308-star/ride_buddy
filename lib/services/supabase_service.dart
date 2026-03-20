import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  // ===== USER PROFILE OPERATIONS =====
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  Future<bool> updateUserProfile({
    required String userId,
    required String name,
    required String phoneNumber,
    required String dateOfBirth,
    required String email,
    required String gender,
  }) async {
    try {
      await _client
          .from('profiles')
          .update({
            'name': name,
            'phone_number': phoneNumber,
            'date_of_birth': dateOfBirth,
            'gender': gender,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // ===== USER PREFERENCES =====
  Future<bool> updateUserPreferences({
    required String userId,
    required String language,
    required bool notificationsEnabled,
    required bool darkModeEnabled,
    required String fuelPrice,
  }) async {
    try {
      await _client.from('user_preferences').upsert({
        'user_id': userId,
        'language': language,
        'notifications_enabled': notificationsEnabled,
        'dark_mode': darkModeEnabled,
        'fuel_price': fuelPrice,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id');
      return true;
    } catch (e) {
      print('Error updating preferences: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getUserPreferences(String userId) async {
    try {
      final response = await _client
          .from('user_preferences')
          .select()
          .eq('user_id', userId)
          .single();
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching preferences: $e');
      return null;
    }
  }

  // ===== FUEL PURCHASES & STATS =====
  Future<bool> addFuelPurchase({
    required String userId,
    required String vehicle,
    required String fuelType,
    required String amount,
    required DateTime purchaseDate,
  }) async {
    try {
      await _client.from('fuel_purchases').insert({
        'user_id': userId,
        'vehicle': vehicle,
        'fuel_type': fuelType,
        'amount': amount,
        'purchase_date': purchaseDate.toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error adding fuel purchase: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getFuelPurchases(String userId) async {
    try {
      final response = await _client
          .from('fuel_purchases')
          .select()
          .eq('user_id', userId)
          .order('purchase_date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching fuel purchases: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getFuelStats(String userId) async {
    try {
      final response = await _client
          .from('fuel_purchases')
          .select('amount')
          .eq('user_id', userId);

      if (response.isEmpty) return null;

      final amounts = response
          .map((e) => double.tryParse(e['amount'].toString()) ?? 0.0)
          .toList();
      final total = amounts.fold<double>(0.0, (sum, val) => sum + val);
      final average = total / amounts.length;

      return {'total': total, 'average': average, 'count': amounts.length};
    } catch (e) {
      print('Error fetching fuel stats: $e');
      return null;
    }
  }

  // ===== MEDIA UPLOADS =====
  Future<bool> addMediaPost({
    required String userId,
    required String type, // 'photo', 'video', 'post'
    required String title,
    required String description,
    required String? mediaUrl,
  }) async {
    try {
      await _client.from('media_posts').insert({
        'user_id': userId,
        'type': type,
        'title': title,
        'description': description,
        'media_url': mediaUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error adding media post: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getUserMediaPosts(String userId) async {
    try {
      final response = await _client
          .from('media_posts')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching media posts: $e');
      return [];
    }
  }

  // ===== FEEDBACK =====
  Future<bool> submitFeedback({
    required String userId,
    required String title,
    required String description,
  }) async {
    try {
      await _client.from('feedback').insert({
        'user_id': userId,
        'title': title,
        'description': description,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error submitting feedback: $e');
      return false;
    }
  }

  // ===== REMINDERS =====
  Future<bool> addReminder({
    required String userId,
    required String taskName,
    required String phoneNumber,
    required String description,
    required DateTime expireDate,
    required String? email,
  }) async {
    try {
      await _client.from('reminders').insert({
        'user_id': userId,
        'task_name': taskName,
        'phone_number': phoneNumber,
        'description': description,
        'expire_date': expireDate.toIso8601String(),
        'email': email,
        'completed': false,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error adding reminder: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getReminders(String userId) async {
    try {
      final response = await _client
          .from('reminders')
          .select()
          .eq('user_id', userId)
          .order('expire_date', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching reminders: $e');
      return [];
    }
  }

  Future<bool> updateReminderStatus(String reminderId, bool completed) async {
    try {
      await _client
          .from('reminders')
          .update({'completed': completed})
          .eq('id', reminderId);
      return true;
    } catch (e) {
      print('Error updating reminder: $e');
      return false;
    }
  }

  // ===== SERVICE DATA =====
  Future<bool> addServiceRecord({
    required String userId,
    required String vehicleModel,
    required String licensePlate,
    required String currentMileage,
    required String lastServiceDate,
    required String nextServiceDate,
    required String notes,
  }) async {
    try {
      await _client.from('service_records').insert({
        'user_id': userId,
        'vehicle_model': vehicleModel,
        'license_plate': licensePlate,
        'current_mileage': currentMileage,
        'last_service_date': lastServiceDate,
        'next_service_date': nextServiceDate,
        'notes': notes,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error adding service record: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getServiceRecords(String userId) async {
    try {
      final response = await _client
          .from('service_records')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching service records: $e');
      return [];
    }
  }

  // ===== TRIP HISTORY =====
  Future<bool> addTripRecord({
    required String userId,
    required String tripType, // 'on_way', 'return'
    required String fromLocation,
    required String toLocation,
    required String cost,
    required String consumption,
    required String duration,
  }) async {
    try {
      await _client.from('trip_records').insert({
        'user_id': userId,
        'trip_type': tripType,
        'from_location': fromLocation,
        'to_location': toLocation,
        'cost': cost,
        'consumption': consumption,
        'duration': duration,
        'created_at': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error adding trip record: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getTripHistory(String userId) async {
    try {
      final response = await _client
          .from('trip_records')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching trip history: $e');
      return [];
    }
  }

  // ===== GET CURRENT USER =====
  String? getCurrentUserId() {
    return _client.auth.currentUser?.id;
  }

  Future<bool> isUserLoggedIn() async {
    return _client.auth.currentUser != null;
  }

  // ===== EMERGENCY CONTACTS =====
  // Ensure user profile exists (create if it doesn't)
  Future<bool> ensureUserProfileExists(String userId) async {
    try {
      // Check if profile exists
      final existingProfile = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (existingProfile != null) {
        print('✅ User profile already exists');
        return true;
      }

      // Profile doesn't exist, create one
      print('📝 Creating user profile for $userId');

      final currentUser = _client.auth.currentUser;
      await _client.from('profiles').insert({
        'id': userId,
        'name': currentUser?.userMetadata?['name'] ?? 'User',
        'email': currentUser?.email ?? '',
        'phone_number': '',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      print('✅ User profile created successfully');
      return true;
    } catch (e) {
      print('⚠️ Warning: Could not ensure profile exists: $e');
      // Don't fail completely, try to add the contact anyway
      return false;
    }
  }

  Future<bool> addEmergencyContact({
    required String? userId,
    required String contactName,
    required String phoneNumber,
    required String iconType,
    required bool isDefault,
  }) async {
    try {
      if (userId == null) {
        print(
          '❌ ERROR: User ID is null. User must be logged in to add contacts.',
        );
        return false;
      }

      print('📝 Attempting to add emergency contact...');
      print('  User ID: $userId');
      print('  Contact: $contactName');
      print('  Phone: $phoneNumber');
      print('  Icon Type: $iconType');
      print('  Is Default: $isDefault');

      // Ensure user profile exists before adding contact
      await ensureUserProfileExists(userId);

      final response = await _client.from('emergency_contacts').insert({
        'user_id': userId,
        'contact_name': contactName,
        'phone_number': phoneNumber,
        'icon_type': iconType,
        'is_default': isDefault,
        'is_pinned': false,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).select();

      print('✅ Emergency contact added successfully!');
      print('Response: $response');
      return true;
    } catch (e) {
      print('❌ ERROR adding emergency contact: $e');
      print('Error type: ${e.runtimeType}');
      print('Error message: ${e.toString()}');

      if (e.toString().contains('23503')) {
        print('🗂️ FOREIGN KEY ERROR: User profile does not exist');
        print('   Solution: Profile should have been created during signup');
      } else if (e.toString().contains('1113')) {
        print(
          '🔒 RLS POLICY ERROR: The policy is blocking this insert operation',
        );
      } else if (e.toString().contains(
        'new row violates row-level security policy',
      )) {
        print(
          '🔒 RLS POLICY ERROR: Check the WITH CHECK constraint in your policy',
        );
      } else if (e.toString().contains('permission denied')) {
        print('🔒 PERMISSION ERROR: Check if policies are enabled and correct');
      }

      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getEmergencyContacts(
    String? userId,
  ) async {
    try {
      // Get default contacts + user's custom contacts
      final defaultContacts = await _client
          .from('emergency_contacts')
          .select()
          .eq('is_default', true)
          .order('contact_name', ascending: true);

      final customContacts = userId != null
          ? await _client
                .from('emergency_contacts')
                .select()
                .eq('user_id', userId)
                .eq('is_default', false)
                .order('is_pinned', ascending: false)
                .order('created_at', ascending: false)
          : [];

      final allContacts = <Map<String, dynamic>>[];
      allContacts.addAll(List<Map<String, dynamic>>.from(defaultContacts));
      allContacts.addAll(List<Map<String, dynamic>>.from(customContacts));

      return allContacts;
    } catch (e) {
      print('Error fetching emergency contacts: $e');
      return [];
    }
  }

  Future<bool> updateEmergencyContact({
    required String contactId,
    required String contactName,
    required String phoneNumber,
  }) async {
    try {
      await _client
          .from('emergency_contacts')
          .update({
            'contact_name': contactName,
            'phone_number': phoneNumber,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', contactId);
      return true;
    } catch (e) {
      print('Error updating emergency contact: $e');
      return false;
    }
  }

  Future<bool> deleteEmergencyContact(String contactId) async {
    try {
      await _client.from('emergency_contacts').delete().eq('id', contactId);
      return true;
    } catch (e) {
      print('Error deleting emergency contact: $e');
      return false;
    }
  }

  Future<bool> togglePinEmergencyContact(
    String contactId,
    bool isPinned,
  ) async {
    try {
      await _client
          .from('emergency_contacts')
          .update({'is_pinned': isPinned})
          .eq('id', contactId);
      return true;
    } catch (e) {
      print('Error toggling pin status: $e');
      return false;
    }
  }
}
