import 'package:flutter/material.dart';
import 'package:flutter_flow/View/cms/add_customer.dart';
import 'View/cms/cus_list.dart';
import 'View/inventory/add_new_part.dart';
import 'View/invoice/inv_dashboard.dart';
import 'View/schedule/scheduleDashboard.dart';
import 'View/vehicle/vehicle_list.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'View/inventory/iv_dashboard.dart';
import 'firebase_options.dart';
import 'login.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AuthGate());
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (snap.data == null) {
          // Not logged in
          return MaterialApp( debugShowCheckedModeBanner: false,home:  LoginPage());
        }
        // Logged in
        return MaterialApp( debugShowCheckedModeBanner: false,home:  MyApp());
      },
    );
  }
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _selectedIndex = 0;

  // Screens for each tab, need to edit to change page after others create their page
  final List<Widget> _pages = [
    // Center(child: Text("Dashboard Page")),
    VehicleListWidget(),
    CRMCustomerListPage(),
    ScheduleDashboard(),
    IVDashboardPage(),
    INVDashboardWidget(),
    LoginPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Scaffold(
        body: _pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Color(0xFF021036),
          selectedItemColor: Colors.white,
          unselectedItemColor: Color(0xFF969a9e),
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            // BottomNavigationBarItem(
            //   icon: Icon(Icons.dashboard_outlined),
            //   label: "Dash",
            // ),
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_car_outlined),
              label: "Vehicles",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: "CMS",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.schedule_outlined),
              label: "Schedule",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_outlined),
              label: "Inventory",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              label: "Invoice",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}
