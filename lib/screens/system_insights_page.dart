import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SystemInsightsPage extends StatefulWidget {
  const SystemInsightsPage({super.key});

  @override
  State<SystemInsightsPage> createState() => _SystemInsightsPageState();
}

class _SystemInsightsPageState extends State<SystemInsightsPage> {
  Map<String, dynamic>? insights;

  void loadData() async {
    final result = await ApiService.getSystemInsights();
    setState(() => insights = result);
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("System Insights")),
      body: insights == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildInsightCard(
                        icon: Icons.shopping_cart,
                        color: Colors.blue,
                        title: "Total Orders",
                        value: "${insights!["total_orders_today"] ?? 0}",
                      ),
                      _buildInsightCard(
                        icon: Icons.timer,
                        color: Colors.green,
                        title: "Avg ETA",
                        value:
                            "${insights!["avg_eta_minutes"]?.toStringAsFixed(1) ?? '-'} mins",
                      ),
                      _buildInsightCard(
                        icon: Icons.cloud,
                        color: Colors.redAccent,
                        title: "Total CO₂",
                        value:
                            "${insights!["total_co2_emissions_kg"]?.toStringAsFixed(2) ?? '-'} kg",
                      ),
                      if (insights!["best_courier"] != null)
                        _buildInsightCard(
                          icon: Icons.star,
                          color: Colors.amber,
                          title: "Best Courier",
                          value: insights!["best_courier"]["name"],
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInsightCard({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Container(
      width: 165,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
