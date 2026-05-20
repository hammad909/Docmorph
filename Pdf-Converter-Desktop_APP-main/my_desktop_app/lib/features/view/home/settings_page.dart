import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_desktop_app/features/convert/settings/states/setting_provider.dart';
import '../../../core/theme/theme_mode_provider.dart';

// ─── Theme constants ──────────────────────────────────────────────────────────

class _DM {
  static const surface     = Color(0xFF16161E);
  static const surfaceAlt  = Color(0xFF1D1D28);
  static const border      = Color(0xFF2B2B3C);
  static const accent      = Color(0xFFF5A623);
  static const accentSoft  = Color(0x1FF5A623);
  static const textPrimary   = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF9898B8);
  static const textMuted     = Color(0xFF5A5A78);
}

// ─── SettingsPage ─────────────────────────────────────────────────────────────

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final settings  = ref.watch(settingsProvider);
    final notifier  = ref.read(settingsProvider.notifier);
    final themeNotifier = ref.read(themeModeProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              color: _DM.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Manage appearance, conversion behaviour, and notifications',
            style: TextStyle(color: _DM.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: ListView(
              children: [
                // ── Appearance ──────────────────────────────────────────────
                _SettingsSection(
                  title: 'Appearance',
                  children: [
                    _ThemeSelector(
                      current: themeMode,
                      onChanged: (mode) {
                        if (mode == ThemeMode.system) themeNotifier.setSystem();
                        if (mode == ThemeMode.light)  themeNotifier.setLight();
                        if (mode == ThemeMode.dark)   themeNotifier.setDark();
                      },
                    ),
                    const SizedBox(height: 4),
                    _ToggleRow(
                      label: 'Compact mode',
                      subtitle: 'Reduce spacing for a denser layout',
                      value: settings.compactMode,
                      onChanged: (v) => notifier.toggleCompactMode(v),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Conversion ──────────────────────────────────────────────
                _SettingsSection(
                  title: 'Conversion',
                  children: [
                    _ToggleRow(
                      label: 'Auto-open output folder',
                      value: settings.autoOpenFolder,
                      onChanged: (v) => notifier.toggleAutoOpenFolder(v),
                    ),
                    _ToggleRow(
                      label: 'Overwrite existing files',
                      value: settings.overwriteFiles,
                      onChanged: (v) => notifier.toggleOverwriteFiles(v),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── Notifications ───────────────────────────────────────────
                _SettingsSection(
                  title: 'Notifications',
                  children: [
                    _ToggleRow(
                      label: 'Show notifications',
                      subtitle: 'Display alerts on conversion completion',
                      value: settings.showNotifications,
                      onChanged: (v) => notifier.toggleNotifications(v),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ── About ───────────────────────────────────────────────────
                _SettingsSection(
                  title: 'About',
                  children: [
                    _InfoRow(label: 'Application', value: 'DocMorph'),
                    _InfoRow(label: 'Version',     value: '1.0.0'),
                    _InfoRow(label: 'Platform',    value: 'Windows'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Settings section ─────────────────────────────────────────────────────────

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _DM.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _DM.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Text(
              title,
              style: const TextStyle(
                color: _DM.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ),
          const Divider(color: _DM.border, height: 1),
          ...children,
        ],
      ),
    );
  }
}

// ─── Theme selector ───────────────────────────────────────────────────────────

class _ThemeSelector extends StatelessWidget {
  final ThemeMode current;
  final void Function(ThemeMode) onChanged;

  const _ThemeSelector({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme',
                  style: TextStyle(
                    color: _DM.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Choose your preferred colour scheme',
                  style: TextStyle(color: _DM.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          _ThemeToggle(current: current, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  final ThemeMode current;
  final void Function(ThemeMode) onChanged;

  const _ThemeToggle({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = [
      (ThemeMode.system, 'System', Icons.brightness_auto_rounded),
      (ThemeMode.light,  'Light',  Icons.light_mode_rounded),
      (ThemeMode.dark,   'Dark',   Icons.dark_mode_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _DM.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _DM.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final selected = current == opt.$1;
          return GestureDetector(
            onTap: () => onChanged(opt.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: selected ? _DM.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: selected ? _DM.accent.withValues(alpha: 0.4) : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    opt.$3,
                    size: 14,
                    color: selected ? _DM.accent : _DM.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    opt.$2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected ? _DM.accent : _DM.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Toggle row ───────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final void Function(bool) onChanged;

  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 14, 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _DM.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: _DM.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: _DM.accent,
            activeTrackColor: _DM.accentSoft,
            inactiveThumbColor: _DM.textMuted,
            inactiveTrackColor: _DM.surfaceAlt,
          ),
        ],
      ),
    );
  }
}

// ─── Info row ─────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: _DM.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: _DM.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}