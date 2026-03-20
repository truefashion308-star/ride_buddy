import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../services/fuel_price_service.dart';

class FuelPricePage extends StatefulWidget {
  const FuelPricePage({Key? key}) : super(key: key);

  @override
  State<FuelPricePage> createState() => _FuelPricePageState();
}

class _FuelPricePageState extends State<FuelPricePage> {
  late TextEditingController _petrolPriceController;
  late TextEditingController _dieselPriceController;
  bool _isSaving = false;
  bool _isRefreshing = false;
  bool _autoUpdateEnabled = true;

  final SupabaseService _supabaseService = SupabaseService();
  final FuelPriceService _fuelPriceService = FuelPriceService();

  double? _currentPetrolPrice;
  double? _currentDieselPrice;
  DateTime? _lastUpdatedTime;

  @override
  void initState() {
    super.initState();
    _petrolPriceController = TextEditingController();
    _dieselPriceController = TextEditingController();
    _loadFuelPrices();
  }

  @override
  void dispose() {
    _petrolPriceController.dispose();
    _dieselPriceController.dispose();
    super.dispose();
  }

  Future<void> _loadFuelPrices() async {
    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId != null) {
        final prices = await _fuelPriceService.getUserFuelPrices(userId);
        if (prices != null) {
          setState(() {
            _currentPetrolPrice = prices['fuel_price_petrol'] as double?;
            _currentDieselPrice = prices['fuel_price_diesel'] as double?;
            _lastUpdatedTime = prices['fuel_price_last_updated'] != null
                ? DateTime.parse(prices['fuel_price_last_updated'] as String)
                : null;

            if (_currentPetrolPrice != null) {
              _petrolPriceController.text = _currentPetrolPrice.toString();
            }
            if (_currentDieselPrice != null) {
              _dieselPriceController.text = _currentDieselPrice.toString();
            }
          });
        }
      }
    } catch (e) {
      print('Error loading fuel prices: $e');
    }
  }

  Future<void> _refreshPricesFromAPI() async {
    setState(() => _isRefreshing = true);
    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId != null) {
        final prices = await _fuelPriceService.fetchFuelPrices();

        // Update petrol
        await _fuelPriceService.updateFuelPrice(
          userId: userId,
          fuelType: 'petrol',
          price: prices['petrol'] ?? 0,
          source: 'auto_update',
        );

        // Update diesel
        await _fuelPriceService.updateFuelPrice(
          userId: userId,
          fuelType: 'diesel',
          price: prices['diesel'] ?? 0,
          source: 'auto_update',
        );

        // Reload prices to show updated values
        await _loadFuelPrices();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Fuel prices updated from latest data'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error refreshing prices: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  String _formatLastUpdated() {
    if (_lastUpdatedTime == null) return 'Never';
    final now = DateTime.now();
    final difference = now.difference(_lastUpdatedTime!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  Future<void> _saveManualPrices() async {
    setState(() => _isSaving = true);
    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        throw Exception('User not found');
      }

      if (_petrolPriceController.text.isEmpty ||
          _dieselPriceController.text.isEmpty) {
        throw Exception('Please enter both petrol and diesel prices');
      }

      final petrolPrice = double.tryParse(_petrolPriceController.text);
      final dieselPrice = double.tryParse(_dieselPriceController.text);

      if (petrolPrice == null || dieselPrice == null) {
        throw Exception('Invalid price values');
      }

      // Update petrol
      await _fuelPriceService.updateFuelPrice(
        userId: userId,
        fuelType: 'petrol',
        price: petrolPrice,
        source: 'manual',
      );

      // Update diesel
      await _fuelPriceService.updateFuelPrice(
        userId: userId,
        fuelType: 'diesel',
        price: dieselPrice,
        source: 'manual',
      );

      // Reload to refresh the display
      await _loadFuelPrices();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Fuel prices manually updated!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green.shade400,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Fuel Prices',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Fuel Price Settings',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Auto-update keeps prices current, manual override available',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // Last Updated Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  border: Border.all(color: Colors.blue.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Last Updated',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatLastUpdated(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _isRefreshing ? null : _refreshPricesFromAPI,
                      icon: _isRefreshing
                          ? SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.blue.shade700,
                                ),
                              ),
                            )
                          : const Icon(Icons.refresh, size: 18),
                      label: const Text('Refresh'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Petrol Price Input
              const Text(
                'Petrol Price (LKR/L)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_gas_station, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _petrolPriceController,
                        decoration: InputDecoration(
                          hintText: 'e.g., 410.00',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Diesel Price Input
              const Text(
                'Diesel Price (LKR/L)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_gas_station, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _dieselPriceController,
                        decoration: InputDecoration(
                          hintText: 'e.g., 430.00',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Auto-Update Toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Auto-Update Prices',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Automatically update daily from latest data',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    Switch(
                      value: _autoUpdateEnabled,
                      onChanged: (value) {
                        setState(() => _autoUpdateEnabled = value);
                        final userId = _supabaseService.getCurrentUserId();
                        if (userId != null) {
                          _fuelPriceService.setAutoUpdate(
                            userId: userId,
                            enabled: value,
                          );
                        }
                      },
                      activeColor: Colors.green,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Info Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  border: Border.all(color: Colors.amber.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.amber.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'With auto-update ON: prices update daily. You can still manually override them here.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveManualPrices,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Save',
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
