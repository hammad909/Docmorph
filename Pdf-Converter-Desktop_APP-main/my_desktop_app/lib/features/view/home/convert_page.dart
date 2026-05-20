import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_desktop_app/features/convert/data/conversion_Service.dart';
import 'package:my_desktop_app/features/convert/data/conversion_options.dart';
import 'package:my_desktop_app/features/convert/data/document_preview.dart';
import 'package:my_desktop_app/features/convert/data/history_item.dart';
import 'package:my_desktop_app/features/convert/models/conversion_option.dart';
import 'package:my_desktop_app/features/view/widgets/conversion_card.dart';
import 'package:my_desktop_app/features/view/widgets/section_header.dart';
import 'package:my_desktop_app/server/server_manager.dart';
import 'package:path/path.dart' as p;

// ─── Theme constants ──────────────────────────────────────────────────────────

class _DM {
  static const surface = Color(0xFF16161E);
  static const surfaceAlt = Color(0xFF1D1D28);
  static const border = Color(0xFF2B2B3C);
  static const accent = Color(0xFFF5A623);
  static const accentSoft = Color(0x1FF5A623);
  static const textPrimary = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF9898B8);
  static const textMuted = Color(0xFF5A5A78);
  static const success = Color(0xFF22C97A);
  static const successSoft = Color(0x1A22C97A);
  static const error = Color(0xFFE05252);
  static const errorSoft = Color(0x1AE05252);
}

// ─── Providers ────────────────────────────────────────────────────────────────

final serverUriProvider = FutureProvider<Uri>((ref) async {
  return ServerManager.startAndGetServerUri();
});

// ─── ConvertPage ──────────────────────────────────────────────────────────────

class ConvertPage extends ConsumerStatefulWidget {
  const ConvertPage({super.key});

  @override
  ConsumerState<ConvertPage> createState() => _ConvertPageState();
}

class _ConvertPageState extends ConsumerState<ConvertPage> {
  final ScrollController _scrollController = ScrollController();
  ConversionOption? _selectedOption;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openDetail(ConversionOption option) =>
      setState(() => _selectedOption = option);

  void _goBack() => setState(() => _selectedOption = null);

  @override
  Widget build(BuildContext context) {
    final serverUriAsync = ref.watch(serverUriProvider);

    return serverUriAsync.when(
      data: (serverUri) => _selectedOption == null
          ? _GridView(
              scrollController: _scrollController,
              onTap: _openDetail,
            )
          : ConvertDetailPage(
              option: _selectedOption!,
              serverUri: serverUri,
              onBack: _goBack,
            ),
      loading: () => const Center(
        child: CircularProgressIndicator(color: _DM.accent),
      ),
      error: (err, _) => Center(
        child: _ErrorCard(message: 'Failed to start server:\n$err'),
      ),
    );
  }
}

// ─── Grid view ────────────────────────────────────────────────────────────────

class _GridView extends StatelessWidget {
  final ScrollController scrollController;
  final void Function(ConversionOption) onTap;

  const _GridView({
    required this.scrollController,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PageHeader(
            title: 'Convert',
            subtitle: 'Choose a conversion type to get started',
          ),
          const SizedBox(height: 28),
          Expanded(
            child: Scrollbar(
              controller: scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'PDF to Other Formats'),
                    const SizedBox(height: 12),
                    _ConversionGrid(options: pdfToOthers, onTap: onTap),
                    const SizedBox(height: 36),
                    const SectionHeader(title: 'Other Formats to PDF'),
                    const SizedBox(height: 12),
                    _ConversionGrid(options: othersToPdf, onTap: onTap),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversionGrid extends StatelessWidget {
  final List<ConversionOption> options;
  final void Function(ConversionOption) onTap;

  const _ConversionGrid({required this.options, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemCount: options.length,
      itemBuilder: (_, i) => ConversionCard(
        option: options[i],
        onTap: () => onTap(options[i]),
      ),
    );
  }
}

// ─── Detail page ──────────────────────────────────────────────────────────────

class ConvertDetailPage extends StatefulWidget {
  final ConversionOption option;
  final Uri serverUri;
  final VoidCallback onBack;

  const ConvertDetailPage({
    super.key,
    required this.option,
    required this.serverUri,
    required this.onBack,
  });

  @override
  State<ConvertDetailPage> createState() => _ConvertDetailPageState();
}

class _ConvertDetailPageState extends State<ConvertDetailPage> {
  File? _selectedFile;
  String? _convertedFileName;
  File? _savedFile;

  Timer? _conversionTimer;
  bool _isLoading = false;
  double _progress = 0.0;
  String? _errorMessage;

  bool get _isFileReady => _convertedFileName != null && !_isLoading;

  // ── Progress timer ─────────────────────────────────────────────────────────

  void _startConversionProgress() {
    _conversionTimer?.cancel();
    _conversionTimer = Timer.periodic(
      const Duration(milliseconds: 300),
      (timer) {
        if (!mounted) return;
        setState(() {
          if (_progress < 0.95) _progress += 0.01;
        });
      },
    );
  }

  void _stopConversionProgress() => _conversionTimer?.cancel();

  @override
  void dispose() {
    _conversionTimer?.cancel();
    super.dispose();
  }

  // ── File picker ────────────────────────────────────────────────────────────

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.option.allowedExtensions,
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _convertedFileName = null;
        _savedFile = null;
        _errorMessage = null;
      });
    }
  }

  // ── Notification ───────────────────────────────────────────────────────────

