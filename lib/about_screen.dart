import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AboutScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? transactions;

  const AboutScreen({super.key, this.transactions});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // 💾 ຂໍ້ມູນ Profile
  String _userName = 'Jaow';
  String _studentID = 'XX-XXXX-XX';
  String _major = 'ວິທະຍາສາດຄອມພິວເຕີ';
  
  bool _isShowingLastMonth = false; 

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _majorController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat('#,###', 'en_US');

  // 🛠️ Logic ກອງຂໍ້ມູນຕາມເດືອນ
  List<Map<String, dynamic>> get _filteredTransactions {
    DateTime now = DateTime.now();
    int targetMonth = _isShowingLastMonth ? (now.month == 1 ? 12 : now.month - 1) : now.month;
    int targetYear = _isShowingLastMonth ? (now.month == 1 ? now.year - 1 : now.year) : now.year;
    
    return widget.transactions?.where((tx) {
      DateTime date = tx['date'];
      return date.month == targetMonth && date.year == targetYear;
    }).toList() ?? [];
  }

  int get _totalItems => _filteredTransactions.length;
  double get _totalIncome => _filteredTransactions.where((tx) => tx['type'] == 'income').fold(0.0, (s, tx) => s + (tx['amount'] as num).toDouble());
  double get _totalExpense => _filteredTransactions.where((tx) => tx['type'] == 'expense').fold(0.0, (s, tx) => s + (tx['amount'] as num).toDouble());

  void _showEditProfileDialog() {
    _nameController.text = _userName;
    _idController.text = _studentID;
    _majorController.text = _major;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ແກ້ໄຂຂໍ້ມູນສ່ວນຕົວ'),
        content: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'ຊື່')),
            TextFormField(controller: _idController, decoration: const InputDecoration(labelText: 'ລະຫັດ')),
            TextFormField(controller: _majorController, decoration: const InputDecoration(labelText: 'ສາຂາ')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ຍົກເລີກ')),
          ElevatedButton(onPressed: () {
            setState(() {
              _userName = _nameController.text;
              _studentID = _idController.text;
              _major = _majorController.text;
            });
            Navigator.pop(ctx);
          }, child: const Text('ບັນທຶກ')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ຂໍ້ມູນຜູ້ພັດທະນາ'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [
          IconButton(onPressed: _showEditProfileDialog, icon: const Icon(Icons.edit)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            
            // 👤 1. ສ່ວນ Profile (ຢູ່ເທິງສຸດ)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      ListTile(leading: const Icon(Icons.badge, color: Colors.teal), title: const Text('ຊື່'), subtitle: Text(_userName, style: const TextStyle(fontWeight: FontWeight.bold))),
                      const Divider(),
                      ListTile(leading: const Icon(Icons.fingerprint, color: Colors.teal), title: const Text('ລະຫັດ'), subtitle: Text(_studentID, style: const TextStyle(fontWeight: FontWeight.bold))),
                      const Divider(),
                      ListTile(leading: const Icon(Icons.school, color: Colors.teal), title: const Text('ສາຂາ'), subtitle: Text(_major, style: const TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
              ),
            ),

            // 💡 2. ປຸ່ມເລືອກເດືອນ (ຍ້າຍມາໄວ້ລະຫວ່າງກາງແລ້ວ)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('ເດືອນນີ້'),
                    selected: !_isShowingLastMonth,
                    onSelected: (v) => setState(() => _isShowingLastMonth = false),
                    selectedColor: Colors.teal.shade100,
                  ),
                  const SizedBox(width: 15),
                  ChoiceChip(
                    label: const Text('ເດືອນຜ່ານມາ'),
                    selected: _isShowingLastMonth,
                    onSelected: (v) => setState(() => _isShowingLastMonth = true),
                    selectedColor: Colors.teal.shade100,
                  ),
                ],
              ),
            ),

            // 📊 3. ສ່ວນສະຖິຕິ (ຢູ່ລຸ່ມສຸດ)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 4,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: Colors.teal.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(children: [
                        const Icon(Icons.analytics, color: Colors.teal),
                        const SizedBox(width: 10),
                        Text(_isShowingLastMonth ? 'ສະຖິຕິເດືອນຜ່ານມາ' : 'ສະຖິຕິເດືອນນີ້',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 16))
                      ]),
                      const Divider(height: 30),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('ບັນທຶກທັງໝົດ:'),
                        Text('$_totalItems ລາຍການ', style: const TextStyle(fontWeight: FontWeight.bold))
                      ]),
                      const SizedBox(height: 12),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('ລາຍຮັບ:', style: TextStyle(color: Colors.green)),
                        Text('+${_currencyFormat.format(_totalIncome)} ກີບ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))
                      ]),
                      const SizedBox(height: 12),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('ລາຍຈ່າຍ:', style: TextStyle(color: Colors.red)),
                        Text('-${_currencyFormat.format(_totalExpense)} ກີບ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red))
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}