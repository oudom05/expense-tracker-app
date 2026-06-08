import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'about_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QuickPOS Expense',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // 📦 ກ່ອງເກັບຂໍ້ມູນກາງ (ສູນກາງຂໍ້ມູນ)
  final List<Map<String, dynamic>> _transactions = []; 

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // 🔗 ເຊື່ອມຕໍ່ List ຂໍ້ມູນກາງ ໄປຫາທັງ 2 ໜ້າຈໍ
    _screens = [
      HomeScreen(
        transactions: _transactions, 
        onUpdate: () => setState(() {}), // ຣີເຟຣຊໜ້າຫຼັກເວລາເພີ່ມຂໍ້ມູນ
      ),
      AboutScreen(
        transactions: _transactions, // 👈 ສົ່ງໄປໃຫ້ໜ້າ About ຄຳນວນສະຖິຕິ
      ),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 💡 ໃຊ້ IndexedStack ເພື່ອໃຫ້ຂໍ້ມູນໃນແຕ່ລະໜ້າອັບເດດ Real-time ຕອນກົດປ່ຽນ Tab
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.teal,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'ໜ້າຫຼັກ'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'ຜູ້ພັດທະນາ'),
        ],
      ),
    );
  }
}