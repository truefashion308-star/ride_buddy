import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'l10n/app_localizations.dart';
import 'package:ride_buddy/services/fuel_tracker_service.dart' as fts;
import 'package:ride_buddy/services/advanced_fuel_tracker_service.dart' as afts;
import 'package:ride_buddy/services/fuel_price_service.dart';
import 'package:ride_buddy/services/supabase_service.dart';
import 'package:ride_buddy/screens/fuel_analytics_dashboard.dart';
import 'package:ride_buddy/screens/fuel_notifications_panel.dart';

// Import Vehicle and RefillRecord from service
typedef Vehicle = fts.Vehicle;
typedef RefillRecord = fts.RefillRecord;

class FuelEntry {
  final String type;
  final String date;
  final String amount;

  FuelEntry({required this.type, required this.date, required this.amount});
}

class ChatMessage {
  final String text;
  final bool fromUser;

  ChatMessage(this.text, {this.fromUser = true});
}

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({Key? key, this.userName = 'User'}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<Vehicle> vehicles = [];
  Vehicle? selectedVehicle;
  List<RefillRecord> refills = [];
  List<ChatMessage> chatLog = [];

  late fts.FuelTrackerService fuelService;
  late afts.AdvancedFuelTrackerService advancedFuelService;

  final TextEditingController _mileageController = TextEditingController();
  final TextEditingController _fuelCostController = TextEditingController();

  // fuel capacity calculation state
  bool tankFull = false;
  double currentFuelPrice = 300.0; // Store current fuel price

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    fuelService = fts.FuelTrackerService();
    advancedFuelService = afts.AdvancedFuelTrackerService();
    loadVehicles();
    loadFuelPrice(); // Load initial fuel price
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh fuel price when returning to app
      loadFuelPrice();
    }
  }

  Future<void> loadFuelPrice() async {
    try {
      final supabaseService = SupabaseService();
      final userId = supabaseService.getCurrentUserId();
      print('LoadFuelPrice - UserId: $userId');

      if (userId != null) {
        final fuelPriceService = FuelPriceService();
        final prices = await fuelPriceService.getUserFuelPrices(userId);
        print('Loaded prices from database: $prices');

        if (prices != null && prices.isNotEmpty) {
          final petrolPrice = prices['fuel_price_petrol'];
          print(
            'Petrol price from DB: $petrolPrice (type: ${petrolPrice.runtimeType})',
          );

          double priceValue = 300.0;
          if (petrolPrice != null) {
            if (petrolPrice is double) {
              priceValue = petrolPrice;
            } else if (petrolPrice is int) {
              priceValue = petrolPrice.toDouble();
            } else if (petrolPrice is String) {
              priceValue = double.tryParse(petrolPrice) ?? 300.0;
            }
          }

          if (mounted) {
            setState(() {
              currentFuelPrice = priceValue;
            });
          }
          print('✓ Fuel price updated to: $currentFuelPrice LKR');
        } else {
          print('⚠ No prices returned from database');
          if (mounted) {
            setState(() {
              currentFuelPrice = 300.0;
            });
          }
        }
      } else {
        print('⚠ No user ID found');
      }
    } catch (e) {
      print('❌ Error loading fuel price: $e');
      if (mounted) {
        setState(() {
          currentFuelPrice = 300.0;
        });
      }
    }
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
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading vehicles: $e')));
      }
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle added successfully')),
        );
      }

      await loadRefills();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding vehicle: $e')));
      }
    }
  }

  Future<void> saveRefill() async {
    if (selectedVehicle?.id == null) return;

    final mileageText = _mileageController.text;
    final costText = _fuelCostController.text;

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid input values")));
      return;
    }

    try {
      // Use the stored fuel price (loaded when screen resumes)
      print(
        'Saving refill with fuel price: $currentFuelPrice LKR, cost: $cost, liters: ${cost / currentFuelPrice}',
      );

      await fuelService.addRefill(
        vehicleId: selectedVehicle!.id!,
        currentMileage: mileage,
        fuelCost: cost,
        isManualFull: tankFull,
        fuelPrice: currentFuelPrice,
      );

      _mileageController.clear();
      _fuelCostController.clear();
      setState(() {
        tankFull = false;
      });

      // Reload vehicles to get updated currentAvg and previousAvg
      final updatedVehicles = await fuelService.getVehicles();
      setState(() {
        vehicles = updatedVehicles;
        // Update selectedVehicle with the latest data
        if (selectedVehicle != null) {
          selectedVehicle = vehicles.firstWhere(
            (v) => v.id == selectedVehicle!.id,
            orElse: () =>
                vehicles.isNotEmpty ? vehicles.first : selectedVehicle!,
          );
        }
      });

      await loadRefills();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Refill record saved!")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving refill: $e')));
      }
    }
  }

  void _showFuelPriceUpdateDialog() {
    final priceController = TextEditingController(
      text: currentFuelPrice.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.local_gas_station,
                color: Colors.green.shade700,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'Update Fuel Price',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.green.shade700, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Current price: Rs. ${currentFuelPrice.toStringAsFixed(2)}/L',
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'New Price (LKR)',
                hintText: 'Enter petrol price per liter',
                prefixIcon: Icon(
                  Icons.attach_money,
                  color: Colors.green.shade600,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.green.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.green.shade600,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.green.shade50,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border.all(color: Colors.blue.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.blue.shade600, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This will be used to calculate fuel in refills',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              priceController.dispose();
              Navigator.pop(context);
            },
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final newPrice = double.tryParse(priceController.text);

              if (newPrice == null || newPrice <= 0) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid price'),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
                return;
              }

              try {
                final supabaseService = SupabaseService();
                final userId = supabaseService.getCurrentUserId();

                if (userId != null) {
                  final fuelPriceService = FuelPriceService();
                  await fuelPriceService.updateFuelPrice(
                    userId: userId,
                    fuelType: 'petrol',
                    price: newPrice,
                    source: 'manual',
                  );
                }

                // Close dialog first
                if (context.mounted) {
                  Navigator.pop(context);
                  priceController.dispose();
                }

                // Then update local state
                if (mounted) {
                  setState(() {
                    currentFuelPrice = newPrice;
                  });

                  // Show success message
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Price updated to Rs. ${newPrice.toStringAsFixed(2)}/L',
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 3),
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.all(16),
                      ),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  priceController.dispose();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(child: Text('Error: $e')),
                        ],
                      ),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 3),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.check, size: 18),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            label: const Text(
              'Update',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    ).then((_) {
      priceController.dispose();
    });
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

  void _showSelectVehicleDialog() {
    Vehicle? tempSelectedVehicle = selectedVehicle;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.directions_car,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(AppLocalizations.of(context)!.selectVehicle),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (vehicles.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_car,
                              size: 48,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No vehicles added yet',
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: vehicles.length,
                          separatorBuilder: (context, index) => const Divider(),
                          itemBuilder: (context, index) {
                            final v = vehicles[index];
                            final isSelected = tempSelectedVehicle?.id == v.id;
                            return Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  Icons.directions_car,
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.secondary,
                                ),
                                title: Text(
                                  v.number,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  '${v.model} • ${v.fuelType}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                trailing: isSelected
                                    ? Icon(
                                        Icons.check_circle,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        size: 24,
                                      )
                                    : null,
                                onTap: () {
                                  setStateDialog(() {
                                    tempSelectedVehicle = v;
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    if (vehicles.isNotEmpty) const SizedBox(height: 12),
                    // Delete button - shown only when a vehicle is selected
                    if (tempSelectedVehicle != null)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showDeleteVehicleConfirmation(
                              tempSelectedVehicle!,
                            );
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Delete Selected Vehicle'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade50,
                            foregroundColor: Colors.red.shade700,
                            side: BorderSide(color: Colors.red.shade200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddVehicleDialog();
                  },
                  icon: const Icon(Icons.add),
                  label: Text(AppLocalizations.of(context)!.addVehicle),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                ElevatedButton.icon(
                  onPressed: tempSelectedVehicle == null
                      ? null
                      : () {
                          setState(() {
                            selectedVehicle = tempSelectedVehicle;
                          });
                          loadRefills();
                          Navigator.pop(context);
                        },
                  icon: const Icon(Icons.check),
                  label: const Text('Select'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showDeleteVehicleConfirmation(Vehicle vehicle) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: Icon(
            Icons.warning_rounded,
            color: Colors.red.shade600,
            size: 48,
          ),
          title: const Text('Delete Vehicle?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Are you sure you want to delete ${vehicle.number}?',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  'This action cannot be undone. All refill records for this vehicle will also be deleted.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await fuelService.deleteVehicle(vehicle.id!);

                  setState(() {
                    vehicles.removeWhere((v) => v.id == vehicle.id);
                    if (selectedVehicle?.id == vehicle.id) {
                      selectedVehicle = vehicles.isNotEmpty
                          ? vehicles.first
                          : null;
                    }
                  });

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${vehicle.number} deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    loadRefills();
                  }
                } catch (e) {
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error deleting vehicle: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.delete),
              label: const Text('Delete'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddVehicleDialog() {
    final numberCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final tankCtrl = TextEditingController();
    final mileageCtrl = TextEditingController();
    final ownerCtrl = TextEditingController();
    final mobileCtrl = TextEditingController();
    String fuelType = 'Petrol';
    bool otpSent = false;
    List<TextEditingController> otpCtrls = List.generate(
      6,
      (_) => TextEditingController(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.addNewVehicle),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: numberCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Vehicle Number',
                      ),
                    ),
                    TextField(
                      controller: modelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Model Type',
                      ),
                    ),
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text(AppLocalizations.of(context)!.petrol),
                          selected: fuelType == 'Petrol',
                          onSelected: (_) =>
                              setStateDialog(() => fuelType = 'Petrol'),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(AppLocalizations.of(context)!.diesel),
                          selected: fuelType == 'Diesel',
                          onSelected: (_) =>
                              setStateDialog(() => fuelType = 'Diesel'),
                        ),
                      ],
                    ),
                    TextField(
                      controller: tankCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tank Capacity',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    TextField(
                      controller: mileageCtrl,
                      decoration: const InputDecoration(labelText: 'Millage'),
                    ),
                    TextField(
                      controller: ownerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Owner Name',
                      ),
                    ),
                    TextField(
                      controller: mobileCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mobile Number',
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    if (!otpSent)
                      ElevatedButton(
                        onPressed: () {
                          setStateDialog(() {
                            otpSent = true;
                          });
                        },
                        child: Text(
                          AppLocalizations.of(context)!.sendVerificationCode,
                        ),
                      ),
                    if (otpSent) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: otpCtrls
                            .map(
                              (c) => SizedBox(
                                width: 30,
                                child: TextField(
                                  controller: c,
                                  maxLength: 1,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          AppLocalizations.of(context)!.dontReceiveCode,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context)!.cancel),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final tankCapacity = double.tryParse(tankCtrl.text) ?? 30.0;

                    await addNewVehicle(
                      number: numberCtrl.text,
                      model: modelCtrl.text,
                      fuelType: fuelType,
                      tankCapacity: tankCapacity,
                      owner: ownerCtrl.text,
                      mobile: mobileCtrl.text,
                    );

                    if (mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.save),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showChatBot() {
    final inputCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.rideBuddy),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: chatLog
                            .map(
                              (msg) => Align(
                                alignment: msg.fromUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: msg.fromUser
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.primaryContainer
                                        : Theme.of(
                                            context,
                                          ).colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(msg.text),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: inputCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Type your message.....',
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: () {
                            final text = inputCtrl.text.trim();
                            if (text.isEmpty) return;
                            setStateDialog(() {
                              chatLog.add(ChatMessage(text, fromUser: true));
                              chatLog.add(
                                ChatMessage('You said: $text', fromUser: false),
                              );
                            });
                            inputCtrl.clear();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFuelEstimationDialog() {
    final mileageText = _mileageController.text.trim();
    if (mileageText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter current mileage first")),
      );
      return;
    }

    final currentMileage = double.tryParse(mileageText);
    if (currentMileage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Invalid mileage value")));
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return FutureBuilder<double>(
          future: selectedVehicle != null
              ? fuelService.estimateRemainingFuel(
                  selectedVehicle!.id!,
                  currentMileage,
                )
              : Future.value(0),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return AlertDialog(
                title: const Text('Checking Fuel Level...'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    const Text('Calculating estimated fuel...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return AlertDialog(
                title: const Text('Error'),
                content: Text('Error: ${snapshot.error}'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              );
            }

            final estimatedFuel = snapshot.data ?? 0;
            final tankCapacity = selectedVehicle?.tankCapacity ?? 50;
            final fuelPercentage = (estimatedFuel / tankCapacity * 100).clamp(
              0,
              100,
            );
            final isLowFuel = fuelPercentage < 30;
            final isCritical = fuelPercentage < 10;

            // Determine color based on fuel level
            Color fuelColor;
            Color backgroundColor;
            if (isCritical) {
              fuelColor = Colors.red;
              backgroundColor = Colors.red.withValues(alpha: 0.1);
            } else if (isLowFuel) {
              fuelColor = Colors.orange;
              backgroundColor = Colors.orange.withValues(alpha: 0.1);
            } else {
              fuelColor = Colors.green;
              backgroundColor = Colors.green.withValues(alpha: 0.1);
            }

            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_gas_station,
                            color: fuelColor,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Estimated Fuel Level',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Fuel gauge visualization
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                // Outer circle
                                Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: fuelColor.withValues(alpha: 0.3),
                                      width: 8,
                                    ),
                                  ),
                                ),
                                // Inner colored circle (animated)
                                TweenAnimationBuilder<double>(
                                  tween: Tween(
                                    begin: 0,
                                    end: fuelPercentage / 100,
                                  ),
                                  duration: const Duration(milliseconds: 800),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, value, child) {
                                    return Container(
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            fuelColor.withValues(alpha: 0.8),
                                            fuelColor.withValues(alpha: 0.4),
                                          ],
                                        ),
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Pie chart effect using ClipRRect
                                          ClipOval(
                                            child: Container(
                                              color: fuelColor.withValues(
                                                alpha: 0.2,
                                              ),
                                              child: SizedBox(
                                                width: 140,
                                                height: 140,
                                              ),
                                            ),
                                          ),
                                          // Animated fill
                                          CustomPaint(
                                            painter: FuelGaugePainter(
                                              value: value,
                                              color: fuelColor,
                                            ),
                                            size: const Size(140, 140),
                                          ),
                                          // Center text
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                '${estimatedFuel.toStringAsFixed(1)}L',
                                                style: TextStyle(
                                                  fontSize: 28,
                                                  fontWeight: FontWeight.bold,
                                                  color: fuelColor,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${fuelPercentage.toStringAsFixed(0)}%',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: fuelColor.withValues(
                                                    alpha: 0.8,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Details
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            _buildDetailRow(
                              'Current Mileage',
                              '${currentMileage.toStringAsFixed(0)} km',
                              Icons.speed,
                            ),
                            const Divider(height: 12),
                            _buildDetailRow(
                              'Previous Mileage',
                              '${(selectedVehicle?.previousMileage ?? 0).toStringAsFixed(0)} km',
                              Icons.history,
                            ),
                            const Divider(height: 12),
                            _buildDetailRow(
                              'Distance Since Last Refill',
                              '${(currentMileage - (selectedVehicle?.previousMileage ?? 0)).toStringAsFixed(1)} km',
                              Icons.route,
                            ),
                            const Divider(height: 12),
                            _buildDetailRow(
                              'Tank Capacity',
                              '${tankCapacity.toStringAsFixed(1)}L',
                              Icons.water_drop,
                            ),
                            const Divider(height: 12),
                            _buildDetailRow(
                              'Current Average',
                              '${(selectedVehicle?.currentAvg ?? 0).toStringAsFixed(1)} km/L',
                              Icons.trending_up,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Status message
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: fuelColor, width: 1),
                        ),
                        child: Text(
                          isCritical
                              ? '⚠️ Critical fuel level! Refill immediately'
                              : isLowFuel
                              ? '⚠️ Fuel running low. Consider refilling soon'
                              : '✓ Fuel level is good',
                          style: TextStyle(
                            color: fuelColor,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                        label: const Text('Close'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  String get _displayName {
    // prefer first name from full name field if available
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final full = user.userMetadata?['full_name'] as String?;
      if (full != null && full.isNotEmpty) {
        return full.split(' ').first;
      }
      final email = user.email;
      if (email != null && email.contains('@')) {
        return email.split('@').first.split('.').first;
      }
    }
    // fallback to provided widget parameter
    return widget.userName.split(' ').first;
  }

  String? get _profilePhotoUrl {
    // Get profile picture from Google Sign-In metadata
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      return user.userMetadata?['picture'] as String?;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 60,
        title: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Photo and Name
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/profile'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Profile Avatar
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: _profilePhotoUrl != null
                            ? NetworkImage(_profilePhotoUrl!)
                            : null,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        child: _profilePhotoUrl == null
                            ? Text(
                                _displayName.isNotEmpty
                                    ? _displayName[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      // Name
                      Text(
                        _displayName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: _showSelectVehicleDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Current Vehicle : ${selectedVehicle?.number ?? ''}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () {
                    if (selectedVehicle != null) {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) => FuelNotificationsPanel(
                          vehicleId: selectedVehicle!.id!,
                          onRefresh: loadRefills,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: selectedVehicle == null
            ? Center(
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
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Tap to add your first vehicle'),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showSelectVehicleDialog(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Vehicle'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Vehicle info card
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedVehicle?.number ?? 'Unknown',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              selectedVehicle?.model ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Tank Capacity',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      '${selectedVehicle?.tankCapacity ?? 0}L',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Fuel Type',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    Text(
                                      selectedVehicle?.fuelType ?? 'N/A',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Fuel Averages
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Current Average
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Current Avg',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${(selectedVehicle?.currentAvg ?? 0).toStringAsFixed(1)} km/L',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Comparison indicator
                                  if (selectedVehicle != null &&
                                      selectedVehicle!.previousAvg != null &&
                                      selectedVehicle!.previousAvg! > 0)
                                    Column(
                                      children: [
                                        Icon(
                                          ((selectedVehicle!.currentAvg ?? 0) >=
                                                  selectedVehicle!.previousAvg!)
                                              ? Icons.trending_up
                                              : Icons.trending_down,
                                          color:
                                              ((selectedVehicle!.currentAvg ??
                                                      0) >=
                                                  selectedVehicle!.previousAvg!)
                                              ? Colors.green
                                              : Colors.red,
                                          size: 28,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          (((selectedVehicle!.currentAvg ?? 0) -
                                                      selectedVehicle!
                                                          .previousAvg!) /
                                                  selectedVehicle!
                                                      .previousAvg! *
                                                  100)
                                              .toStringAsFixed(1),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                ((selectedVehicle!.currentAvg ??
                                                        0) >=
                                                    selectedVehicle!
                                                        .previousAvg!)
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                        const Text(
                                          '%',
                                          style: TextStyle(fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  // Past Average
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text(
                                        'Past Avg',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${(selectedVehicle?.previousAvg ?? 0).toStringAsFixed(1)} km/L',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.secondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // carbon message
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.eco,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'You saved 20% in carbon emissions this week with eco-friendly driving. Every little bit helps.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Quick refill entry section
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.local_gas_station,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Log Refill',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _mileageController,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      labelText: 'Current Mileage (km)',
                                      prefixIcon: const Icon(Icons.speed),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  height: 56,
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _showFuelEstimationDialog(),
                                    icon: const Icon(Icons.local_gas_station),
                                    label: const Text('Check'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer,
                                      foregroundColor: Theme.of(
                                        context,
                                      ).colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _fuelCostController,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Theme.of(
                                  context,
                                ).colorScheme.surface,
                                labelText: 'Fuel Cost',
                                prefixIcon: const Icon(Icons.attach_money),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 12),
                            // Display current fuel price - Modern Design
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.green.withValues(alpha: 0.15),
                                    Colors.green.withValues(alpha: 0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.green.withValues(alpha: 0.4),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withValues(alpha: 0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.local_gas_station,
                                                  color: Colors.green.shade600,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 6),
                                                const Text(
                                                  'Fuel Price',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.grey,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'Rs. $currentFuelPrice/L',
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 40,
                                            height: 40,
                                            child: Material(
                                              color: Colors.green.withValues(
                                                alpha: 0.2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: InkWell(
                                                onTap:
                                                    _showFuelPriceUpdateDialog,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Icon(
                                                  Icons.edit,
                                                  color: Colors.green.shade600,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          SizedBox(
                                            width: 40,
                                            height: 40,
                                            child: Material(
                                              color: Colors.blue.withValues(
                                                alpha: 0.2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: InkWell(
                                                onTap: () {
                                                  loadFuelPrice();
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        '✓ Fuel price refreshed!',
                                                      ),
                                                      duration: Duration(
                                                        seconds: 2,
                                                      ),
                                                      backgroundColor:
                                                          Colors.blue,
                                                    ),
                                                  );
                                                },
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: Icon(
                                                  Icons.sync,
                                                  color: Colors.blue.shade600,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withValues(
                                        alpha: 0.15,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.info,
                                          size: 14,
                                          color: Colors.amber.shade700,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            'Used to calculate liters in refill logs',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.amber.shade700,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            CheckboxListTile(
                              title: const Text('Fill Full Tank'),
                              value: tankFull,
                              onChanged: (val) {
                                setState(() {
                                  tankFull = val ?? false;
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => saveRefill(),
                                icon: const Icon(Icons.save),
                                label: const Text('Save Refill'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F9D58),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Recent refills section
                    if (refills.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recent Refills',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          FuelAnalyticsDashboard(
                                            vehicleId: selectedVehicle!.id!,
                                            vehicleName:
                                                selectedVehicle!.number,
                                          ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.arrow_forward),
                                label: const Text('See All'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...refills.map(
                            (e) => Card(
                              child: ListTile(
                                leading: const Icon(Icons.local_gas_station),
                                title: Text(
                                  '${e.fuelAdded}L @ ${e.mileage}km',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  e.createdAt.toString().split('.').first,
                                ),
                                trailing: Text(
                                  '₹${e.fuelCost}',
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.local_gas_station,
                                size: 48,
                                color: Theme.of(
                                  context,
                                ).colorScheme.secondary.withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No refills logged yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Add your first refill above',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6A1B9A),
        onPressed: _showChatBot,
        child: const Icon(Icons.smart_toy),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/home'),
            child: _buildNavItem(Icons.home, true),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/petrol-station'),
            child: _buildNavItem(Icons.location_on, false),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/media'),
            child: _buildNavItem(Icons.videocam, false),
          ),
          GestureDetector(
            onTap: () {
              if (selectedVehicle != null) {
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
            child: _buildNavItem(Icons.bar_chart, false),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/profile'),
            child: _buildNavItem(Icons.person, false),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: isActive
            ? Theme.of(context).colorScheme.onPrimary
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Custom painter for animated fuel gauge
class FuelGaugePainter extends CustomPainter {
  final double value; // 0 to 1
  final Color color;

  FuelGaugePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw the filled portion based on the animated value
    if (value > 0) {
      // Create a pie slice from bottom going up based on value
      final startAngle = -3.14159; // Start from bottom
      final sweepAngle = 2 * 3.14159 * value; // Animated sweep

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 5),
        startAngle,
        sweepAngle,
        true,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(FuelGaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}
