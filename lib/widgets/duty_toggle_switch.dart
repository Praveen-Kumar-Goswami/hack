import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';

class DutyToggleSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLoading;

  const DutyToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        FlutterSwitch(
          value: value,
          onToggle: isLoading ? null : onChanged,
          activeColor: const Color(0xFF4CAF50),
          inactiveColor: Colors.grey[300]!,
          activeToggleColor: Colors.white,
          inactiveToggleColor: Colors.white,
          activeIcon: const Icon(
            Icons.check,
            color: Color(0xFF4CAF50),
            size: 20,
          ),
          inactiveIcon: const Icon(
            Icons.close,
            color: Colors.grey,
            size: 20,
          ),
          width: 80,
          height: 40,
          toggleSize: 36,
          borderRadius: 20,
          padding: 2,
        ),
        if (isLoading)
          Positioned(
            child: Container(
              width: 80,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

