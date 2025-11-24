import 'package:flutter/material.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  String _selectedCategory = 'Length';
  String _fromUnit = 'Meter';
  String _toUnit = 'Feet';
  double _inputValue = 0;
  double _resultValue = 0;

  final Map<String, Map<String, double>> _conversions = {
    'Length': {
      'Meter': 1.0,
      'Centimeter': 0.01,
      'Millimeter': 0.001,
      'Kilometer': 1000.0,
      'Inch': 0.0254,
      'Feet': 0.3048,
      'Yard': 0.9144,
      'Mile': 1609.34,
    },
    'Weight': {
      'Kilogram': 1.0,
      'Gram': 0.001,
      'Milligram': 0.000001,
      'Pound': 0.453592,
      'Ounce': 0.0283495,
      'Ton': 1000.0,
    },
    'Volume': {
      'Cubic Meter': 1.0,
      'Liter': 0.001,
      'Milliliter': 0.000001,
      'Gallon (US)': 0.00378541,
      'Cubic Foot': 0.0283168,
      'Cubic Inch': 0.0000163871,
    },
    'Area': {
      'Square Meter': 1.0,
      'Square Foot': 0.092903,
      'Square Inch': 0.00064516,
      'Acre': 4046.86,
      'Hectare': 10000.0,
    },
  };

  void _convert() {
    setState(() {
      double fromFactor = _conversions[_selectedCategory]![_fromUnit]!;
      double toFactor = _conversions[_selectedCategory]![_toUnit]!;
      // Convert to base unit then to target unit
      // Base unit is the one with factor 1.0 (e.g. Meter)
      // Value in Base = Input * FactorOfInput
      // Wait, my factors are "Value in Base". e.g. 1km = 1000m.
      // So Input(km) * 1000 = Value(m).
      // Then Value(m) / FactorOfTarget = Output.

      double valueInBase = _inputValue * fromFactor;
      _resultValue = valueInBase / toFactor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Universal Converter')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Category Selector
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _conversions.keys.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                  _fromUnit = _conversions[_selectedCategory]!.keys.first;
                  _toUnit = _conversions[_selectedCategory]!.keys.elementAt(1);
                  _convert();
                });
              },
            ),
            const SizedBox(height: 20),

            // Input
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Value',
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  _inputValue = double.tryParse(val) ?? 0;
                  _convert();
                });
              },
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _fromUnit,
                    decoration: const InputDecoration(
                      labelText: 'From',
                      border: OutlineInputBorder(),
                    ),
                    items: _conversions[_selectedCategory]!.keys.map((
                      String unit,
                    ) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _fromUnit = val!;
                        _convert();
                      });
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Icon(Icons.arrow_forward),
                ),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _toUnit,
                    decoration: const InputDecoration(
                      labelText: 'To',
                      border: OutlineInputBorder(),
                    ),
                    items: _conversions[_selectedCategory]!.keys.map((
                      String unit,
                    ) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _toUnit = val!;
                        _convert();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Result
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text('Result', style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 10),
                    Text(
                      _resultValue.toStringAsFixed(4),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    Text(_toUnit),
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
