import 'dart:io';
import 'package:flutter/material.dart';
import 'package:my_desktop_app/features/convert/data/history_item.dart';
import 'package:my_desktop_app/features/convert/service/file_picker_service.dart';
import 'package:my_desktop_app/features/convert/service/merge_service.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:reorderables/reorderables.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

// ─── Theme constants ──────────────────────────────────────────────────────────

class _DM {
  static const surface    = Color(0xFF16161E);
  static const surfaceAlt = Color(0xFF1D1D28);
  static const border     = Color(0xFF2B2B3C);
  static const accent     = Color(0xFFF5A623);
  static const accentSoft = Color(0x1FF5A623);
  static const textPrimary   = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF9898B8);
  static const textMuted     = Color(0xFF5A5A78);
  static const success    = Color(0xFF22C97A);
  static const successSoft= Color(0x1A22C97A);
  static const error      = Color(0xFFE05252);
}

// ─── MergeDetails ─────────────────────────────────────────────────────────────

class MergeDetails extends StatefulWidget {
  const MergeDetails({super.key});

  @override
  State<MergeDetails> createState() => _MergeDetailsState();
}

class _MergeDetailsState extends State<MergeDetails> {
  List<File> _selectedFiles = [];
  bool _isMerging = false;
  File? _mergedFile;

  // ── File actions ───────────────────────────────────────────────────────────

