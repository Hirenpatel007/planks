import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../models/invoice_item.dart';
import '../services/ocr_service.dart';
import '../utils/pdf_generator.dart';

class InvoiceCalculator extends StatefulWidget {
  const InvoiceCalculator({super.key});

  @override
  State<InvoiceCalculator> createState() => _InvoiceCalculatorState();
}

class _InvoiceCalculatorState extends State<InvoiceCalculator> {
  final TextEditingController _companyController = TextEditingController(
    text: "WOOD INVOICE",
  );
  final TextEditingController _subTitleController = TextEditingController(
    text: "Click to add address or mobile",
  );
  final TextEditingController _taxController = TextEditingController();
  final TextEditingController _advanceController = TextEditingController();
  final OcrService _ocrService = OcrService();

  DateTime _selectedDate = DateTime.now();
  final List<InvoiceItem> _items = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      _items.add(InvoiceItem());
    }
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  void _calculate() {
    setState(() {});
  }

  void _addRow() {
    setState(() {
      _items.add(InvoiceItem());
    });
  }

  void _removeRow(int index) {
    setState(() {
      _items.removeAt(index);
      _calculate();
    });
  }

  Future<void> _scanAndFill() async {
    final text = await _ocrService.scanTextFromCamera();
    if (text != null) {
      _parseAndFillItems(text);
    }
  }

  void _parseAndFillItems(String text) {
    // Simple parser: looks for lines with 3 numbers (W T L)
    final lines = text.split('\n');
    int filledCount = 0;

    for (var line in lines) {
      // Extract numbers
      final numbers = RegExp(
        r'\d+(\.\d+)?',
      ).allMatches(line).map((m) => double.tryParse(m.group(0)!) ?? 0).toList();

      if (numbers.length >= 3) {
        // Assume W, T, L order
        setState(() {
          _items.add(
            InvoiceItem(
              width: numbers[0],
              thickness: numbers[1],
              length: numbers[2],
              quantity: numbers.length > 3 ? numbers[3].toInt() : 1,
            ),
          );
        });
        filledCount++;
      }
    }

    if (filledCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added $filledCount items from scan')),
      );
      _calculate();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No valid measurements found in scan')),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _printPdf() async {
    final pdfData = await PdfGenerator.generateInvoicePdf(
      companyName: _companyController.text,
      subTitle: _subTitleController.text,
      date: _selectedDate,
      items: _items.where((i) => i.cft > 0 || i.amount > 0).toList(),
      taxPercent: double.tryParse(_taxController.text) ?? 0,
      advance: double.tryParse(_advanceController.text) ?? 0,
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdfData);
  }

  @override
  Widget build(BuildContext context) {
    double totalQty = 0;
    double totalCFT = 0;
    double subTotal = 0;

    for (var item in _items) {
      totalQty += item.quantity;
      totalCFT += item.cft;
      subTotal += item.amount;
    }

    double taxPercent = double.tryParse(_taxController.text) ?? 0;
    double taxAmount = subTotal * (taxPercent / 100);
    double grandTotal = subTotal + taxAmount;
    double advance = double.tryParse(_advanceController.text) ?? 0;
    double balance = grandTotal - advance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wood Invoice Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt),
            tooltip: 'Scan Measurements',
            onPressed: _scanAndFill,
          ),
          IconButton(icon: const Icon(Icons.print), onPressed: _printPdf),
        ],
      ),
      body: Column(
        children: [
          // Header Card
          Card(
            margin: const EdgeInsets.all(8.0),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _companyController,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'COMPANY NAME',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  TextField(
                    controller: _subTitleController,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Address/Mobile',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () => _selectDate(context),
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          DateFormat('dd-MMM-yyyy').format(_selectedDate),
                        ),
                      ),
                      const Text(
                        'Formula: W x T x L / 144',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // List Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.blue[50],
            child: const Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '#',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Size (W x T x L)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(
                  width: 50,
                  child: Text(
                    'Qty',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    'CFT',
                    style: TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                ),
                SizedBox(width: 30), // Delete button space
              ],
            ),
          ),

          // List
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: InvoiceRow(
                    key: ValueKey(
                      _items[index],
                    ), // Use object identity or a unique ID if available
                    index: index,
                    item: _items[index],
                    onChanged: _calculate,
                    onDelete: () => _removeRow(index),
                  ),
                );
              },
            ),
          ),

          // Footer / Totals
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Items: ${totalQty.toInt()}'),
                    Text(
                      'Total CFT: ${totalCFT.toStringAsFixed(3)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const Divider(),
                _buildSummaryRow('Subtotal', subTotal.toStringAsFixed(2)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tax %:'),
                    SizedBox(
                      width: 60,
                      child: TextField(
                        controller: _taxController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculate(),
                        decoration: const InputDecoration(isDense: true),
                      ),
                    ),
                    Text(taxAmount.toStringAsFixed(2)),
                  ],
                ),
                const Divider(),
                _buildSummaryRow(
                  'Grand Total',
                  grandTotal.toStringAsFixed(2),
                  isBold: true,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Advance:'),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _advanceController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _calculate(),
                        decoration: const InputDecoration(isDense: true),
                      ),
                    ),
                  ],
                ),
                _buildSummaryRow(
                  'Balance',
                  balance.toStringAsFixed(2),
                  isBold: true,
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addRow,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class InvoiceRow extends StatefulWidget {
  final int index;
  final InvoiceItem item;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  const InvoiceRow({
    super.key,
    required this.index,
    required this.item,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  State<InvoiceRow> createState() => _InvoiceRowState();
}

class _InvoiceRowState extends State<InvoiceRow> {
  late TextEditingController _widthController;
  late TextEditingController _thickController;
  late TextEditingController _lengthController;
  late TextEditingController _qtyController;
  late TextEditingController _rateController;

  @override
  void initState() {
    super.initState();
    _widthController = TextEditingController(
      text: widget.item.width == 0 ? '' : widget.item.width.toString(),
    );
    _thickController = TextEditingController(
      text: widget.item.thickness == 0 ? '' : widget.item.thickness.toString(),
    );
    _lengthController = TextEditingController(
      text: widget.item.length == 0 ? '' : widget.item.length.toString(),
    );
    _qtyController = TextEditingController(
      text: widget.item.quantity.toString(),
    );
    _rateController = TextEditingController(
      text: widget.item.rate == 0 ? '' : widget.item.rate.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant InvoiceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item != oldWidget.item) {
      // If the item object itself changed (unlikely with current logic, but possible if list reordered)
      // Or if values changed externally (e.g. OCR)
      // We need to check if values match controllers
      if (double.tryParse(_widthController.text) != widget.item.width) {
        _widthController.text = widget.item.width == 0
            ? ''
            : widget.item.width.toString();
      }
      if (double.tryParse(_thickController.text) != widget.item.thickness) {
        _thickController.text = widget.item.thickness == 0
            ? ''
            : widget.item.thickness.toString();
      }
      if (double.tryParse(_lengthController.text) != widget.item.length) {
        _lengthController.text = widget.item.length == 0
            ? ''
            : widget.item.length.toString();
      }
      if (int.tryParse(_qtyController.text) != widget.item.quantity) {
        _qtyController.text = widget.item.quantity.toString();
      }
      if (double.tryParse(_rateController.text) != widget.item.rate) {
        _rateController.text = widget.item.rate == 0
            ? ''
            : widget.item.rate.toString();
      }
    }
  }

  @override
  void dispose() {
    _widthController.dispose();
    _thickController.dispose();
    _lengthController.dispose();
    _qtyController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      key: PageStorageKey(widget.index),
      initiallyExpanded:
          widget.item.width == 0 &&
          widget.item.length == 0, // Auto expand empty rows
      title: Row(
        children: [
          SizedBox(width: 20, child: Text('${widget.index + 1}')),
          Expanded(
            child: Text(
              '${widget.item.width}" x ${widget.item.thickness}" x ${widget.item.length}\'',
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text('${widget.item.quantity}', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 60,
            child: Text(
              widget.item.cft.toStringAsFixed(2),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red, size: 20),
        onPressed: widget.onDelete,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  _buildInput(
                    _widthController,
                    'Width (In)',
                    (val) => widget.item.width = val,
                  ),
                  _buildInput(
                    _thickController,
                    'Thick (In)',
                    (val) => widget.item.thickness = val,
                  ),
                  _buildInput(
                    _lengthController,
                    'Len (Ft)',
                    (val) => widget.item.length = val,
                  ),
                ],
              ),
              Row(
                children: [
                  _buildInput(
                    _qtyController,
                    'Qty',
                    (val) => widget.item.quantity = val.toInt(),
                  ),
                  _buildInput(
                    _rateController,
                    'Rate',
                    (val) => widget.item.rate = val,
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.grey[100],
                      child: Column(
                        children: [
                          const Text('Amount', style: TextStyle(fontSize: 10)),
                          Text(
                            widget.item.amount.toStringAsFixed(2),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInput(
    TextEditingController controller,
    String label,
    Function(double) onUpdate,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 4,
            ),
          ),
          onChanged: (val) {
            double v = double.tryParse(val) ?? 0;
            onUpdate(v);
            widget.onChanged();
          },
        ),
      ),
    );
  }
}
