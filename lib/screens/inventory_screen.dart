import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/inventory_item.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<InventoryItem> _inventory = [];
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  Future<void> _loadInventory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('inventory_items') ?? [];
    setState(() {
      _inventory = list
          .map((item) => InventoryItem.fromJson(jsonDecode(item)))
          .toList();
    });
  }

  Future<void> _saveInventory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _inventory.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('inventory_items', list);
  }

  void _addItem() {
    String name = '';
    int quantity = 0;
    double reorderLevel = 10;
    String category = 'General';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Inventory Item'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Item Name'),
                  validator: (val) => val!.isEmpty ? 'Required' : null,
                  onChanged: (val) => name = val,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  keyboardType: TextInputType.number,
                  validator: (val) => val!.isEmpty ? 'Required' : null,
                  onChanged: (val) => quantity = int.tryParse(val) ?? 0,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Reorder Level'),
                  keyboardType: TextInputType.number,
                  initialValue: '10',
                  onChanged: (val) => reorderLevel = double.tryParse(val) ?? 10,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Category'),
                  initialValue: 'General',
                  onChanged: (val) => category = val,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                setState(() {
                  _inventory.add(
                    InventoryItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      quantity: quantity,
                      reorderLevel: reorderLevel,
                      category: category,
                      lastUpdated: DateTime.now(),
                    ),
                  );
                });
                _saveInventory();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _updateQuantity(int index, int change) {
    setState(() {
      _inventory[index].quantity += change;
      _inventory[index].lastUpdated = DateTime.now();
    });
    _saveInventory();
  }

  void _deleteItem(int index) {
    setState(() {
      _inventory.removeAt(index);
    });
    _saveInventory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Management')),
      body: _inventory.isEmpty
          ? const Center(child: Text('No items in inventory'))
          : ListView.builder(
              itemCount: _inventory.length,
              itemBuilder: (context, index) {
                final item = _inventory[index];
                final isLowStock = item.quantity <= item.reorderLevel;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isLowStock ? Colors.red : Colors.green,
                      child: Text(
                        item.name[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Category: ${item.category} | Stock: ${item.quantity}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => _updateQuantity(index, -1),
                        ),
                        Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _updateQuantity(index, 1),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed: () => _deleteItem(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
    );
  }
}
