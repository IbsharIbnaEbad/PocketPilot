import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketpilot/core/model/transaction.dart';
import 'package:pocketpilot/core/service/currency_service.dart';
import 'package:pocketpilot/features/auth/provider/auth_provider.dart';
import 'package:pocketpilot/features/expence/providers/expense_provider.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/constants.dart';

//
// class AddExpenseScreen extends StatefulWidget {
//   @override
//   _AddExpenseScreenState createState() => _AddExpenseScreenState();
// }
//
// class _AddExpenseScreenState extends State<AddExpenseScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _amountController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   DateTime _date = DateTime.now();
//   String _category = defaultCategories[0];
//   String _currency = 'USD';
//   bool _recurring = false;
//   String _frequency = 'monthly';
//   XFile? _receiptImage;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Add Expense')),
//       body: Form(
//         key: _formKey,
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               // Amount field
//               TextFormField(
//                 controller: _amountController,
//                 decoration: const InputDecoration(
//                   labelText: 'Amount',
//                   prefixText: '\$ ',
//                   border: OutlineInputBorder(),
//                 ),
//                 keyboardType: TextInputType.number,
//                 validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
//               ),
//               const SizedBox(height: 16),
//               // Category dropdown
//               DropdownButtonFormField<String>(
//                 value: _category,
//                 decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
//                 items: context.read<ExpensesProvider>().categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
//                 onChanged: (value) => setState(() => _category = value!),
//               ),
//               const SizedBox(height: 16),
//               // Description
//               TextFormField(
//                 controller: _descriptionController,
//                 decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
//               ),
//               const SizedBox(height: 16),
//               // Date picker
//               ListTile(
//                 title: Text('Date: ${_date.day}/${_date.month}/${_date.year}'),
//                 trailing: const Icon(Icons.calendar_today),
//                 onTap: () async {
//                   final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime.now());
//                   if (picked != null) setState(() => _date = picked);
//                 },
//               ),
//               const SizedBox(height: 16),
//               // Currency (multi-support)
//               Row(
//                 children: [
//                   Expanded(
//                     child: DropdownButtonFormField<String>(
//                       value: _currency,
//                       items: ['USD', 'EUR', 'GBP'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
//                       onChanged: (value) => setState(() => _currency = value!),
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () => _convertAndUpdate(),  // Fetch rate if needed
//                     icon: const Icon(Icons.refresh),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               // Recurring
//               SwitchListTile(
//                 title: const Text('Recurring'),
//                 value: _recurring,
//                 onChanged: (value) => setState(() => _recurring = value),
//               ),
//               if (_recurring)
//                 DropdownButtonFormField<String>(
//                   value: _frequency,
//                   items: ['weekly', 'monthly'].map((f) => DropdownMenuItem(value: f, child: Text(f.capitalize()))).toList(),
//                   onChanged: (value) => setState(() => _frequency = value!),
//                 ),
//               const SizedBox(height: 16),
//               // Receipt upload (Figma camera icon)
//               ElevatedButton.icon(
//                 onPressed: _pickReceipt,
//                 icon: const Icon(Icons.camera_alt),
//                 label: Text(_receiptImage == null ? 'Add Receipt' : 'Change Receipt'),
//               ),
//               if (_receiptImage != null) Image.file(File(_receiptImage!.path), height: 100),
//               const SizedBox(height: 32),
//               // Save button
//               ElevatedButton(
//                 onPressed: _saveExpense,
//                 style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, minimumSize: const Size(double.infinity, 50)),
//                 child: const Text('Save Expense', style: TextStyle(color: Colors.white)),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _pickReceipt() async {
//     final picker = ImagePicker();
//     final image = await picker.pickImage(source: ImageSource.gallery);  // Or camera
//     if (image != null) setState(() => _receiptImage = image);
//   }
//
//   Future<void> _saveExpense() async {
//     if (_formKey.currentState!.validate()) {
//       final userId = context.read<AuthProvider>().user!.id;
//       final id = const Uuid().v4();
//       final amount = double.parse(_amountController.text);
//       final expense = Transaction(
//         id: id,
//         userId: userId,
//         type: 'expense',
//         category: _category,
//         amount: amount,
//         date: _date,
//         description: _descriptionController.text,
//         recurring: _recurring,
//         frequency: _frequency,
//         currency: _currency,
//       );
//       await context.read<ExpensesProvider>().addExpense(expense, _receiptImage);
//       if (_recurring) _scheduleRecurring(id);  // Use NotificationService
//       Navigator.pop(context);
//     }
//   }
//
//   Future<void> _convertAndUpdate() async {
//     // Example: Convert input amount if currency changed
//     // Implement via CurrencyService.convert
//   }
//
//   void _scheduleRecurring(String id) {
//     // Use workmanager or local_notifs for recurring creation
//   }
// }
//
// extension StringExtension on String {
//   String capitalize() => this[0].toUpperCase() + substring(1);
// }



class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({Key? key}) : super(key: key);

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _date = DateTime.now();
  String _category = defaultCategories[0];
  String _currency = 'USD';
  bool _recurring = false;
  String _frequency = 'monthly';
  XFile? _receiptImage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Required';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: context.read<ExpensesProvider>().categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                  onChanged: (value) => setState(() => _category = value!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text('Date: ${_date.day}/${_date.month}/${_date.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime.now());
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _currency,
                        items: ['USD', 'EUR', 'GBP'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (value) => setState(() => _currency = value!),
                      ),
                    ),
                    IconButton(
                      onPressed: _convertAndUpdate,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Recurring'),
                  value: _recurring,
                  onChanged: (value) => setState(() => _recurring = value),
                ),
                if (_recurring)
                  DropdownButtonFormField<String>(
                    value: _frequency,
                    items: ['weekly', 'monthly'].map((f) => DropdownMenuItem(value: f, child: Text(f[0].toUpperCase() + f.substring(1)))).toList(),
                    onChanged: (value) => setState(() => _frequency = value!),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _pickReceipt,
                  icon: const Icon(Icons.camera_alt),
                  label: Text(_receiptImage == null ? 'Add Receipt' : 'Change Receipt'),
                ),
                if (_receiptImage != null) Image.file(File(_receiptImage!.path), height: 100),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => _saveExpense(context),
                  style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, minimumSize: const Size(double.infinity, 50)),
                  child: const Text('Save Expense', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickReceipt() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _receiptImage = image);
  }

  Future<void> _saveExpense(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final userId = context.read<AuthProvider>().user!.id;
      final id = const Uuid().v4();
      final amount = double.parse(_amountController.text);
      final expense = Transaction(
        id: id,
        userId: userId,
        type: 'expense',
        category: _category,
        amount: amount,
        date: _date,
        description: _descriptionController.text,
        recurring: _recurring,
        frequency: _frequency,
        currency: _currency,
      );
      await context.read<ExpensesProvider>().addExpense(expense, _receiptImage);
      if (_recurring) {
        // Schedule recurring (stub: use flutter_local_notifications for reminder)
      }
      Navigator.pop(context);
    }
  }

  Future<void> _convertAndUpdate() async {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final converted = await CurrencyService.convert(amount, _currency, 'USD');
    _amountController.text = converted.toStringAsFixed(2);
  }
}