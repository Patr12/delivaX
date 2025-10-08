import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart'; // for nice animations
import '../services/api_service.dart';

class CarbonFootprintPage extends StatefulWidget {
  const CarbonFootprintPage({super.key});

  @override
  State<CarbonFootprintPage> createState() => _CarbonFootprintPageState();
}

class _CarbonFootprintPageState extends State<CarbonFootprintPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _orderIdController = TextEditingController();
  final TextEditingController _tripKmController = TextEditingController();
  final TextEditingController _loadKgController = TextEditingController();

  String _courierType = 'motorbike';
  Map<String, dynamic>? data;
  List<Map<String, dynamic>> orders = [];

  void addOrder() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        orders.add({
          "order_id": _orderIdController.text,
          "trip_km": double.parse(_tripKmController.text),
          "courier_type": _courierType,
          "load_kg": double.parse(_loadKgController.text),
        });
        _orderIdController.clear();
        _tripKmController.clear();
        _loadKgController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Order added successfully")),
      );
    }
  }

  void calculateCarbon() async {
    if (orders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Add at least one order")),
      );
      return;
    }
    try {
      final result = await ApiService.getCarbonFootprint(orders);
      setState(() => data = result);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xfff8f9fa),
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: const Text("Carbon Footprint Tracker"),
        centerTitle: true,
        elevation: 2,
      ),
      body: FadeInUp(
        duration: const Duration(milliseconds: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Text("Add Order Details",
                            style: theme.textTheme.titleLarge!.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800)),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _orderIdController,
                          decoration: const InputDecoration(
                            labelText: "Order ID",
                            prefixIcon: Icon(Icons.confirmation_number_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (val) =>
                              val!.isEmpty ? "Enter Order ID" : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _tripKmController,
                          decoration: const InputDecoration(
                            labelText: "Trip Distance (km)",
                            prefixIcon: Icon(Icons.route_outlined),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          validator: (val) =>
                              val!.isEmpty ? "Enter trip distance" : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _loadKgController,
                          decoration: const InputDecoration(
                            labelText: "Load Weight (kg)",
                            prefixIcon: Icon(Icons.scale_outlined),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          validator: (val) =>
                              val!.isEmpty ? "Enter load weight" : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _courierType,
                          items: const [
                            DropdownMenuItem(
                                value: "motorbike", child: Text("Motorbike")),
                            DropdownMenuItem(value: "car", child: Text("Car")),
                            DropdownMenuItem(value: "van", child: Text("Van")),
                            DropdownMenuItem(value: "truck", child: Text("Truck")),
                            DropdownMenuItem(
                                value: "bicycle", child: Text("Bicycle")),
                            DropdownMenuItem(
                                value: "electric", child: Text("Electric")),
                          ],
                          onChanged: (val) => setState(() => _courierType = val!),
                          decoration: const InputDecoration(
                            labelText: "Courier Type",
                            prefixIcon: Icon(Icons.delivery_dining_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: addOrder,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: const Text("Add Order"),
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.cloud_outlined),
                              onPressed: calculateCarbon,
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.green.shade700),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: const Text("Calculate CO₂"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (orders.isNotEmpty)
                FadeInDown(
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Added Orders",
                          style: theme.textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800)),
                      const SizedBox(height: 10),
                      ...orders.map((o) => Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const Icon(Icons.local_shipping,
                                  color: Colors.green),
                              title: Text("Order: ${o["order_id"]}"),
                              subtitle: Text(
                                  "Courier: ${o["courier_type"]}\nTrip: ${o["trip_km"]} km | Load: ${o["load_kg"]} kg"),
                            ),
                          )),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              if (data != null)
                FadeInUp(
                  duration: const Duration(milliseconds: 500),
                  child: Card(
                    color: Colors.green.shade50,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text("🌍 Carbon Emission Results",
                              style: theme.textTheme.titleLarge!.copyWith(
                                  color: Colors.green.shade800,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          ...List<Widget>.from(
                            (data!["emissions"] as List).map(
                              (e) => Text(
                                "• ${e["order_id"]}: ${e["co2_emission_kg"].toStringAsFixed(2)} kg CO₂",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