  Future<void> _pickFiles() async {
    final files = await FilePickerService.pickMultipleFiles(['pdf']);
    if (files.isNotEmpty) {
      setState(() {
        _selectedFiles = files;
        _mergedFile = null;
      });
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
      _mergedFile = null;
    });
  }

  void _reorderFiles(int oldIndex, int newIndex) {
    setState(() {
      final file = _selectedFiles.removeAt(oldIndex);
      _selectedFiles.insert(newIndex, file);
    });
  }

  // ── Notification ───────────────────────────────────────────────────────────

  void _showNotification(String message, {bool isError = false}) {
    if (!mounted) return;
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: kToolbarHeight + 16,
        left: MediaQuery.of(context).size.width * 0.25,
        right: MediaQuery.of(context).size.width * 0.25,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: (isError ? _DM.error : _DM.success).withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isError
                      ? Icons.error_rounded
                      : Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 3), entry.remove);
  }

  // ── Merge ──────────────────────────────────────────────────────────────────

  Future<void> _mergeAndSave() async {
    if (_selectedFiles.length < 2) return;
    setState(() => _isMerging = true);

    try {
      String? savePath = await FilePickerService.pickSaveFile(
        dialogTitle: 'Save Merged PDF',
        fileName: 'merged.pdf',
        allowedExtensions: ['pdf'],
      );

      if (savePath == null) {
        setState(() => _isMerging = false);
        return;
      }

      if (!savePath.toLowerCase().endsWith('.pdf')) savePath += '.pdf';

      final tempDir  = await getTemporaryDirectory();
      final tempPath = path.join(tempDir.path, 'temp_merged.pdf');

      await PdfMergeService.mergePdfs(
        inputFiles: _selectedFiles,
        outputPath: tempPath,
      );

      final bytes = await File(tempPath).readAsBytes();
      final file  = await ConversionStorage.saveFile(
        fullPath: savePath,
        bytes: bytes,
      );

      setState(() => _mergedFile = file);
      _showNotification('PDFs merged successfully!');
    } catch (e) {
      _showNotification('Merge failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isMerging = false);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page header
          const Text(
            'Merge PDFs',
            style: TextStyle(
              color: _DM.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Select at least two PDF files to combine',
            style: TextStyle(color: _DM.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 28),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const gap       = 28.0;
                final leftWidth = (constraints.maxWidth - gap) * 0.28;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Left panel ──────────────────────────────────────────
                    SizedBox(
                      width: leftWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _DropZone(
                            fileCount: _selectedFiles.length,
                            isMerging: _isMerging,
                            onTap: _isMerging ? null : _pickFiles,
                          ),
                          const SizedBox(height: 14),
                          _MergeButton(
                            enabled: _selectedFiles.length >= 2 && !_isMerging,
                            isMerging: _isMerging,
                            onPressed: _mergeAndSave,
                          ),
                          if (_mergedFile != null) ...[
                            const SizedBox(height: 12),
                            _SuccessBanner(),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(width: 28),

                    // ── Right panel ─────────────────────────────────────────
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Merge Order',
                                style: TextStyle(
                                  color: _DM.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_selectedFiles.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _DM.accentSoft,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: _DM.accent.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    '${_selectedFiles.length} files',
                                    style: const TextStyle(
                                      color: _DM.accent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: _selectedFiles.isEmpty
                                ? _EmptyState()
                                : _FileGrid(
                                    files: _selectedFiles,
                                    isMerging: _isMerging,
                                    onRemove: _removeFile,
                                    onReorder: _reorderFiles,
                                    onOpen: (f) => OpenFile.open(f.path),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Drop zone ────────────────────────────────────────────────────────────────

class _DropZone extends StatelessWidget {
  final int fileCount;
  final bool isMerging;
  final VoidCallback? onTap;

  const _DropZone({
    required this.fileCount,
    required this.isMerging,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasFiles = fileCount > 0;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: hasFiles ? _DM.accentSoft : _DM.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFiles ? _DM.accent : _DM.border,
            width: hasFiles ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasFiles ? Icons.picture_as_pdf_rounded : Icons.upload_file_rounded,
              size: 36,
              color: hasFiles ? _DM.accent : _DM.textMuted,
            ),
            const SizedBox(height: 10),
            Text(
              hasFiles ? '$fileCount file${fileCount > 1 ? 's' : ''} selected' : 'Click to select PDFs',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: hasFiles ? _DM.textPrimary : _DM.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasFiles) ...[
              const SizedBox(height: 4),
              const Text(
                'Drag cards to reorder',
                style: TextStyle(fontSize: 11, color: _DM.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Merge button ─────────────────────────────────────────────────────────────

class _MergeButton extends StatelessWidget {
  final bool enabled;
  final bool isMerging;
  final VoidCallback onPressed;

  const _MergeButton({
    required this.enabled,
    required this.isMerging,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: isMerging
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.merge_rounded, size: 18),
        label: Text(isMerging ? 'Merging…' : 'Merge & Save'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _DM.accent,
          foregroundColor: const Color(0xFF1A0F00),
          disabledBackgroundColor: _DM.surfaceAlt,
          disabledForegroundColor: _DM.textMuted,
          elevation: 0,
          textStyle: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 13),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

// ─── File grid ────────────────────────────────────────────────────────────────

class _FileGrid extends StatelessWidget {
  final List<File> files;
  final bool isMerging;
  final void Function(int) onRemove;
  final void Function(int, int) onReorder;
  final void Function(File) onOpen;

  const _FileGrid({
    required this.files,
    required this.isMerging,
    required this.onRemove,
    required this.onReorder,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _DM.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _DM.border),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: ReorderableWrap(
          spacing: 12,
          runSpacing: 12,
          needsLongPressDraggable: false,
          onReorder: onReorder,
          children: List.generate(files.length, (i) {
            final file     = files[i];
            final fileName = path.basename(file.path);
            return GestureDetector(
              key: ValueKey(file.path),
              onTap: isMerging ? null : () => onOpen(file),
              child: Container(
                width: 160,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _DM.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _DM.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: _DM.textPrimary,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: isMerging ? null : () => onRemove(i),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: _DM.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 180,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SfPdfViewer.file(
                          file,
                          scrollDirection: PdfScrollDirection.vertical,
                          canShowScrollHead: false,
                          canShowScrollStatus: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _DM.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _DM.border),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.layers_outlined, size: 36, color: _DM.textMuted),
            SizedBox(height: 12),
            Text(
              'Selected files will appear here',
              style: TextStyle(color: _DM.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Success banner ───────────────────────────────────────────────────────────

class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: _DM.successSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _DM.success.withValues(alpha: 0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: _DM.success, size: 16),
          SizedBox(width: 10),
          Text(
            'Merged successfully',
            style: TextStyle(
              color: _DM.success,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}