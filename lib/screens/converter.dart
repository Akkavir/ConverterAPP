import 'package:flutter/material.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController topController = TextEditingController();
  final TextEditingController bottomController = TextEditingController();
  final FocusNode topFocusNode = FocusNode();
  final FocusNode bottomFocusNode = FocusNode();

  String selectedCategory = 'Distance';
  String fromUnit = 'Kilometers';
  String toUnit = 'Miles';

  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  final Map<String, List<String>> unitCategories = {
    'Distance': ['Kilometers', 'Miles', 'Meters', 'Centimeters', 'Feet', 'Inches'],
    'Weight': ['Kilograms', 'Pounds', 'Grams'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
    'Height': ['Feet & Inches', 'Centimeters'],
  };

  final Map<String, IconData> categoryIcons = {
    'Distance': Icons.straighten_rounded,
    'Weight': Icons.fitness_center_rounded,
    'Temperature': Icons.thermostat_rounded,
    'Height': Icons.height_rounded,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    topFocusNode.dispose();
    bottomFocusNode.dispose();
    super.dispose();
  }

  String formatNumber(double value) {
    String result = value.toStringAsFixed(3);
    result = result.replaceAll(RegExp(r'\.?0+$'), '');
    return result;
  }

  double convert(double value, {required bool fromTop}) {
    String from = fromTop ? fromUnit : toUnit;
    String to = fromTop ? toUnit : fromUnit;
    
    if (from == to) return value;
    
    switch (selectedCategory) {
      case 'Distance':
        double meters = value;
        if (from == 'Kilometers') meters = value * 1000;
        if (from == 'Miles') meters = value * 1609.34;
        if (from == 'Centimeters') meters = value / 100;
        if (from == 'Feet') meters = value * 0.3048;
        if (from == 'Inches') meters = value * 0.0254;
        
        if (to == 'Kilometers') return meters / 1000;
        if (to == 'Miles') return meters / 1609.34;
        if (to == 'Centimeters') return meters * 100;
        if (to == 'Feet') return meters / 0.3048;
        if (to == 'Inches') return meters / 0.0254;
        return meters;
        
      case 'Weight':
        double grams = value;
        if (from == 'Kilograms') grams = value * 1000;
        if (from == 'Pounds') grams = value * 453.592;
        
        if (to == 'Kilograms') return grams / 1000;
        if (to == 'Pounds') return grams / 453.592;
        return grams;
        
      case 'Temperature':
        double celsius = value;
        if (from == 'Fahrenheit') celsius = (value - 32) * 5 / 9;
        if (from == 'Kelvin') celsius = value - 273.15;
        
        if (to == 'Fahrenheit') return (celsius * 9 / 5) + 32;
        if (to == 'Kelvin') return celsius + 273.15;
        return celsius;
        
      case 'Height':
        if (from == 'Feet & Inches') {
          final parts = topController.text.split("'");
          if (parts.length == 2) {
            final feet = double.tryParse(parts[0].trim()) ?? 0;
            final inches = double.tryParse(parts[1].trim()) ?? 0;
            final totalInches = (feet * 12) + inches;
            return totalInches * 2.54;
          }
        }
        if (to == 'Feet & Inches') {
          final totalInches = value / 2.54;
          final feet = totalInches ~/ 12;
          final inches = (totalInches % 12).round();
          return double.parse('$feet.$inches');
        }
        return value;
    }
    return value;
  }

  void handleConversion({required bool topToBottom}) {
    FocusScope.of(context).unfocus();
    
    setState(() {
      if (topToBottom) {
        if (selectedCategory == 'Height' && fromUnit == 'Feet & Inches') {
          final result = convert(0, fromTop: true);
          bottomController.text = formatNumber(result);
        } else {
          final val = double.tryParse(topController.text) ?? 0;
          final result = convert(val, fromTop: true);
          if (toUnit == 'Feet & Inches') {
            final feet = result.truncate();
            final inches = ((result - feet) * 10).round();
            bottomController.text = "$feet'$inches";
          } else {
            bottomController.text = formatNumber(result);
          }
        }
      } else {
        if (selectedCategory == 'Height' && toUnit == 'Feet & Inches') {
          final result = convert(0, fromTop: false);
          topController.text = formatNumber(result);
        } else {
          final val = double.tryParse(bottomController.text) ?? 0;
          final result = convert(val, fromTop: false);
          if (fromUnit == 'Feet & Inches') {
            final feet = result.truncate();
            final inches = ((result - feet) * 10).round();
            topController.text = "$feet'$inches";
          } else {
            topController.text = formatNumber(result);
          }
        }
      }
    });
  }

  void clearBoxes() {
    topController.clear();
    bottomController.clear();
    //FocusScope.of(context).requestFocus(topFocusNode);
  }

  void clearAndUpdateState(VoidCallback callback) {
    setState(() {
      callback();
      clearBoxes();
    });
  }

  Widget _buildInputCard({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String unit,
    required List<String> units,
    required ValueChanged<String?> onUnitChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1a2332), Color(0xFF121C2E)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: selectedCategory == 'Height' && unit == 'Feet & Inches' ? "6'0" : '0',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.2)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: DropdownButton<String>(
                    value: unit,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1a2332),
                    icon: Icon(Icons.keyboard_arrow_down_rounded,
                        color: Colors.white.withOpacity(0.4), size: 20),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    underline: const SizedBox(),
                    borderRadius: BorderRadius.circular(16),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        if (label == 'From' && newValue == toUnit) {
                          final otherUnits = units.where((u) => u != newValue).toList();
                          clearAndUpdateState(() {
                            fromUnit = newValue;
                            toUnit = otherUnits.first;
                          });
                        } else if (label == 'To' && newValue == fromUnit) {
                          final otherUnits = units.where((u) => u != newValue).toList();
                          clearAndUpdateState(() {
                            toUnit = newValue;
                            fromUnit = otherUnits.first;
                          });
                        } else {
                          onUnitChanged(newValue);
                        }
                      }
                    },
                    items: units
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ))
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1a2332), Color(0xFF121C2E)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              categoryIcons[selectedCategory],
              size: 36,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: DropdownButton<String>(
              value: selectedCategory,
              isExpanded: true,
              dropdownColor: const Color(0xFF1a2332),
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  color: Colors.white.withOpacity(0.4), size: 24),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
              underline: const SizedBox(),
              borderRadius: BorderRadius.circular(16),
              onChanged: (val) => clearAndUpdateState(() {
                selectedCategory = val!;
                fromUnit = unitCategories[val]!.first;
                toUnit = unitCategories[val]!.last;
              }),
              items: unitCategories.keys
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConversionButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool isCenter = false,
  }) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          width: isCenter ? 70 : 64,
          height: isCenter ? 70 : 64,
          decoration: BoxDecoration(
            gradient: isCenter
                ? null
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1a2332), Color(0xFF121C2E)],
                  ),
            color: isCenter ? Color(0xFF1a2332) : null,
            borderRadius: BorderRadius.circular(isCenter ? 20 : 16),
            border: Border.all(
              color: isCenter
                  ? Colors.redAccent.withOpacity(0.3)
                  : Colors.white.withOpacity(0.1),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: isCenter ? const Color.fromARGB(255, 233, 90, 90) : Colors.white,
            size: isCenter ? 32 : 28,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1625),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Unit Converter',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.25,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Convert between different units instantly',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 48),
                _buildCategorySelector(),
                const SizedBox(height: 24),
                _buildInputCard(
                  label: 'From',
                  controller: topController,
                  focusNode: topFocusNode,
                  unit: fromUnit,
                  units: unitCategories[selectedCategory]!,
                  onUnitChanged: (val) => clearAndUpdateState(() => fromUnit = val!),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildConversionButton(
                      icon: Icons.arrow_downward_rounded,
                      onPressed: () => handleConversion(topToBottom: true),
                    ),
                    const SizedBox(width: 20),
                    _buildConversionButton(
                      icon: Icons.close_rounded,
                      onPressed: clearBoxes,
                      isCenter: true,
                    ),
                    const SizedBox(width: 20),
                    _buildConversionButton(
                      icon: Icons.arrow_upward_rounded,
                      onPressed: () => handleConversion(topToBottom: false),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildInputCard(
                  label: 'To',
                  controller: bottomController,
                  focusNode: bottomFocusNode,
                  unit: toUnit,
                  units: unitCategories[selectedCategory]!,
                  onUnitChanged: (val) => clearAndUpdateState(() => toUnit = val!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}