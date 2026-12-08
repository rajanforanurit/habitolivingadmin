import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/attachments.dart';
import '../../services/app_services.dart';
import '../../services/media_service.dart';
import '../tokens.dart';

/// The pin (paperclip) shown on a post or notice that has at least one
/// attachment. Show it only when `hasAttachments` is true; never for a
/// text-only post.
class AttachmentPin extends StatelessWidget {
  const AttachmentPin({super.key, this.count, this.size = 16, this.color});

  /// Shown next to the pin when more than one file is attached.
  final int? count;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Tokens.inkMuted;
    final n = count ?? 0;
    return Semantics(
      label: n > 1 ? '$n attachments' : 'Has attachment',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Icon(Icons.attach_file_rounded, size: size, color: tint),
          ),
          if (n > 1)
            Text(
              '$n',
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: size * 0.75,
                fontWeight: FontWeight.w700,
                color: tint,
              ),
            ),
        ],
      ),
    );
  }
}

IconData attachmentIcon(AttachmentKind kind) => switch (kind) {
  AttachmentKind.pdf => Icons.picture_as_pdf_rounded,
  AttachmentKind.spreadsheet => Icons.table_chart_rounded,
  AttachmentKind.image => Icons.image_rounded,
  AttachmentKind.file => Icons.insert_drive_file_rounded,
};

Color attachmentColor(AttachmentKind kind) => switch (kind) {
  AttachmentKind.pdf => const Color(0xFFD93025),
  AttachmentKind.spreadsheet => const Color(0xFF1D6F42),
  AttachmentKind.image => const Color(0xFF1A73E8),
  AttachmentKind.file => const Color(0xFF5F6368),
};

/// "Attachments (n)" heading and one tappable row per file. Tapping opens
/// the file: images in the app, PDF / Excel in the phone's viewer app.
class AttachmentList extends StatelessWidget {
  const AttachmentList({
    super.key,
    required this.attachments,
    this.title = 'Attachments',
  });

  final List<FileAttachment> attachments;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (attachments.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AttachmentPin(size: 18, color: Tokens.ink),
            const SizedBox(width: 6),
            Text(
              '$title (${attachments.length})',
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeSm,
                fontWeight: FontWeight.w700,
                color: Tokens.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: Tokens.space2),
        for (final a in attachments) ...[
          AttachmentTile(attachment: a),
          const SizedBox(height: Tokens.space2),
        ],
      ],
    );
  }
}

class AttachmentTile extends StatefulWidget {
  const AttachmentTile({super.key, required this.attachment});
  final FileAttachment attachment;

  @override
  State<AttachmentTile> createState() => _AttachmentTileState();
}

class _AttachmentTileState extends State<AttachmentTile> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await AttachmentOpener.open(context, widget.attachment);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.attachment;
    return _FileRow(
      attachment: a,
      subtitle: [
        a.typeLabel,
        if (a.sizeLabel.isNotEmpty) a.sizeLabel,
      ].join(' · '),
      onTap: _open,
      trailing: _opening
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.open_in_new_rounded, size: 20, color: Tokens.inkMuted),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.attachment,
    required this.subtitle,
    required this.trailing,
    this.onTap,
    this.error = false,
  });

  final FileAttachment attachment;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = attachmentColor(attachment.kind);
    return Material(
      color: Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Tokens.space3,
            vertical: Tokens.space3,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.radiusMd),
            border: Border.all(color: error ? Tokens.danger : Tokens.line),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Tokens.radiusSm),
                ),
                child: Icon(attachmentIcon(attachment.kind), color: color),
              ),
              const SizedBox(width: Tokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: Tokens.typeSm,
                        fontWeight: FontWeight.w600,
                        color: Tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: Tokens.fontFamily,
                        fontSize: Tokens.typeXs,
                        color: error ? Tokens.danger : Tokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Tokens.space2),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Downloads an attachment through the authenticated file API and opens it.
class AttachmentOpener {
  AttachmentOpener._();

