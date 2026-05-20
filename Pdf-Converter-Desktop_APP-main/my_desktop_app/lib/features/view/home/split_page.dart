import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:my_desktop_app/features/convert/data/history_item.dart';
import 'package:my_desktop_app/features/convert/service/merge_service.dart';
import 'package:my_desktop_app/features/convert/service/split_service.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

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
  static const success     = Color(0xFF22C97A);
  static const error       = Color(0xFFE05252);
}

// ─── SplitDetails ─────────────────────────────────────────────────────────────

class SplitDetails extends StatefulWidget {
  const SplitDetails({super.key});

  @override
  State<SplitDetails> createState() => _SplitDetailsState();
}

class _SplitDetailsState extends State<SplitDetails> {
  PlatformFile? _selectedPdf;
  bool _isSplitting = false;

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );
    if (result != null) {
      setState(() => _selectedPdf = result.files.first);
    }
  }

  Future<void> _splitPdf() async {
    if (_selectedPdf == null) return;
    setState(() => _isSplitting = true);

    try {
      final file  = File(_selectedPdf!.path!);
      final pages = await SplitService.splitPdfPageByPage(inputFile: file);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SplitPagesPreviewPage(splitPages: pages),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSplitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Split PDF',
            style: TextStyle(
              color: _DM.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Select a PDF to split into individual pages',
            style: TextStyle(color: _DM.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left panel
                SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DropZone(
                        file: _selectedPdf,
                        onTap: _isSplitting ? null : _pickPdf,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          onPressed: _selectedPdf == null || _isSplitting
                              ? null
                              : _splitPdf,
                          icon: _isSplitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.call_split_rounded, size: 18),
                          label: Text(_isSplitting ? 'Splitting…' : 'Split PDF'),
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
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 28),

                // PDF preview
                if (_selectedPdf != null)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _DM.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SfPdfViewer.file(
                        File(_selectedPdf!.path!),
                        canShowScrollHead: false,
                        canShowScrollStatus: false,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Drop zone ────────────────────────────────────────────────────────────────

class _DropZone extends StatelessWidget {
  final PlatformFile? file;
  final VoidCallback? onTap;

  const _DropZone({required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasFile = file != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: hasFile ? _DM.accentSoft : _DM.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile ? _DM.accent : _DM.border,
            width: hasFile ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(
              hasFile
                  ? Icons.picture_as_pdf_rounded
                  : Icons.upload_file_rounded,
              size: 36,
              color: hasFile ? _DM.accent : _DM.textMuted,
            ),
            const SizedBox(height: 10),
            Text(
              hasFile ? file!.name : 'Click to select a PDF',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: hasFile ? _DM.textPrimary : _DM.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── SplitPagesPreviewPage ────────────────────────────────────────────────────

class SplitPagesPreviewPage extends StatefulWidget {
  final List<File> splitPages;

  const SplitPagesPreviewPage({super.key, required this.splitPages});

  @override
  State<SplitPagesPreviewPage> createState() => _SplitPagesPreviewPageState();
}

class _SplitPagesPreviewPageState extends State<SplitPagesPreviewPage> {
  Color? _selectedColor;
  late List<Color?> _pageColors;
  final ScrollController _scrollController = ScrollController();

  static const _groupColors = [
    Color(0xFFE05252),
    Color(0xFF22C97A),
    Color(0xFF4A90D9),
    Color(0xFFF5A623),
    Color(0xFFA78BFA),
    Color(0xFF38BDF8),
  ];

  @override
  void initState() {
    super.initState();
    _pageColors = List<Color?>.filled(widget.splitPages.length, null);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool get _hasSelection => _pageColors.any((c) => c != null);

  void _assignColor(int index) {
    if (_selectedColor == null) return;
    setState(() => _pageColors[index] = _selectedColor);
  }

  void _removeColor(int index) =>
      setState(() => _pageColors[index] = null);

  Future<void> _saveGroupedPages() async {
    if (!_hasSelection) return;

    final Map<Color, List<File>> groups = {};
    for (int i = 0; i < widget.splitPages.length; i++) {
      final color = _pageColors[i];
      if (color == null) continue;
      groups.putIfAbsent(color, () => []).add(widget.splitPages[i]);
    }
    if (groups.isEmpty) return;

    try {
      for (final entry in groups.entries) {
        final files = entry.value;
        if (files.isEmpty) continue;

        final defaultName = files.length > 1
            ? 'merged_group.pdf'
            : path.basename(files.first.path);

        String? savePath = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Grouped PDF',
          fileName: defaultName,
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );

        if (savePath == null) continue;
        if (!savePath.toLowerCase().endsWith('.pdf')) savePath += '.pdf';

        if (files.length == 1) {
          final bytes = await files.first.readAsBytes();
          await ConversionStorage.saveFile(fullPath: savePath, bytes: bytes);
        } else {
          final tempDir  = await getTemporaryDirectory();
          final tempPath = path.join(tempDir.path, 'temp_merged.pdf');
          await PdfMergeService.mergePdfs(
              inputFiles: files, outputPath: tempPath);
          final bytes = await File(tempPath).readAsBytes();
          await ConversionStorage.saveFile(fullPath: savePath, bytes: bytes);
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Groups saved successfully!'),
          backgroundColor: _DM.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 3),
        ),
      );
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: _DM.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E12),
      appBar: AppBar(
        backgroundColor: _DM.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: _DM.textSecondary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Preview Split Pages',
          style: TextStyle(
            color: _DM.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _DM.border),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Color picker bar
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assign a colour group to pages',
                  style: TextStyle(
                    color: _DM.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select a colour then tap pages to group them',
                  style: TextStyle(color: _DM.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                Row(
                  children: _groupColors.map((color) {
                    final isSelected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: 30,
                        height: 30,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                  )
                                ]
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Text(
                  'Pages',
                  style: const TextStyle(
                    color: _DM.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _DM.surfaceAlt,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _DM.border),
                  ),
                  child: Text(
                    '${widget.splitPages.length}',
                    style: const TextStyle(
                      color: _DM.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Page grid
          Expanded(
            child: Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              thickness: 5,
              radius: const Radius.circular(8),
              child: GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: widget.splitPages.length,
                itemBuilder: (_, i) {
                  final pageColor = _pageColors[i];
                  return Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: pageColor ?? _DM.border,
                            width: pageColor != null ? 2.0 : 1.0,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: SfPdfViewer.file(
                            widget.splitPages[i],
                            canShowScrollHead: false,
                            canShowScrollStatus: false,
                          ),
                        ),
                      ),

                      // Tap to assign
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _assignColor(i),
                          ),
                        ),
                      ),

                      // Page number badge
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xCC0E0E12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: _DM.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      // Color dot (tap to remove)
                      if (pageColor != null)
                        Positioned(
                          top: 7,
                          left: 7,
                          child: GestureDetector(
                            onTap: () => _removeColor(i),
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: pageColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 1.5),
                              ),
                              child: const Icon(Icons.close_rounded,
                                  size: 10, color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Save bar
          Container(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
            decoration: const BoxDecoration(
              color: _DM.surface,
              border: Border(top: BorderSide(color: _DM.border)),
            ),
            child: Row(
              children: [
                Text(
                  _hasSelection
                      ? '${_pageColors.where((c) => c != null).length} pages assigned'
                      : 'No pages assigned yet',
                  style: const TextStyle(
                    color: _DM.textMuted,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: _hasSelection ? _saveGroupedPages : null,
                    icon: const Icon(Icons.save_rounded, size: 16),
                    label: const Text('Save Groups'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _DM.accent,
                      foregroundColor: const Color(0xFF1A0F00),
                      disabledBackgroundColor: _DM.surfaceAlt,
                      disabledForegroundColor: _DM.textMuted,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}