import 'package:flutter/material.dart';

class _DM {
  static const border    = Color(0xFF2B2B3C);
  static const accent    = Color(0xFFF5A623);
  static const textMuted = Color(0xFF5A5A78);
}

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
              color: _DM.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: _DM.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Divider(color: _DM.border, height: 1, thickness: 1),
          ),
        ],
      ),
    );
  }
}