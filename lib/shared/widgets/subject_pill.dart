import 'package:flutter/material.dart';

class SubjectPill extends StatelessWidget {
  final String subject;

  const SubjectPill({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final isMaths = subject == 'Maths';
    final isHindi = subject == 'Hindi';
    final isEVS = subject == 'EVS';

    final bgColor = isMaths
        ? const Color(0xFFE8F0FE)
        : isHindi
        ? const Color(0xFFFCE8E6)
        : isEVS
        ? const Color(0xFFE6F4EA)
        : const Color(0xFFF0E4CC);

    final textColor = isMaths
        ? const Color(0xFF1A73E8)
        : isHindi
        ? const Color(0xFFD93025)
        : isEVS
        ? const Color(0xFF137333)
        : const Color(0xFF1B3A5C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        subject,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }
}
