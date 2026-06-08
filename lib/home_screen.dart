import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;
  final VoidCallback onUpdate;

  const HomeScreen({super.key, required this.transactions, required this.onUpdate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat('#,###', 'en_US');
  
  bool _isShowingLastMonth = false; // 🔍 ສະຖານະການກອງຂໍ້ມູນ (Filter)
  String _selectedType = 'expense';

  // 🔍 Logic ກອງຂໍ້ມູນ: ເດືອນປັດຈຸບັນ VS ເດືອນຜ່ານມາ
  List<Map<String, dynamic>> get _filteredTransactions {
    DateTime now = DateTime.now();
    return widget.transactions.where((tx) {
      DateTime date = tx['date'];
      if (_isShowingLastMonth) {
        return date.month == (now.month - 1) && date.year == now.year;
      }
      return date.month == now.month && date.year == now.year;
    }).toList();
  }

  // ຄຳນວນຕົວເລກ Dashboard ຕາມຂໍ້ມູນທີ່ກອງແລ້ວ
  double get _income => _filteredTransactions.where((tx) => tx['type'] == 'income').fold(0, (sum, tx) => sum + tx['amount']);
  double get _expense => _filteredTransactions.where((tx) => tx['type'] == 'expense').fold(0, (sum, tx) => sum + tx['amount']);

  void _addTransaction() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        widget.transactions.add({
          'id': DateTime.now().toString(),
          'title': _titleController.text,
          'amount': double.parse(_amountController.text),
          'type': _selectedType,
          'category': _selectedType == 'income' ? 'ລາຍຮັບ' : 'ອາຫານ',
          'date': DateTime.now(), // 🕒 ບັນທຶກວັນທີປັດຈຸບັນອັດຕະໂນມັດ
        });
      });
      _titleController.clear();
      _amountController.clear();
      widget.onUpdate(); 
      Navigator.pop(context);
    }
  }

  void _showAddForm(BuildContext ctx) {
    _selectedType = 'expense'; 
    
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, top: 20, left: 20, right: 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('📌 ເພີ່ມລາຍການໃໝ່', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextFormField(
                  controller: _titleController, 
                  decoration: const InputDecoration(labelText: 'ຊື່ລາຍການ'), 
                  validator: (v) => v!.isEmpty ? 'ກະລຸນາປ້ອນຊື່ລາຍການ' : null
                ),
                TextFormField(
                  controller: _amountController, 
                  keyboardType: TextInputType.number, 
                  decoration: const InputDecoration(labelText: 'ຈຳນວນເງິນ'), 
                  validator: (v) => v!.isEmpty ? 'ກະລຸນາປ້ອນຈຳນວນເງິນ' : null
                ),
                const SizedBox(height: 15),
                
                // 📅 ສະແດງວັນທີປັດຈຸບັນ (ອ່ານໄດ້ຢ່າງດຽວ ເລືອກບໍ່ໄດ້)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ວັນທີ: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}', 
                    style: const TextStyle(fontSize: 15, color: Colors.grey)
                  ),
                ),
                
                DropdownButtonFormField(
                  value: _selectedType,
                  items: const [
                    DropdownMenuItem(value: 'expense', child: Text('ລາຍຈ່າຍ')),
                    DropdownMenuItem(value: 'income', child: Text('ລາຍຮັບ'))
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedType = val.toString();
                    });
                    setModalState(() {});
                  },
                  decoration: const InputDecoration(labelText: 'ປະເພດ'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _addTransaction, 
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  child: const Text('ບັນທຶກ')
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isShowingLastMonth ? 'ສະຫຼຸບເດືອນຜ່ານມາ (ເດືອນ ${DateTime.now().month - 1})' : 'ລາຍຮັບ-ລາຍຈ່າຍ ເດືອນນີ້'),
        backgroundColor: Colors.teal, 
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('ເດືອນປັດຈຸບັນ'), 
                    selected: !_isShowingLastMonth, 
                    onSelected: (v) => setState(() => _isShowingLastMonth = false)
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('ເດືອນຜ່ານມາ'), 
                    selected: _isShowingLastMonth, 
                    onSelected: (v) => setState(() => _isShowingLastMonth = true)
                  ),
                ],
              ),
            ),
            
            Container(
              margin: const EdgeInsets.all(15), 
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  Text(_isShowingLastMonth ? 'ເງິນຄົງເຫຼືອເດືອນກ່ອນ' : 'ເງິນຄົງເຫຼືອເດືອນນີ້', style: const TextStyle(fontSize: 16)),
                  Text('${_currencyFormat.format(_income - _expense)} ກີບ', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.teal)),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(children: [const Text('ລາຍຮັບ'), Text('+${_currencyFormat.format(_income)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))]),
                      Column(children: [const Text('ລາຍຈ່າຍ'), Text('-${_currencyFormat.format(_expense)}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))]),
                    ],
                  )
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: Align(alignment: Alignment.centerLeft, child: Text('ປະຫວັດລາຍການ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            ),

            _filteredTransactions.isEmpty 
            ? const Padding(padding: EdgeInsets.all(30), child: Text('ບໍ່ມີຂໍ້ມູນໃນເດືອນນີ້', style: TextStyle(color: Colors.grey)))
            : ListView.builder(
              shrinkWrap: true, 
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredTransactions.length,
              itemBuilder: (ctx, i) {
                final tx = _filteredTransactions[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: tx['type'] == 'income' ? Colors.green.shade100 : Colors.red.shade100,
                    child: Icon(tx['type'] == 'income' ? Icons.arrow_downward : Icons.arrow_upward, color: tx['type'] == 'income' ? Colors.green : Colors.red),
                  ),
                  title: Text(tx['title']),
                  subtitle: Text(DateFormat('dd/MM/yyyy').format(tx['date'])),
                  trailing: Text(
                    '${_currencyFormat.format(tx['amount'])}', 
                    style: TextStyle(color: tx['type'] == 'income' ? Colors.green : Colors.red, fontWeight: FontWeight.bold)
                  ),
                  onTap: () => Navigator.push(
                    context, 
                    MaterialPageRoute(
                      builder: (c) => DetailScreen(
                        transaction: tx, 
                        onUpdate: () => setState(() {}),
                      )
                    )
                  ),    
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddForm(context), 
        backgroundColor: Colors.teal, 
        child: const Icon(Icons.add, color: Colors.white)
      ),
    );
  }
}