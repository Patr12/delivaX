import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RouteSearchPage extends StatefulWidget {
  const RouteSearchPage({super.key});

  @override
  State<RouteSearchPage> createState() => _RouteSearchPageState();
}

class _RouteSearchPageState extends State<RouteSearchPage> {
  List routes = [];
  bool loading = false;

  // Dropdown options
  final List<String> cities = [
    "Dar es Salaam",
    "Moshi",
    "Arusha",
    "Dodoma",
    "Mwanza",
  ];

  String? selectedFrom;
  String? selectedTo;

  // Search function
  void search() async {
    if (selectedFrom == null && selectedTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select From or To destinations")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final result = await ApiService.searchRoutes(
        "${selectedFrom ?? ''}|${selectedTo ?? ''}",
      );
      setState(() {
        routes = result;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // Widget for dropdown
  Widget buildDropdown(
    String label,
    String? value,
    void Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: cities
            .map((city) => DropdownMenuItem(value: city, child: Text(city)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  // Widget to display a route
  Widget buildRouteCard(Map r) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: const Icon(Icons.location_on, color: Colors.blue),
        title: Text(
          "${r["origin"]} → ${r["destination"]}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("Distance: ${r["distance_km"]} km"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Search Route")),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            buildDropdown(
              "From",
              selectedFrom,
              (val) => setState(() => selectedFrom = val),
            ),
            buildDropdown(
              "To",
              selectedTo,
              (val) => setState(() => selectedTo = val),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: search,
              icon: const Icon(Icons.search),
              label: const Text("Search"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : routes.isEmpty
                  ? const Center(child: Text("No routes found"))
                  : ListView.builder(
                      itemCount: routes.length,
                      itemBuilder: (context, index) =>
                          buildRouteCard(routes[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
