import 'dart:io';
import 'package:flutter/material.dart';
import 'package:my_desktop_app/features/convert/data/history_item.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

// ─── Theme constants (shared with convert_page.dart) ─────────────────────────

class _DM {
  static const surface     = Color(0xFF16161E);
  static const surfaceAlt  = Color(0xFF1D1D28);
  static const border      = Color(0xFF2B2B3C);
  static const borderHover = Color(0xFF3E3E56);
  static const accent      = Color(0xFFF5A623);
  static const accentSoft  = Color(0x1FF5A623);
  static const textPrimary   = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF9898B8);
  static const textMuted     = Color(0xFF5A5A78);
  static const error     = Color(0xFFE05252);
}

// ─── File filter ──────────────────────────────────────────────────────────────

enum FileFilter { all, pdf, docx, pptx, rtf, html, txt }

extension _FileFilterExt on FileFilter {
  String get label {
    switch (this) {
      case FileFilter.all:  return 'All';
      case FileFilter.pdf:  return 'PDF';
      case FileFilter.docx: return 'DOCX';
      case FileFilter.pptx: return 'PPTX';
      case FileFilter.rtf:  return 'RTF';
      case FileFilter.html: return 'HTML';
      case FileFilter.txt:  return 'TXT';
    }
  }

  String? get extension {
    if (this == FileFilter.all) return null;
    return '.${label.toLowerCase()}';
  }
}

// ─── HistoryPage ──────────────────────────────────────────────────────────────

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<HistoryItem> _allFiles = [];
  FileFilter _selectedFilter = FileFilter.all;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => _isLoading = true);
    final files = await ConversionStorage.getHistory();
    if (mounted) {
      setState(() {
        _allFiles = files;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteFile(HistoryItem file) async {
    await ConversionStorage.delete(file);
    await _loadFiles();
  }

  List<HistoryItem> get _filteredFiles {
    final ext = _selectedFilter.extension;
    if (ext == null) return _allFiles;
    return _allFiles
        .where((f) => p.extension(f.fileName).toLowerCase() == ext)
        .toList();
  }

  Future<void> _confirmDelete(HistoryItem file) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _DM.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _DM.border),
        ),
        title: const Text(
          'Delete file?',
          style: TextStyle(
            color: _DM.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'This will permanently remove "${file.fileName}" from history.',
          style: const TextStyle(
            color: _DM.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(foregroundColor: _DM.textSecondary),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _DM.error,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) await _deleteFile(file);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final files = _filteredFiles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header + filter bar
        Padding(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'History',
                style: TextStyle(
                  color: _DM.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_allFiles.length} converted ${_allFiles.length == 1 ? 'file' : 'files'}',
                style: const TextStyle(
                  color: _DM.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: FileFilter.values.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterChip(
                        label: filter.label,
                        selected: isSelected,
                        onTap: () =>
                            setState(() => _selectedFilter = filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: _DM.border, height: 1),
            ],
          ),
        ),

        // List
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: _DM.accent,
                    strokeWidth: 2,
                  ),
                )
              : files.isEmpty
                  ? _EmptyState(filtered: _selectedFilter != FileFilter.all)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
                      itemCount: files.length,
                      itemBuilder: (_, i) => _HistoryRow(
                        file: files[i],
                        onOpen: () => OpenFilex.open(files[i].fullPath),
                        onReveal: () =>
                            ConversionStorage.openFolder(files[i].fullPath),
                        onDelete: () => _confirmDelete(files[i]),
                      ),
                    ),
        ),
      ],
    );
  }
}

// ─── Filter chip ──────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? _DM.accentSoft : _DM.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? _DM.accent : _DM.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? _DM.accent : _DM.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

// ─── History row ──────────────────────────────────────────────────────────────

class _HistoryRow extends StatefulWidget {
  final HistoryItem file;
  final VoidCallback onOpen;
  final VoidCallback onReveal;
  final VoidCallback onDelete;

  const _HistoryRow({
    required this.file,
    required this.onOpen,
    required this.onReveal,
    required this.onDelete,
  });

  @override
  State<_HistoryRow> createState() => _HistoryRowState();
}

class _HistoryRowState extends State<_HistoryRow> {
  bool _hovered = false;

  IconData get _fileIcon {
    switch (p.extension(widget.file.fileName).toLowerCase()) {
      case '.pdf':  return Icons.picture_as_pdf_rounded;
      case '.docx': return Icons.article_rounded;
      case '.pptx': return Icons.slideshow_rounded;
      case '.xlsx': return Icons.table_chart_rounded;
      case '.html': return Icons.code_rounded;
      default:      return Icons.insert_drive_file_rounded;
    }
  }

  Color get _fileColor {
    switch (p.extension(widget.file.fileName).toLowerCase()) {
      case '.pdf':  return const Color(0xFFE05252);
      case '.docx': return const Color(0xFF4A90D9);
      case '.pptx': return const Color(0xFFE8834A);
      case '.xlsx': return const Color(0xFF22C97A);
      case '.html': return const Color(0xFFF5A623);
      default:      return _DM.textMuted;
    }
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inSeconds < 60)  return 'Just now';
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)    return '${diff.inHours}h ago';
    if (diff.inDays == 1)     return 'Yesterday';
    if (diff.inDays < 7)      return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    DateTime? modified;
    try {
      modified = File(widget.file.fullPath).lastModifiedSync();
    } catch (_) {}

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onOpen,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _hovered ? _DM.surfaceAlt : _DM.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _hovered ? _DM.borderHover : _DM.border,
            ),
          ),
          child: Row(
            children: [
              // File type icon
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _fileColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_fileIcon, color: _fileColor, size: 18),
              ),
              const SizedBox(width: 14),

              // File info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.file.fileName,
                      style: const TextStyle(
                        color: _DM.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      modified != null
                          ? '${_formatDate(modified.toLocal())}  ·  ${p.dirname(widget.file.fullPath)}'
                          : p.dirname(widget.file.fullPath),
                      style: const TextStyle(
                        color: _DM.textMuted,
                        fontSize: 11,
                        height: 1.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Actions (visible on hover)
              AnimatedOpacity(
                opacity: _hovered ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ActionButton(
                      icon: Icons.folder_open_rounded,
                      tooltip: 'Reveal in Finder',
                      onPressed: widget.onReveal,
                    ),
                    const SizedBox(width: 4),
                    _ActionButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: 'Delete',
                      color: _DM.error,
                      onPressed: widget.onDelete,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Action button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = _DM.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 600),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _DM.border),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool filtered;

  const _EmptyState({required this.filtered});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            filtered
                ? Icons.filter_list_off_rounded
                : Icons.history_rounded,
            size: 40,
            color: _DM.textMuted,
          ),
          const SizedBox(height: 14),
          Text(
            filtered ? 'No files match this filter' : 'No converted files yet',
            style: const TextStyle(
              color: _DM.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            filtered
                ? 'Try selecting a different format'
                : 'Converted files will appear here',
            style: const TextStyle(
              color: _DM.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}