  void _showTopNotification(String message, {Color color = _DM.success}) {
    if (!mounted) return;
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: kToolbarHeight + 16,
        left: MediaQuery.of(context).size.width * 0.25,
        right: MediaQuery.of(context).size.width * 0.15,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.95),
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
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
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

  // ── Convert & Save ─────────────────────────────────────────────────────────

  Future<void> _convertAndSave() async {
    if (_selectedFile == null) return;

    setState(() {
      _isLoading = true;
      _progress = 0.0;
      _errorMessage = null;
      _convertedFileName = null;
      _savedFile = null;
    });

    try {
      final service = ConversionService(serverUri: widget.serverUri);

      final fileName = await service.uploadFileForConversion(
        inputFile: _selectedFile!,
        endpoint: widget.option.endpoint,
        onProgress: (value) {
          setState(() {
            _progress = (value * 0.7).clamp(0.0, 0.7);
          });
          if (value >= 1.0) _startConversionProgress();
        },
      );

      _stopConversionProgress();
      setState(() {
        _progress = 1.0;
        _convertedFileName = fileName;
      });

      String? savePath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Converted File',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: widget.option.allowedExtensions,
      );

      if (savePath == null) {
        setState(() => _progress = 0.0);
        return;
      }

      final extension = p.extension(fileName);
      if (!savePath.toLowerCase().endsWith(extension.toLowerCase())) {
        savePath += extension;
      }

      final bytes = await service.downloadConvertedFileBytes(fileName);
      final file = await ConversionStorage.saveFile(
        fullPath: savePath,
        bytes: bytes,
      );

      setState(() => _savedFile = file);
      _showTopNotification('File saved successfully!');
    } catch (e) {
      _stopConversionProgress();
      setState(() => _errorMessage = _mapError(e));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _mapError(dynamic e) {
    if (e is SocketException) return 'Unable to connect to the conversion server.';
    if (e is TimeoutException) return 'Conversion timed out. Please try again.';
    return 'Conversion failed. The file may be unsupported or corrupted.';
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          TextButton.icon(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: const Text('Back'),
            style: TextButton.styleFrom(
              foregroundColor: _DM.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
          const SizedBox(height: 16),

          // Title
          _PageHeader(
            title: widget.option.title,
            subtitle: widget.option.description,
          ),
          const SizedBox(height: 32),

          // Main content row
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left panel
                SizedBox(
                  width: 248,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DropZone(
                        selectedFile: _selectedFile,
                        isLoading: _isLoading,
                        isFileReady: _isFileReady,
                        progress: _progress,
                        onTap: _isLoading ? null : _pickFile,
                      ),
                      const SizedBox(height: 14),
                      _ConvertButton(
                        enabled: _selectedFile != null && !_isLoading,
                        isLoading: _isLoading,
                        onPressed: _convertAndSave,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 28),

                // Preview panel
                if (_selectedFile != null)
                  Expanded(
                    child: DocumentPreview(
                      file: _savedFile ?? _selectedFile!,
                      maxWidth: double.infinity,
                      height: double.infinity,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Error
          if (_errorMessage != null) _ErrorCard(message: _errorMessage!),

          // Success
          if (_savedFile != null) ...[
            const SizedBox(height: 16),
            _SuccessBanner(),
          ],
        ],
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _DM.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: _DM.textSecondary,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _DropZone extends StatelessWidget {
  final File? selectedFile;
  final bool isLoading;
  final bool isFileReady;
  final double progress;
  final VoidCallback? onTap;

  const _DropZone({
    required this.selectedFile,
    required this.isLoading,
    required this.isFileReady,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isFileReady
        ? _DM.success
        : selectedFile != null
            ? _DM.accent
            : _DM.border;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        decoration: BoxDecoration(
          color: isFileReady
              ? _DM.successSoft
              : selectedFile != null
                  ? _DM.accentSoft
                  : _DM.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: _DM.surfaceAlt,
                  color: _DM.accent,
                ),
              )
            else
              Icon(
                isFileReady
                    ? Icons.check_circle_rounded
                    : selectedFile != null
                        ? Icons.insert_drive_file_rounded
                        : Icons.upload_file_rounded,
                size: 40,
                color: isFileReady
                    ? _DM.success
                    : selectedFile != null
                        ? _DM.accent
                        : _DM.textMuted,
              ),
            const SizedBox(height: 12),
            Text(
              selectedFile == null
                  ? 'Click to select a file'
                  : p.basename(selectedFile!.path),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selectedFile != null ? _DM.textPrimary : _DM.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConvertButton extends StatelessWidget {
  final bool enabled;
  final bool isLoading;
  final VoidCallback onPressed;

  const _ConvertButton({
    required this.enabled,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: enabled ? onPressed : null,
        icon: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.bolt_rounded, size: 18),
        label: Text(isLoading ? 'Converting…' : 'Convert & Save'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _DM.accent,
          foregroundColor: const Color(0xFF1A0F00),
          disabledBackgroundColor: _DM.surfaceAlt,
          disabledForegroundColor: _DM.textMuted,
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            letterSpacing: 0.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _DM.errorSoft,
        border: Border.all(color: _DM.error.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_rounded, color: _DM.error, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: _DM.error,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _DM.successSoft,
        border: Border.all(color: _DM.success.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: _DM.success, size: 18),
          SizedBox(width: 12),
          Text(
            'Conversion completed successfully',
            style: TextStyle(
              color: _DM.success,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}