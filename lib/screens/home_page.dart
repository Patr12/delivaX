import 'package:flutter/material.dart';
import 'predict_eta_page.dart';
import 'track_orders_page.dart';
import 'carbon_footprint_page.dart';
import 'system_insights_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final List<Map<String, dynamic>> _features = const [
    {'title': 'Predict ETA', 'icon': Icons.timer, 'page': PredictEtaPage()},
    {
      'title': 'Track Orders',
      'icon': Icons.track_changes,
      'page': TrackOrdersPage(),
    },
    {
      'title': 'Carbon Footprint',
      'icon': Icons.eco,
      'page': CarbonFootprintPage(),
    },
    {
      'title': 'System Insights',
      'icon': Icons.analytics,
      'page': SystemInsightsPage(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _features.length,
        itemBuilder: (context, index) {
          final feature = _features[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => feature['page']),
              );
            },
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(feature['icon'], size: 50, color: Colors.blue),
                  const SizedBox(height: 12),
                  Text(
                    feature['title'],
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
