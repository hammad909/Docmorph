import 'package:flutter/material.dart';
import 'package:my_desktop_app/features/view/home/convert_page.dart';
import 'package:my_desktop_app/features/view/home/history_page.dart';
import 'package:my_desktop_app/features/view/home/merge_page.dart';
import 'package:my_desktop_app/features/view/home/settings_page.dart';
import 'package:my_desktop_app/features/view/home/split_page.dart';

// ─── Theme constants ──────────────────────────────────────────────────────────

class _DM {
  static const background    = Color(0xFF0E0E12);
  static const surface       = Color(0xFF16161E);
  static const surfaceAlt    = Color(0xFF1D1D28);
  static const border        = Color(0xFF2B2B3C);
  static const accent        = Color(0xFFF5A623);
  static const accentSoft    = Color(0x1FF5A623);
  static const textPrimary   = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF9898B8);
  static const textMuted     = Color(0xFF5A5A78);
}

// ─── Nav item model ───────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final IconData iconSelected;
  final String label;

  const _NavItem({
    required this.icon,
    required this.iconSelected,
    required this.label,
  });
}

const _navItems = [
  _NavItem(
    icon: Icons.swap_horiz_rounded,
    iconSelected: Icons.swap_horiz_rounded,
    label: 'Convert',
  ),
  _NavItem(
    icon: Icons.merge_rounded,
    iconSelected: Icons.merge_rounded,
    label: 'Merge',
  ),
  _NavItem(
    icon: Icons.call_split_rounded,
    iconSelected: Icons.call_split_rounded,
    label: 'Split',
  ),
  _NavItem(
    icon: Icons.history_rounded,
    iconSelected: Icons.history_rounded,
    label: 'History',
  ),
  _NavItem(
    icon: Icons.settings_outlined,
    iconSelected: Icons.settings_rounded,
    label: 'Settings',
  ),
];

// ─── HomePage ─────────────────────────────────────────────────────────────────

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const _pages = [
    ConvertPage(),
    MergeDetails(),
    SplitDetails(),
    HistoryPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _DM.background,
      body: Row(
        children: [
          _Sidebar(
            selectedIndex: _selectedIndex,
            onSelect: (i) => setState(() => _selectedIndex = i),
            onHelp: () => _showHelp(context),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _DM.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _DM.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: _pages[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: _DM.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _DM.border),
        ),
        child: SizedBox(
          width: 500,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Help & Instructions',
                  style: TextStyle(
                    color: _DM.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 24),
                const _HelpSection(
                  title: 'Convert Files',
                  items: [
                    'Choose a conversion type (e.g. PDF → Word)',
                    'Select a file from your computer',
                    'Click Convert & Save to download the result',
                  ],
                ),
                const SizedBox(height: 20),
                const _HelpSection(
                  title: 'Merge & Split',
                  items: [
                    'Merge combines multiple PDFs into one document',
                    'Split extracts pages from a PDF into separate files',
                  ],
                ),
                const SizedBox(height: 20),
                const _HelpSection(
                  title: 'History',
                  items: [
                    'All converted files appear in the History tab',
                    'Click any row to reopen the file',
                  ],
                ),
                const SizedBox(height: 28),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: _DM.accent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Sidebar ──────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onSelect;
  final VoidCallback onHelp;

  const _Sidebar({
    required this.selectedIndex,
    required this.onSelect,
    required this.onHelp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: _DM.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App logo
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _DM.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Color(0xFF1A0F00),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'DocMorph',
                  style: TextStyle(
                    color: _DM.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),

          // Nav section label
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'TOOLS',
              style: TextStyle(
                color: _DM.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ),

          // Nav items (Convert, Merge, Split, History)
          for (int i = 0; i < _navItems.length - 1; i++)
            _SidebarItem(
              item: _navItems[i],
              selected: selectedIndex == i,
              onTap: () => onSelect(i),
            ),

          const Spacer(),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(color: _DM.border, height: 1),
          ),
          const SizedBox(height: 8),

          // Settings
          _SidebarItem(
            item: _navItems[4],
            selected: selectedIndex == 4,
            onTap: () => onSelect(4),
          ),

          // Help
          _SidebarItem(
            item: const _NavItem(
              icon: Icons.help_outline_rounded,
              iconSelected: Icons.help_rounded,
              label: 'Help',
            ),
            selected: false,
            onTap: onHelp,
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─── Sidebar item ─────────────────────────────────────────────────────────────

class _SidebarItem extends StatefulWidget {
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            color: widget.selected
                ? _DM.accentSoft
                : _hovered
                    ? _DM.surfaceAlt
                    : Colors.transparent,
          ),
          child: Row(
            children: [
              // Active indicator bar
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 3,
                height: 18,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: widget.selected ? _DM.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(
                widget.selected
                    ? widget.item.iconSelected
                    : widget.item.icon,
                size: 18,
                color: widget.selected
                    ? _DM.accent
                    : _hovered
                        ? _DM.textSecondary
                        : _DM.textMuted,
              ),
              const SizedBox(width: 10),
              Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: widget.selected
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: widget.selected
                      ? _DM.accent
                      : _hovered
                          ? _DM.textSecondary
                          : _DM.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Help section ─────────────────────────────────────────────────────────────

class _HelpSection extends StatelessWidget {
  final String title;
  final List<String> items;

  const _HelpSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _DM.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1, right: 8),
                  child: Icon(
                    Icons.circle,
                    size: 4,
                    color: _DM.textMuted,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: _DM.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}