import 'package:flutter/material.dart';
import 'package:my_desktop_app/features/convert/models/conversion_option.dart';

// ─── Theme constants ──────────────────────────────────────────────────────────

class _DM {
  static const surface     = Color(0xFF16161E);
  static const surfaceAlt  = Color(0xFF1D1D28);
  static const border      = Color(0xFF2B2B3C);
  static const borderHover = Color(0xFF3E3E56);
  static const accent      = Color(0xFFF5A623);
  static const accentSoft  = Color(0x1FF5A623);
  static const textPrimary   = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF9898B8);
}

// ─── ConversionCard ───────────────────────────────────────────────────────────

class ConversionCard extends StatefulWidget {
  final ConversionOption option;
  final VoidCallback onTap;

  const ConversionCard({
    super.key,
    required this.option,
    required this.onTap,
  });

  @override
  State<ConversionCard> createState() => _ConversionCardState();
}

class _ConversionCardState extends State<ConversionCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _hovered ? _DM.surfaceAlt : _DM.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? _DM.borderHover : _DM.border,
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _hovered ? _DM.accentSoft : _DM.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  widget.option.icon,
                  size: 22,
                  color: _hovered ? _DM.accent : _DM.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.option.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _hovered ? _DM.textPrimary : _DM.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}