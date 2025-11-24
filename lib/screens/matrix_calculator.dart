import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/matrix_entry.dart';

class MatrixCalculator extends StatefulWidget {
  const MatrixCalculator({super.key});

  @override
  State<MatrixCalculator> createState() => _MatrixCalculatorState();
}

class _MatrixCalculatorState extends State<MatrixCalculator> {
  final TextEditingController _reportNameController = TextEditingController();
  final TextEditingController _thicknessController = TextEditingController(
    text: "1.0",
  );

  // Speech to text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _currentLocaleId = 'en_US'; // Default to English

  // Map to store quantities: "WxL" -> quantity
  final Map<String, int> _matrixData = {};

  final List<int> _widths = List.generate(20, (index) => index + 1);
  final List<double> _lengths = [];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    // Generate lengths: 3.0 to 20.0 in 0.25 steps
    for (double i = 3.0; i <= 20.0; i += 0.25) {
      _lengths.add(i);
    }
  }

  double get _thickness => double.tryParse(_thicknessController.text) ?? 1.0;

  double _calculateCFT(double width, double length, int qty) {
    return (width * _thickness * length * qty) / 144;
  }

  double get _grandTotalCFT {
    double total = 0;
    _matrixData.forEach((key, qty) {
      final parts = key.split('x');
      final w = double.parse(parts[0]);
      final l = double.parse(parts[1]);
      total += _calculateCFT(w, l, qty);
    });
    return total;
  }

  Future<void> _saveReport() async {
    if (_matrixData.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Matrix is empty!')));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('matrix_reports') ?? [];

    final entry = MatrixEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _reportNameController.text.isEmpty
          ? 'Report $_thickness"'
          : _reportNameController.text,
      thickness: _thickness,
      totalCFT: _grandTotalCFT,
      details: jsonEncode(_matrixData),
      date: DateTime.now(),
    );

    savedList.add(jsonEncode(entry.toJson()));
    await prefs.setStringList('matrix_reports', savedList);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Report Saved!')));
    _clearMatrix();
  }

  void _clearMatrix() {
    setState(() {
      _matrixData.clear();
      _reportNameController.clear();
    });
  }

  void _listen(
    TextEditingController controller,
    StateSetter setStateDialog,
  ) async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
            setStateDialog(() => _isListening = false);
          }
        },
        onError: (val) => setStateDialog(() => _isListening = false),
      );
      if (available) {
        setStateDialog(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            setStateDialog(() {
              String text = val.recognizedWords;
              // Extract digits if present
              final number = RegExp(r'\d+').stringMatch(text);
              if (number != null) {
                controller.text = number;
              }
            });
          },
          localeId: _currentLocaleId,
        );
      }
    } else {
      setStateDialog(() => _isListening = false);
      _speech.stop();
    }
  }

  void _editCell(int w, double l) {
    final key = '${w}x$l';
    final currentQty = _matrixData[key] ?? 0;
    final controller = TextEditingController(
      text: currentQty > 0 ? currentQty.toString() : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Edit Qty for $w" x $l\''),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    onSubmitted: (_) {
                      _saveCell(key, controller.text);
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DropdownButton<String>(
                        value: _currentLocaleId,
                        items: const [
                          DropdownMenuItem(
                            value: 'en_US',
                            child: Text('English'),
                          ),
                          DropdownMenuItem(
                            value: 'gu_IN',
                            child: Text('Gujarati'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setStateDialog(() => _currentLocaleId = val);
                          }
                        },
                      ),
                      FloatingActionButton.small(
                        onPressed: () => _listen(controller, setStateDialog),
                        backgroundColor: _isListening
                            ? Colors.red
                            : Colors.blue,
                        child: Icon(
                          _isListening ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _saveCell(key, controller.text);
                    Navigator.pop(context);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _saveCell(String key, String value) {
    final newQty = int.tryParse(value) ?? 0;
    setState(() {
      if (newQty > 0) {
        _matrixData[key] = newQty;
      } else {
        _matrixData.remove(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wood Volume Matrix'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveReport),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _reportNameController,
                    decoration: const InputDecoration(
                      labelText: 'Report Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _thicknessController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Thickness (T)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: const FixedColumnWidth(60),
                  border: TableBorder.all(color: Colors.grey[300]!),
                  children: [
                    // Header Row
                    TableRow(
                      decoration: BoxDecoration(color: Colors.blue[100]),
                      children: [
                        const TableCell(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                'W \\ L',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                        ..._lengths.map(
                          (l) => TableCell(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  '$l\'',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Data Rows
                    ..._widths.map((w) {
                      return TableRow(
                        children: [
                          TableCell(
                            verticalAlignment:
                                TableCellVerticalAlignment.middle,
                            child: Container(
                              color: Colors.grey[200],
                              padding: const EdgeInsets.all(8.0),
                              child: Center(
                                child: Text(
                                  '$w"',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ..._lengths.map((l) {
                            final key = '${w}x$l';
                            final qty = _matrixData[key] ?? 0;
                            return TableCell(
                              child: InkWell(
                                onTap: () => _editCell(w, l),
                                child: Container(
                                  height: 40,
                                  alignment: Alignment.center,
                                  color: qty > 0 ? Colors.green[100] : null,
                                  child: Text(
                                    qty > 0 ? qty.toString() : '',
                                    style: TextStyle(
                                      fontWeight: qty > 0
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Grand Total CFT: ${_grandTotalCFT.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: _clearMatrix,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
