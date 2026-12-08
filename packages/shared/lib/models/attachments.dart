import 'json.dart';

enum AttachmentKind { image, pdf, spreadsheet, file }

/// A file attached to a notice / announcement or a community post.
///
/// The backend returns these as `attachmentFiles` next to the plain id list
/// (`attachments`), together with `hasAttachments`, which drives the pin icon.
class FileAttachment {
  const FileAttachment({
    required this.id,
    required this.name,
    required this.mimeType,
    required this.size,
    required this.kind,
  });

  factory FileAttachment.fromJson(Map<String, dynamic> json) {
    final mime = asString(json['mimeType'], fallback: 'application/octet-stream');
    final name = asString(json['name'] ?? json['originalName'], fallback: 'Attachment');
    return FileAttachment(
      id: asString(json['id']),
      name: name,
      mimeType: mime,
      size: asInt(json['size']),
      kind: _kind(asString(json['kind']), mime, name),
    );
  }

  /// A file picked on this device, before or while it uploads.
  factory FileAttachment.local({
    required String name,
    required String mimeType,
    required int size,
    String id = '',
  }) => FileAttachment(
    id: id,
    name: name,
    mimeType: mimeType,
    size: size,
    kind: _kind('', mimeType, name),
  );

  /// Reads `attachmentFiles` from a notice / post JSON. When an older backend
  /// only sends ids (`attachments`), each id becomes a generic file entry.
  static List<FileAttachment> listFrom(Map<String, dynamic> json) {
    final described = asMapList(json['attachmentFiles'])
        .map(FileAttachment.fromJson)
        .where((a) => a.id.isNotEmpty)
        .toList(growable: false);
    if (described.isNotEmpty) return described;
    return asList(json['attachments'])
        .map((e) => e is String ? e : (e is Map ? asString(e['id']) : ''))
        .where((id) => id.isNotEmpty)
        .map(
          (id) => FileAttachment(
            id: id,
            name: 'Attachment',
            mimeType: 'application/octet-stream',
            size: 0,
            kind: AttachmentKind.file,
          ),
        )
        .toList(growable: false);
  }

  final String id;
  final String name;
  final String mimeType;
  final int size;
  final AttachmentKind kind;

  bool get isImage => kind == AttachmentKind.image;

  String get extension {
    final dot = name.lastIndexOf('.');
    return dot == -1 ? '' : name.substring(dot + 1).toUpperCase();
  }

  String get sizeLabel {
    if (size <= 0) return '';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(0)} KB';
    return '${(size / 1024 / 1024).toStringAsFixed(1)} MB';
  }

  String get typeLabel => switch (kind) {
    AttachmentKind.pdf => 'PDF',
    AttachmentKind.spreadsheet => 'Excel',
    AttachmentKind.image => 'Image',
    AttachmentKind.file => extension.isEmpty ? 'File' : extension,
  };

  static AttachmentKind _kind(String raw, String mime, String name) {
    switch (raw.toUpperCase()) {
      case 'IMAGE':
        return AttachmentKind.image;
      case 'PDF':
        return AttachmentKind.pdf;
      case 'SPREADSHEET':
        return AttachmentKind.spreadsheet;
    }
    final lower = name.toLowerCase();
    if (mime.startsWith('image/')) return AttachmentKind.image;
    if (mime == 'application/pdf' || lower.endsWith('.pdf')) {
      return AttachmentKind.pdf;
    }
    if (mime.contains('spreadsheet') ||
        mime.contains('excel') ||
        lower.endsWith('.xls') ||
        lower.endsWith('.xlsx')) {
      return AttachmentKind.spreadsheet;
    }
    return AttachmentKind.file;
  }
}
