import 'package:flutter/material.dart';

class CardBack extends StatelessWidget {
  const CardBack({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF1C004F),
        border: Border.all(color: const Color(0xFFAAAAAA), width: 2),
      ),
      child: const Text(
        '?',
        style: TextStyle(
          fontFamily: 'JosefinSlab',
          fontSize: 120,
          color: Colors.white,
        ),
      ),
    );
  }
}
