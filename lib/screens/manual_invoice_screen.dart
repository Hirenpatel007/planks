import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../models/invoice_item.dart';
import '../utils/pdf_generator.dart';

class ManualInvoiceScreen extends StatefulWidget {
  const ManualInvoiceScreen({super.key});

  @override
  State<ManualInvoiceScreen> createState() => _ManualInvoiceScreenState();
}

class _ManualInvoiceScreenState extends State<ManualInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _clientController = TextEditingController();
  final TextEditingController _taxController = TextEditingController();
  final TextEditingController _advanceController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  final List<InvoiceItem> _items = [];

  // Temporary controllers for adding a new item
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _thickController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  void _addItem() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _widthController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Width (In)'),
              ),
              TextField(
                controller: _thickController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Thickness (In)'),
              ),
              TextField(
                controller: _lengthController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Length (Ft)'),
              ),
              TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),
              TextField(
                controller: _rateController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Rate'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _items.add(
                  InvoiceItem(
                    width: double.tryParse(_widthController.text) ?? 0,
                    thickness: double.tryParse(_thickController.text) ?? 0,
                    length: double.tryParse(_lengthController.text) ?? 0,
                    quantity: int.tryParse(_qtyController.text) ?? 1,
                    rate: double.tryParse(_rateController.text) ?? 0,
                  ),
                );
              });
              _clearItemInputs();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _clearItemInputs() {
    _widthController.clear();
    _thickController.clear();
    _lengthController.clear();
    _qtyController.clear();
    _rateController.clear();
  }

  Future<void> _printPdf() async {
    if (_companyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Company Name')),
      );
      return;
    }

    final pdfData = await PdfGenerator.generateInvoicePdf(
      companyName: _companyController.text,
      subTitle: _clientController.text,
      date: _selectedDate,
      items: _items,
      taxPercent: double.tryParse(_taxController.text) ?? 0,
      advance: double.tryParse(_advanceController.text) ?? 0,
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdfData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Invoice Maker'),
        actions: [
          IconButton(icon: const Icon(Icons.print), onPressed: _printPdf),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _companyController,
              decoration: const InputDecoration(
                labelText: 'Company Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _clientController,
              decoration: const InputDecoration(
                labelText: 'Client Name / Mobile',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taxController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Tax %',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _advanceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Advance Paid',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('No items added. Tap + to add.'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Card(
                          child: ListTile(
                            title: Text(
                              '${item.width}" x ${item.thickness}" x ${item.length}\'',
                            ),
                            subtitle: Text(
                              'Qty: ${item.quantity} | Rate: ${item.rate}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Amt: ${item.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _items.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
    );
  }
}
