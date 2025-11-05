import 'package:flutter/material.dart';

class DownloadCalculatorScreen extends StatefulWidget {
  const DownloadCalculatorScreen({super.key});

  @override
  State<DownloadCalculatorScreen> createState() => _DownloadCalculatorScreenState();
}

class _DownloadCalculatorScreenState extends State<DownloadCalculatorScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController speedController = TextEditingController();
  final TextEditingController sizeController = TextEditingController();

  String speedUnit = 'MB/s';
  String sizeUnit = 'GB';
  double? totalSeconds;
  bool showResult = false;

  final List<String> speedUnits = ['KB/s', 'MB/s'];
  final List<String> sizeUnits = ['MB', 'GB', 'TB'];

  late final AnimationController _controller;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  void calculateDownloadTime() {
    FocusScope.of(context).unfocus();
    
    double? speed = double.tryParse(speedController.text);
    double? size = double.tryParse(sizeController.text);

    if (speed == null || size == null || speed <= 0 || size <= 0) {
      setState(() => showResult = false);
      return;
    }

    double sizeInMB = size;
    if (sizeUnit == 'GB') sizeInMB *= 1024;
    if (sizeUnit == 'TB') sizeInMB *= 1024 * 1024;

    double speedInMBs = speed;
    if (speedUnit == 'KB/s') speedInMBs /= 1024;

    setState(() {
      totalSeconds = sizeInMB / speedInMBs;
      showResult = true;
    });

    _controller.forward(from: 0);
  }

  void clearAll() {
    speedController.clear();
    sizeController.clear();
    setState(() {
      showResult = false;
      totalSeconds = null;
    });
    
    // Focus on the first input after clearing
    FocusScope.of(context).requestFocus(FocusNode());
    Future.delayed(const Duration(milliseconds: 100), () {
      FocusScope.of(context).requestFocus(FocusNode());
    });
  }

  String formatTime(double seconds) {
    int sec = seconds.round();
    int minutes = sec ~/ 60;
    int hours = minutes ~/ 60;
    int days = hours ~/ 24;

    int remSec = sec % 60;
    int remMin = minutes % 60;
    int remHours = hours % 24;

    List<TextSpan> spans = [];
    
    spans.add(TextSpan(text: "$sec seconds"));

    if (minutes > 0) {
      spans.add(TextSpan(
        text: "\nwhich is\n",
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
      ));
      spans.add(TextSpan(text: "$minutes minutes and $remSec seconds"));
    }
    if (hours > 0) {
      spans.add(TextSpan(
        text: "\nwhich is\n",
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
      ));
      spans.add(TextSpan(text: "$hours hours and $remMin minutes"));
    }
    if (days > 0) {
      spans.add(TextSpan(
        text: "\nwhich is\n",
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
      ));
      spans.add(TextSpan(text: "$days days and $remHours hours"));
    }

    return ''; // Not used anymore, we return spans
  }

  List<TextSpan> formatTimeSpans(double seconds) {
    int sec = seconds.round();
    int minutes = sec ~/ 60;
    int hours = minutes ~/ 60;
    int days = hours ~/ 24;

    int remSec = sec % 60;
    int remMin = minutes % 60;
    int remHours = hours % 24;

    List<TextSpan> spans = [];
    
    spans.add(const TextSpan(text: ""));
    spans.add(TextSpan(text: "$sec seconds"));

    if (minutes > 0) {
      spans.add(TextSpan(
        text: "\nwhich is\n",
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
      ));
      spans.add(TextSpan(text: "$minutes minutes and $remSec seconds"));
    }
    if (hours > 0) {
      spans.add(TextSpan(
        text: "\nwhich is\n",
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
      ));
      spans.add(TextSpan(text: "$hours hours and $remMin minutes"));
    }
    if (days > 0) {
      spans.add(TextSpan(
        text: "\nwhich is\n",
        style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16),
      ));
      spans.add(TextSpan(text: "$days days and $remHours hours"));
    }

    return spans;
  }

  Widget _buildInputCard({
    required String title,
    required IconData icon,
    required TextEditingController controller,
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
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                    underline: const SizedBox(),
                    borderRadius: BorderRadius.circular(16),
                    onChanged: onUnitChanged,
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

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    required IconData icon,
    bool isPrimary = true,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Container(
          width: double.infinity,
          height: 85,
          decoration: BoxDecoration(
            gradient: isPrimary
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1a2332), Color(0xFF121C2E)],
                  )
                : null,
            color: isPrimary ? null : const Color.fromARGB(104, 255, 1, 1).withOpacity(0.075),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 28, color: Colors.white.withOpacity(0.8)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      height: 1.1,
                    ),
                  ),
                ),
                Icon(Icons.navigate_next_rounded,
                    size: 22, color: Colors.white.withOpacity(0.4)),
              ],
            ),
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
                Text(
                  'Download Time Calculator',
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
                  'Calculate how long your downloads will take',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 12),
                _buildInputCard(
                  title: 'Download Speed',
                  icon: Icons.speed_rounded,
                  controller: speedController,
                  unit: speedUnit,
                  units: speedUnits,
                  onUnitChanged: (val) => setState(() => speedUnit = val!),
                ),
                const SizedBox(height: 10),
                _buildInputCard(
                  title: 'File Size',
                  icon: Icons.insert_drive_file_rounded,
                  controller: sizeController,
                  unit: sizeUnit,
                  units: sizeUnits,
                  onUnitChanged: (val) => setState(() => sizeUnit = val!),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: _buildActionButton(
                        label: 'Calculate',
                        icon: Icons.calculate_rounded,
                        onPressed: calculateDownloadTime,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: _buildActionButton(
                        label: '',
                        icon: Icons.clear_rounded,
                        onPressed: clearAll,
                        isPrimary: false,                                             
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 800),
                  child: showResult && totalSeconds != null
                      ? FadeTransition(
                          opacity: _fadeAnim,
                          child: SlideTransition(
                            position: _slideAnim,
                            child: Container(
                              width: double.infinity,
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: const Icon(Icons.access_time_rounded,
                                            size: 36, color: Colors.white),
                                      ),
                                      const SizedBox(width: 14),
                                      const Text(
                                        'Estimated Time',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "To download ${sizeController.text}${sizeUnit} at ${speedController.text}${speedUnit}:",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        height: 1.55,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      children: formatTimeSpans(totalSeconds!),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}