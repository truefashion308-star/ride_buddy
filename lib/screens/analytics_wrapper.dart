import 'package:flutter/material.dart';
import 'package:ride_buddy/services/fuel_tracker_service.dart' as fts;
import 'package:ride_buddy/screens/fuel_analytics_dashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wrapper page for analytics that handles vehicle selection and navigation
class AnalyticsWrapperPage extends StatefulWidget {
  const AnalyticsWrapperPage({Key? key}) : super(key: key);

  @override
  State<AnalyticsWrapperPage> createState() => _AnalyticsWrapperPageState();
}

class _AnalyticsWrapperPageState extends State<AnalyticsWrapperPage> {
  late fts.FuelTrackerService _fuelService;
  List<fts.Vehicle> _vehicles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAndLoadVehicles();
  }

  Future<void> _initializeAndLoadVehicles() async {
    try {
      _fuelService = fts.FuelTrackerService();
      final userId = Supabase.instance.client.auth.currentUser?.id;

      if (userId != null) {
        final vehicles = await _fuelService.getVehicles();
        setState(() {
          _vehicles = vehicles;
          _isLoading = false;
        });

        // If there are vehicles, navigate to analytics of first vehicle
        if (vehicles.isNotEmpty) {
          final firstVehicle = vehicles.first;
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => FuelAnalyticsDashboard(
                  vehicleId: firstVehicle.id!,
                  vehicleName: firstVehicle.number,
                ),
              ),
            );
          }
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading vehicles: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    if (_vehicles.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analytics')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.directions_car,
                size: 64,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(height: 16),
              const Text(
                'No vehicles added yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add a vehicle to view analytics',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/home'),
                icon: const Icon(Icons.add),
                label: const Text('Add Vehicle'),
              ),
            ],
          ),
        ),
      );
    }

    // This shouldn't happen, but just in case
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
