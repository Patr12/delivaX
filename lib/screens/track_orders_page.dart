import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TrackOrdersPage extends StatefulWidget {
  const TrackOrdersPage({super.key});

  @override
  State<TrackOrdersPage> createState() => _TrackOrdersPageState();
}

class _TrackOrdersPageState extends State<TrackOrdersPage> {
  List orders = [];
  bool loading = false;
  final TextEditingController _orderIdController = TextEditingController();

  void trackOrder() async {
    final orderId = _orderIdController.text.trim();
    if (orderId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Tafadhali weka Order ID")));
      return;
    }

    setState(() {
      loading = true;
      orders = [];
    });

    try {
      final result = await ApiService.getTrackOrders([orderId]);
      setState(() {
        orders = result["locations"] ?? [];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  void dispose() {
    _orderIdController.dispose();
    super.dispose();
  }

  Widget buildOrderCard(Map order) {
    final progress = (order["progress"] ?? 0).toDouble();
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Order: ${order["order_id"]}",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text("Latitude: ${order["lat"]}, Longitude: ${order["lng"]}"),
            const SizedBox(height: 6),
            Text("ETA: ${order["eta_minutes"]} min"),
            const SizedBox(height: 6),
            const Text("Progress:"),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress / 100,
                minHeight: 10,
                backgroundColor: Colors.grey[300],
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 4),
            Text("${progress.toStringAsFixed(1)}%"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Track Your Order",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _orderIdController,
              decoration: InputDecoration(
                labelText: "Enter Order ID",
                hintText: "e.g. ORD001",
                prefixIcon: const Icon(Icons.local_shipping),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: trackOrder,
                icon: const Icon(Icons.search, size: 24),
                label: Text(
                  "Track Order",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            loading
                ? const Center(child: CircularProgressIndicator())
                : orders.isEmpty
                ? const Text("No orders found. Enter an Order ID to track.")
                : Expanded(
                    child: ListView.builder(
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        return buildOrderCard(orders[index]);
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
