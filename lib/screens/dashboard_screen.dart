import 'package:delivex/screens/RegisterPage.dart';
import 'package:delivex/utils/ProfilePage.dart';
import 'package:flutter/material.dart';
import 'package:delivex/screens/home_page.dart';
import 'package:delivex/screens/rout_search_page.dart';
import 'package:delivex/screens/predict_eta_page.dart';
import 'package:delivex/screens/track_orders_page.dart';
import 'package:delivex/screens/carbon_footprint_page.dart';
import 'package:delivex/screens/system_insights_page.dart';
import '../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int index = 0;
  Map<String, dynamic>? profile;
  bool loadingProfile = true;

  final pages = [
    HomePage(),
    const PredictEtaPage(),
    const TrackOrdersPage(),
    const CarbonFootprintPage(),
    const SystemInsightsPage(),
    const RouteSearchPage(),
  ];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  void loadProfile() async {
    try {
      final data = await ApiService.getProfile();
      setState(() {
        profile = data;
        loadingProfile = false;
      });
    } catch (e) {
      setState(() => loadingProfile = false);
      print("Failed to load profile: $e");
    }
  }

  void logout() async {
    await ApiService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Delive❌ Smart",
          style: const TextStyle(
            color: Color.fromARGB(255, 204, 56, 15),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(profile?['username'] ?? 'Guest'),
              accountEmail: Text(profile?['email'] ?? ''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  profile?['username'] != null
                      ? profile!['username'][0].toUpperCase()
                      : 'G',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: logout,
            ),
          ],
        ),
      ),
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        fixedColor: Colors.blue,
        unselectedItemColor: const Color.fromARGB(255, 204, 56, 15),
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: "ETA"),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: "Track",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.eco), label: "Carbon"),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights),
            label: "Insights",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
        ],
      ),
    );
  }
}
