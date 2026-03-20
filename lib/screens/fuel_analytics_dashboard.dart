import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/advanced_fuel_tracker_service.dart';

class FuelAnalyticsDashboard extends StatefulWidget {
  final String vehicleId;
  final String vehicleName;

  const FuelAnalyticsDashboard({
    Key? key,
    required this.vehicleId,
    required this.vehicleName,
  }) : super(key: key);

  @override
  State<FuelAnalyticsDashboard> createState() => _FuelAnalyticsDashboardState();
}

class _FuelAnalyticsDashboardState extends State<FuelAnalyticsDashboard> {
  late AdvancedFuelTrackerService _service;
  FuelAnalytics? _analytics;
  CostAnalytics? _costAnalytics;
  FuelRangeData? _fuelRange;
  //ignore: unused_field
  List<MonthlyExpense> _monthlyHistory = [];
  Map<String, dynamic> _currentMonthDetails = {};
  Map<String, dynamic> _nextMonthPrediction = {};
  List<ChartDataPoint> _chartDataPoints = [];
  bool _isLoading = true;
  String _selectedPeriod = 'Monthly'; // Today, Weekly, Monthly, Yearly

  @override
  void initState() {
    super.initState();
    _service = AdvancedFuelTrackerService();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    try {
      final analytics = await _service.getFuelAnalytics(widget.vehicleId);
      final costAnalytics = await _service.getCostAnalytics(widget.vehicleId);
      final fuelRange = await _service.getFuelRange(widget.vehicleId);
      final monthlyHistory = await _service.getMonthlyHistory(widget.vehicleId);
      final currentMonth = await _service.getCurrentMonthDetails(
        widget.vehicleId,
      );
      final nextMonthPred = await _service.predictNextMonth(widget.vehicleId);
      final chartData = await _service.getMonthlyCostingChart(widget.vehicleId);

      setState(() {
        _analytics = analytics;
        _costAnalytics = costAnalytics;
        _fuelRange = fuelRange;
        _monthlyHistory = monthlyHistory;
        _currentMonthDetails = currentMonth;
        _nextMonthPrediction = nextMonthPred;
        _chartDataPoints = chartData;
        _isLoading = false;
      });
    } catch (e) {
      _showError('Error loading analytics: $e');
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.vehicleName} - Analytics'),
        backgroundColor: Colors.blueAccent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _analytics == null || _costAnalytics == null || _fuelRange == null
          ? const Center(child: Text('No analytics data available'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Period Filter Buttons
                  _buildPeriodFilterButtons(),
                  const SizedBox(height: 16),

                  // Cost Trend Chart
                  _buildCostTrendChart(),
                  const SizedBox(height: 20),

                  // Current Month & Prediction Cards
                  _buildCurrentAndPredictionCards(),
                  const SizedBox(height: 20),

                  // Fuel Range Card
                  _buildFuelRangeCard(),
                  const SizedBox(height: 20),

                  // Key Metrics Row
                  _buildKeyMetricsRow(),
                  const SizedBox(height: 20),

                  // Fuel Economy Stats
                  _buildFuelEconomySection(),
                  const SizedBox(height: 20),

                  // Cost Analytics
                  _buildCostAnalyticsSection(),
                  const SizedBox(height: 20),

                  // Tracking Summary
                  _buildTrackingSummary(),
                ],
              ),
            ),
    );
  }

  Widget _buildPeriodFilterButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildPeriodButton('Today'),
        _buildPeriodButton('Weekly'),
        _buildPeriodButton('Monthly'),
        _buildPeriodButton('Yearly'),
      ],
    );
  }

  Widget _buildPeriodButton(String period) {
    bool isSelected = _selectedPeriod == period;
    return ElevatedButton(
      onPressed: () {
        setState(() => _selectedPeriod = period);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.green : Colors.grey.shade300,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: Text(
        period,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildCostTrendChart() {
    if (_chartDataPoints.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text('No chart data available')),
        ),
      );
    }

    // Sort chart data points by date
    final sortedData = List<ChartDataPoint>.from(_chartDataPoints);
    sortedData.sort((a, b) => a.date.compareTo(b.date));

    // Prepare line chart spots
    List<FlSpot> spots = [];
    for (int i = 0; i < sortedData.length; i++) {
      spots.add(FlSpot(i.toDouble(), sortedData[i].cost));
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fuel Cost Trend',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: 5000,
                    verticalInterval: 1,
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          int index = value.toInt();
                          if (index < 0 || index >= sortedData.length) {
                            return const Text('');
                          }
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              '${sortedData[index].date.month}/${sortedData[index].date.day}',
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                        interval: (sortedData.length / 6).ceil().toDouble(),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentAndPredictionCards() {
    final currentMonth = _currentMonthDetails;
    final prediction = _nextMonthPrediction;

    return Row(
      children: [
        // Current Month Card
        Expanded(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Month',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rs ${(currentMonth['total_cost'] ?? 0).toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(currentMonth['total_fuel'] ?? 0).toStringAsFixed(1)}L',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Next Month Prediction Card
        Expanded(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Next Month Pred.',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rs ${(prediction['predicted_cost'] ?? 0).toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(prediction['predicted_fuel'] ?? 0).toStringAsFixed(1)}L',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFuelRangeCard() {
    final fuelRange = _fuelRange!;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: fuelRange.lowFuel ? Colors.red.shade50 : Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Estimated Range',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Icon(
                  fuelRange.lowFuel
                      ? Icons.warning_rounded
                      : Icons.check_circle,
                  color: fuelRange.lowFuel ? Colors.red : Colors.green,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              '${fuelRange.estimatedRange.toStringAsFixed(0)} km',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: fuelRange.lowFuel ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Fuel: ${fuelRange.fuelRemaining.toStringAsFixed(1)}L @ ${fuelRange.currentAverage.toStringAsFixed(1)} km/L',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyMetricsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildMetricCard(
          'Best Avg',
          '${_analytics!.bestAverage.toStringAsFixed(1)} km/L',
          Colors.blue,
        ),
        _buildMetricCard(
          'Current Avg',
          '${_analytics!.latestAverage.toStringAsFixed(1)} km/L',
          Colors.green,
        ),
        _buildMetricCard(
          'Worst Avg',
          '${_analytics!.worstAverage.toStringAsFixed(1)} km/L',
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFuelEconomySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fuel Economy',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildAnalyticsRow(
                  'Total Refills',
                  _analytics!.totalRefills.toString(),
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Full Tanks',
                  _analytics!.fullTanks.toString(),
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Total Fuel Added',
                  '${_analytics!.totalFuelAdded.toStringAsFixed(1)}L',
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Days Tracked',
                  _analytics!.daysTracked.toString(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCostAnalyticsSection() {
    final cost = _costAnalytics!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cost Analysis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Card(
          elevation: 2,
          color: Colors.blue.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildAnalyticsRow(
                  'Total Spent',
                  'Rs ${cost.totalSpent.toStringAsFixed(0)}',
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Cost per Liter',
                  'Rs ${_analytics!.averageCostPerLiter.toStringAsFixed(2)}/L',
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Cost per km',
                  'Rs ${cost.costPerKm.toStringAsFixed(2)}/km',
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Monthly Projection',
                  'Rs ${cost.monthlyProjection.toStringAsFixed(0)}',
                ),
                const Divider(),
                _buildAnalyticsRow(
                  'Avg Cost per Trip',
                  'Rs ${cost.averageCostPerTrip.toStringAsFixed(0)}',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tracking Summary',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.purple.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purple.shade200, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Period Tracked:'),
                  Text('${_analytics!.daysTracked} days'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Most Expensive Refill:'),
                  Text(
                    'Rs ${_costAnalytics!.mostExpensiveRefill.toStringAsFixed(0)}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Cheapest Refill:'),
                  Text(
                    'Rs ${_costAnalytics!.cheapestRefill.toStringAsFixed(0)}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
