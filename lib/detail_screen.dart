import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> transaction;
  final VoidCallback onUpdate; // 📥 ຮັບຟັງຊັນອັບເດດມາຈາກໜ້າຫຼັກ

  const DetailScreen({super.key, required this.transaction, required this.onUpdate});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  late DateTime _selectedDate;
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    // 1. ເອົາຄ່າເກົ່າມາໃສ່ໃນ Controller ກ່ອນ
    _titleController.text = widget.transaction['title'];
    _amountController.text = widget.transaction['amount'].toString();
    _selectedDate = widget.transaction['date'];
    _selectedType = widget.transaction['type'];
  }

  // 📅 ຟັງຊັນເລືອກວັນທີ (DatePicker)
  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() => _selectedDate = pickedDate);
    });
  }

  // 💾 ຟັງຊັນບັນທຶກການແກ້ໄຂ
  void _submitEdit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        // ອັບເດດຂໍ້ມູນລົງໃນ Map ໂຕເດີມ (Reference Update)
        widget.transaction['title'] = _titleController.text;
        widget.transaction['amount'] = double.parse(_amountController.text);
        widget.transaction['date'] = _selectedDate;
        widget.transaction['type'] = _selectedType;
      });
      widget.onUpdate(); // ແຈ້ງໜ້າຫຼັກໃຫ້ຣີເຟຣຊຂໍ້ມູນ
      Navigator.pop(context); // ປິດໜ້າຕ່າງແກ້ໄຂ
      
      // ສະແດງຂໍ້ຄວາມເຕືອນວ່າບັນທຶກແລ້ວ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(' ແກ້ໄຂຂໍ້ມູນສຳເລັດແລ້ວ!'), backgroundColor: Colors.green),
      );
    }
  }

  // 🎨 ໜ້າຕ່າງ Form ແກ້ໄຂ (Edit Dialog)
  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text(' ແກ້ໄຂລາຍການ'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'ຊື່ລາຍການ'),
                    validator: (v) => v!.isEmpty ? 'ກະລຸນາປ້ອນຊື່' : null,
                  ),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ຈຳນວນເງິນ'),
                    validator: (v) => v!.isEmpty ? 'ກະລຸນາປ້ອນຈຳນວນເງິນ' : null,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: Text('ວັນທີ: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}')),
                      TextButton(
                        onPressed: () {
                          // ເປີດ DatePicker ແລະ ອັບເດດ State ໃນ Dialog
                          showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime(2025),
                            lastDate: DateTime.now(),
                          ).then((picked) {
                            if (picked != null) setModalState(() => _selectedDate = picked);
                          });
                        },
                        child: const Text('ປ່ຽນວັນທີ'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ຍົກເລີກ')),
            ElevatedButton(onPressed: _submitEdit, child: const Text('ບັນທຶກ')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = widget.transaction['type'] == 'income';
    final currencyFormat = NumberFormat('#,###', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('ລາຍລະອຽດທຸລະກຳ'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // ➕ ປຸ່ມ Edit ຢູ່ AppBar
          IconButton(onPressed: _showEditDialog, icon: const Icon(Icons.edit)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Icon(isIncome ? Icons.add_circle : Icons.remove_circle, 
                         color: isIncome ? Colors.green : Colors.red, size: 60),
                    const SizedBox(height: 15),
                    Text(widget.transaction['title'], 
                         style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const Divider(height: 30),
                    Text(
                      'ຈຳນວນເງິນ: ${currencyFormat.format(widget.transaction['amount'])} ກີບ',
                      style: TextStyle(fontSize: 22, color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text('ວັນທີ: ${DateFormat('dd/MM/yyyy').format(widget.transaction['date'])}'),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}