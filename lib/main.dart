import 'package:csslan_tex/firestore/firestore_services.dart';
import 'package:csslan_tex/views/admin/hasher_view.dart';
import 'package:csslan_tex/views/admin/admin_home_view.dart';
import 'package:csslan_tex/views/login_view.dart';
import 'package:csslan_tex/views/user/user_equipment_view.dart';
import 'package:csslan_tex/views/user/user_home_view.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Initialize Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CSS LAN Техника v1.0',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade900),
      ),
      home: const MainPage(title: 'CSS LAN Техника v1.0'),
      debugShowMaterialGrid: false,
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.title});

  final String title;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

  // ignore: prefer_final_fields
  int _selectedIndex = 0;

  bool _isAuthorised = false;
  bool _isAdmin = false;
  String _employeeID = "";

  // Initialize Database
  final cssLanDB = CssLanFirestore();
  
  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _setLoginStatus();
    print("------------- INIT STATE");
  }

  _initAllPages() {
    if (_isAdmin == true) {
      _pages.add(AdminHomeView(employeeID: _employeeID, cssLanDB: cssLanDB,));
      _pages.add(HasherView());
    } else {
      _pages.add(UserHomeView(employeeID: _employeeID, cssLanDB: cssLanDB));
      _pages.add(UserEquipmentView(employeeID: _employeeID, cssLanDB: cssLanDB));
    }
  }

  void _setLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    var isAuthorised = prefs.getBool('isAuthorized') ?? false; // Default to false if not found
    var employeeID = prefs.getString("employeeId") ?? "";
    var isAdmin = prefs.getBool("isAdmin") ?? false;

    setState(() {
      _isAuthorised = isAuthorised;
      _employeeID = employeeID;
      _isAdmin = isAdmin;
    });
    
    if (isAuthorised == true) {
      _initAllPages();
      print("---------- INIT ALL PAGES");
    }
  }

  void _setAuthorization(bool isAuthorized) {
    setState(() {
      _isAuthorised = isAuthorized; 
    });
  }

  void _setEmployeeId(String employeeID) {
    setState(() {
      _employeeID = employeeID;
    });
  }

  void _setAdminState(bool isAdmin) {
    setState(() {
      _isAdmin = isAdmin;
    });
  }

  void _logOut() async {
    
    // Clear remembered login data
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    setState(() {
      _isAdmin = false;
      _employeeID = "";
      _isAuthorised = false;
      _selectedIndex = 0;
      _pages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: _isAuthorised ? Row(
          children: [
            Expanded(child: Text(widget.title)), // keeps title left-aligned
            IconButton(onPressed: _logOut, icon: Icon(Icons.exit_to_app_outlined))
          ],
        ) : Text(widget.title),
      ),
      //body: ApplicationManagementView(application: {"equipmentItem": {"imgURL": "notebook.jpg"}}, cssLanDB: cssLanDB,),
      body: _isAuthorised ? _pages[_selectedIndex] : LoginView(cssLanDB: cssLanDB, isAuthorized: _setAuthorization, setEmployeeId: _setEmployeeId, setAdminState: _setAdminState, initAllPages: _initAllPages,),
      bottomNavigationBar: _isAuthorised ? BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) { 
            setState(() => _selectedIndex = i);
          },
          items: [
            _isAdmin ? BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Найти') : BottomNavigationBarItem(icon: Icon(Icons.add_chart), label: 'Мои заявки'),
            _isAdmin ? BottomNavigationBarItem(icon: Icon(Icons.add_box_rounded), label: 'Создать') : BottomNavigationBarItem(icon: Icon(Icons.add_shopping_cart_rounded), label: 'Мое оборудование'),
          ],
        ) : null,
    );
  }
}
