import 'package:flutter/material.dart';

import '../main.dart';
import 'inventory_screen.dart';
import 'invoice_calculator.dart';
import 'manual_invoice_screen.dart';
import 'matrix_calculator.dart';
import 'saved_reports.dart';
import 'settings_screen.dart';
import 'unit_converter_screen.dart';
import 'web_portal_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Main pages for Bottom Navigation
  static const List<Widget> _mainPages = <Widget>[
    InvoiceCalculator(),
    MatrixCalculator(),
    SavedReports(),
    InventoryScreen(),
  ];

  // Pages for Drawer items
  Widget _currentPage = const InvoiceCalculator();
  String _currentTitle = 'Wood Invoice';

  void _onBottomNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _currentPage = _mainPages[index];
      _currentTitle = ['Invoice', 'Matrix', 'Saved', 'Inventory'][index];
    });
  }

  void _onDrawerItemTapped(Widget page, String title) {
    setState(() {
      _currentPage = page;
      _currentTitle = title;
      _selectedIndex = -1; // Deselect bottom nav
    });
    Navigator.pop(context); // Close drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_currentTitle)),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: const DecorationImage(
                        image: AssetImage('assets/icon.png'),
                        fit: BoxFit.cover,
                      ),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Wood Planks Tools',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'All-in-One Utility',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.note_add),
              title: const Text('Simple Invoice (Manual)'),
              onTap: () => _onDrawerItemTapped(
                const ManualInvoiceScreen(),
                'Simple Invoice',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.calculate),
              title: const Text('Unit Converter'),
              onTap: () => _onDrawerItemTapped(
                const UnitConverterScreen(),
                'Unit Converter',
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.only(left: 16, top: 8, bottom: 8),
              child: Text('Portals', style: TextStyle(color: Colors.grey)),
            ),
            ListTile(
              leading: const Icon(Icons.web),
              title: const Text('NTPS Portal'),
              onTap: () => _onDrawerItemTapped(
                const WebPortalScreen(
                  url: 'https://ntps.nic.in',
                  title: 'NTPS Portal',
                ),
                'NTPS Portal',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.local_shipping),
              title: const Text('E-Way Bill'),
              onTap: () => _onDrawerItemTapped(
                const WebPortalScreen(
                  url: 'https://ewaybillgst.gov.in',
                  title: 'E-Way Bill',
                ),
                'E-Way Bill',
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => _onDrawerItemTapped(
                SettingsScreen(
                  currentTheme: Theme.of(context).brightness == Brightness.dark
                      ? ThemeMode.dark
                      : ThemeMode.light,
                  onThemeChanged: (mode) {
                    MyApp.of(context).changeTheme(mode);
                  },
                ),
                'Settings',
              ),
            ),
          ],
        ),
      ),
      body: Center(child: _currentPage),
      bottomNavigationBar: _selectedIndex != -1
          ? BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt),
                  label: 'Invoice',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_on),
                  label: 'Matrix',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history),
                  label: 'Saved',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.inventory),
                  label: 'Inventory',
                ),
              ],
              currentIndex: _selectedIndex,
              selectedItemColor: Colors.blue,
              onTap: _onBottomNavTapped,
            )
          : null, // Hide bottom nav when on drawer pages if desired, or keep it to allow quick return
    );
  }
}
