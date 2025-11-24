import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../models/matrix_entry.dart';
import '../utils/pdf_generator.dart';

class SavedReports extends StatefulWidget {
  const SavedReports({super.key});

  @override
  State<SavedReports> createState() => _SavedReportsState();
}

class _SavedReportsState extends State<SavedReports> {
  List<MatrixEntry> _reports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('matrix_reports') ?? [];
    setState(() {
      _reports = list
          .map((item) => MatrixEntry.fromJson(jsonDecode(item)))
          .toList();
    });
  }

  Future<void> _deleteReport(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('matrix_reports') ?? [];
    list.removeAt(index);
    await prefs.setStringList('matrix_reports', list);
    _loadReports();
  }

  Future<void> _clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('matrix_reports');
    _loadReports();
  }

  Future<void> _printPdf() async {
    if (_reports.isEmpty) return;
    final pdfData = await PdfGenerator.generateMatrixReportPdf(_reports);
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdfData);
  }

  void _showDetails(MatrixEntry entry) {
    Map<String, dynamic> data = jsonDecode(entry.details);
    // Sort keys or process data for display
    // data is "WxL": qty

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.name),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Thickness: ${entry.thickness}"'),
              Text('Total CFT: ${entry.totalCFT.toStringAsFixed(2)}'),
              const Divider(),
              ...data.entries.map((e) {
                return Text('${e.key}": ${e.value} Nos');
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Reports'),
        actions: [
          IconButton(icon: const Icon(Icons.print), onPressed: _printPdf),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearAll,
          ),
        ],
      ),
      body: _reports.isEmpty
          ? const Center(child: Text('No saved reports'))
          : ListView.builder(
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                return Dismissible(
                  key: Key(report.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) => _deleteReport(index),
                  child: ListTile(
                    title: Text(report.name),
                    subtitle: Text(
                      'T: ${report.thickness}" | CFT: ${report.totalCFT.toStringAsFixed(2)} | ${DateFormat('dd-MMM').format(report.date)}',
                    ),
                    onTap: () => _showDetails(report),
                  ),
                );
              },
            ),
    );
  }
}