  static Future<void> open(BuildContext context, FileAttachment a) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    void say(String text) =>
        messenger?.showSnackBar(SnackBar(content: Text(text)));
    try {
      final bytes = Uint8List.fromList(
        await AppServices.instance.files.fetch(a.id),
      );
      if (a.isImage) {
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.black,
            insetPadding: EdgeInsets.zero,
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    maxScale: 5,
                    child: Center(
                      child: Image.memory(
                        bytes,
                        errorBuilder: (_, _, _) => const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'This image format cannot be shown here.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: SafeArea(
                    child: IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        return;
      }
      final path = await _save(a, bytes);
      final result = await OpenFilex.open(
        path,
        type: a.mimeType == 'application/octet-stream' ? null : a.mimeType,
      );
      switch (result.type) {
        case ResultType.done:
          break;
        case ResultType.noAppToOpen:
          say(
            'No app on this phone can open ${a.typeLabel} files. Install a viewer '
            '(for example Google Drive or Microsoft Excel) and try again.',
          );
        default:
          say('Could not open ${a.name}. ${result.message}');
      }
    } catch (e) {
      say('Could not download ${a.name}. $e');
    }
  }

  static Future<String> _save(FileAttachment a, Uint8List bytes) async {
    final base = await getTemporaryDirectory();
    final dir = Directory('${base.path}/attachments');
    await dir.create(recursive: true);
    final safe = a.name.replaceAll(RegExp(r'[^\w.\- ]'), '_');
    final file = File('${dir.path}/${a.id}_$safe');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}

class _PendingUpload {
  _PendingUpload(this.file);

  final PickedFile file;
  String? id;
  String? error;
  bool uploading = true;

  FileAttachment get preview => FileAttachment.local(
    name: file.name,
    mimeType: file.mimeType,
    size: file.sizeBytes,
  );
}

/// "Add files" control for a composer. Uploads each picked file straight
/// away and reports the ids of the uploaded ones through [onChanged];
/// [onBusyChanged] is true while any upload is running.
class AttachmentPicker extends StatefulWidget {
  const AttachmentPicker({
    super.key,
    required this.onChanged,
    this.onBusyChanged,
    this.maxFiles = 10,
    this.enabled = true,
  });

  final ValueChanged<List<String>> onChanged;
  final ValueChanged<bool>? onBusyChanged;
  final int maxFiles;
  final bool enabled;

  @override
  State<AttachmentPicker> createState() => _AttachmentPickerState();
}

class _AttachmentPickerState extends State<AttachmentPicker> {
  final List<_PendingUpload> _items = [];

  bool get _busy => _items.any((i) => i.uploading);

  void _emit() {
    widget.onChanged([
      for (final i in _items)
        if (i.id != null) i.id!,
    ]);
    widget.onBusyChanged?.call(_busy);
  }

  Future<void> _add() async {
    final remaining = widget.maxFiles - _items.length;
    if (remaining <= 0) return;
    List<PickedFile> picked;
    try {
      picked = await AppServices.instance.media.attachments(
        maxFiles: remaining,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text('$e')));
      return;
    }
    if (picked.isEmpty || !mounted) return;
    final added = [for (final f in picked) _PendingUpload(f)];
    setState(() => _items.addAll(added));
    _emit();
    for (final item in added) {
      await _upload(item);
    }
  }

  Future<void> _upload(_PendingUpload item) async {
    setState(() {
      item.uploading = true;
      item.error = null;
    });
    widget.onBusyChanged?.call(true);
    try {
      item.id = await AppServices.instance.media.uploadAttachment(item.file);
    } catch (e) {
      item.error = '$e';
    } finally {
      item.uploading = false;
      if (mounted) setState(() {});
      _emit();
    }
  }

  void _remove(_PendingUpload item) {
    setState(() => _items.remove(item));
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = widget.enabled && !_busy && _items.length < widget.maxFiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OverflowBar(
          spacing: Tokens.space2,
          overflowSpacing: Tokens.space1,
          alignment: MainAxisAlignment.spaceBetween,
          overflowAlignment: OverflowBarAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AttachmentPin(size: 18, color: Tokens.ink),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _items.isEmpty
                        ? 'Attachments'
                        : 'Attachments (${_items.length}/${widget.maxFiles})',
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeSm,
                      fontWeight: FontWeight.w600,
                      color: Tokens.ink,
                    ),
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: canAdd ? _add : null,
              child: const Text('Add files'),
            ),
          ],
        ),
        Text(
          'PDF, Excel (.xls, .xlsx) or images · up to 10 MB each',
          style: TextStyle(
            fontFamily: Tokens.fontFamily,
            fontSize: Tokens.typeXs,
            color: Tokens.inkMuted,
          ),
        ),
        for (final item in _items) ...[
          const SizedBox(height: Tokens.space2),
          _FileRow(
            attachment: item.preview,
            error: item.error != null,
            subtitle: item.uploading
                ? 'Uploading…'
                : item.error ??
                      [
                        item.preview.typeLabel,
                        if (item.preview.sizeLabel.isNotEmpty)
                          item.preview.sizeLabel,
                      ].join(' · '),
            trailing: item.uploading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.error != null)
                        IconButton(
                          tooltip: 'Retry',
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: () => _upload(item),
                        ),
                      IconButton(
                        tooltip: 'Remove',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _remove(item),
                      ),
                    ],
                  ),
          ),
        ],
      ],
    );
  }
}
