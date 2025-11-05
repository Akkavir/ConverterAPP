import 'package:flutter/material.dart';

class UtilityButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onPressed;

  const UtilityButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 30, color: Colors.white),
      label: Text(
        title,
        style: const TextStyle(fontSize: 22, color: Colors.white),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 25),
        backgroundColor: Colors.indigoAccent.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        minimumSize: const Size(double.infinity, 70),
      ),
      onPressed: onPressed,
    );
  }
}
