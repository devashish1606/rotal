import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';

import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';

class PrinterSearchAnimation extends StatefulWidget {
  const PrinterSearchAnimation({super.key});

  @override
  _PrinterSearchAnimationState createState() => _PrinterSearchAnimationState();
}

class _PrinterSearchAnimationState extends State<PrinterSearchAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: Colors.black.withOpacity(0.5),
          child: Center(
            child: Container(
              width: 200,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RotationTransition(
                    turns: _controller,
                    child: Icon(Icons.bluetooth_searching, size: 40, color: Colors.blue[700]),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.searchingPrinter,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}