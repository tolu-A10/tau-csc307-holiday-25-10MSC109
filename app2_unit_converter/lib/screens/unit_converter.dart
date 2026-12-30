
import 'package:material_ui/material_ui.dart';
import '../utils/conversion_logic.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() =>
      _UnitConverterScreenState();
}

class _UnitConverterScreenState
    extends State<UnitConverterScreen> {
  final TextEditingController valueController =
  TextEditingController();

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  String category = 'Temperature';
  String fromUnit = 'Celsius';
  String toUnit = 'Fahrenheit';

  String result = '';

  final Map<String, List<String>> units = {
    'Temperature': ['Celsius', 'Fahrenheit'],
    'Length': ['Metres', 'Centimetres', 'Feet'],
    'Weight': ['Kilograms', 'Pounds'],
  };

  @override
  void dispose() {
    valueController.dispose();
    super.dispose();
  }

  void changeCategory(String? newCategory) {
    if (newCategory == null) return;

    setState(() {
      category = newCategory;
      fromUnit = units[category]!.first;
      toUnit = units[category]!.last;
      result = '';
    });
  }

  void convert() {
    if (!formKey.currentState!.validate()) return;

    final value = double.parse(valueController.text.trim());

    double convertedValue;

    switch (category) {
      case 'Temperature':
        convertedValue =
            ConversionLogic.convertTemperature(
              value,
              fromUnit,
              toUnit,
            );
        break;

      case 'Length':
        convertedValue = ConversionLogic.convertLength(
          value,
          fromUnit,
          toUnit,
        );
        break;

      case 'Weight':
        convertedValue = ConversionLogic.convertWeight(
          value,
          fromUnit,
          toUnit,
        );
        break;

      default:
        return;
    }

    setState(() {
      result =
      '${value.toString()} $fromUnit = '
          '${convertedValue.toStringAsFixed(2)} $toUnit';
    });
  }

  Widget buildDropdown({
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    required String label,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      items: options.map((unit) {
        return DropdownMenuItem(
          value: unit,
          child: Text(unit),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unit Converter',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Convert different units quickly and easily.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Conversion Category',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: units.keys.map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: changeCategory,
                    ),

                    const SizedBox(height: 20),

                    TextFormField(
                      controller: valueController,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Enter value',
                        hintText: 'Enter a number',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.numbers),
                      ),
                      onChanged: (_) {
                        setState(() {
                          result = '';
                        });
                      },
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Please enter a value';
                        }

                        final number =
                        double.tryParse(value.trim());

                        if (number == null ||
                            !number.isFinite) {
                          return 'Enter a valid number';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    buildDropdown(
                      value: fromUnit,
                      options: units[category]!,
                      label: 'From',
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          fromUnit = value;
                          result = '';
                        });
                      },
                    ),

                    const SizedBox(height: 15),

                    Center(
                      child: IconButton(
                        onPressed: () {
                          setState(() {
                            final temporary = fromUnit;
                            fromUnit = toUnit;
                            toUnit = temporary;
                            result = '';
                          });
                        },
                        icon: const Icon(
                          Icons.swap_vert_circle,
                          size: 35,
                          color: Color(0xFF2457C5),
                        ),
                        tooltip: 'Swap units',
                      ),
                    ),

                    const SizedBox(height: 15),

                    buildDropdown(
                      value: toUnit,
                      options: units[category]!,
                      label: 'To',
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          toUnit = value;
                          result = '';
                        });
                      },
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: convert,
                        icon: const Icon(Icons.calculate),
                        label: const Text('Convert'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          const Color(0xFF2457C5),
                          foregroundColor: Colors.white,
                          padding:
                          const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (result.isNotEmpty) ...[
              const SizedBox(height: 25),

              Card(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        size: 35,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Conversion Result',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        result,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

