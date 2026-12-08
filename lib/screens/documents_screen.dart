import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'package:habitoliving_shared/models/resident.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/format.dart';
import 'package:habitoliving_shared/services/media_service.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitoliving_shared/ui/widgets/status.dart';
import 'widgets/paged_list.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  String _scope = 'ALL';
  int _revision = 0;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Documents',
      subtitle: 'Society and flat records',
      floatingAction: _scope == 'FLAT'
          ? null
          : FloatingActionButton(
              onPressed: _upload,
              backgroundColor: Tokens.accent,
              foregroundColor: Tokens.accentOn,
              tooltip: 'Upload a document',
              child: const AppIcon(Icons2.upload, size: IconSize.hero),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.space3),
            child: Row(
              children: [
                for (final s in const [
                  ('ALL', 'All'),
                  ('FLAT', 'Flat'),
                  ('SOCIETY', 'Society'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: Tokens.space2),
                    child: _Chip(
                      label: s.$2,
                      selected: _scope == s.$1,
                      onTap: () => setState(() => _scope = s.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: PagedList<DocumentRecord>(
              key: ValueKey('$_scope-$_revision'),
              fetch: (page) => AppServices.instance.admin.documents(
                page: page,
                scope: _scope == 'ALL' ? null : _scope,
              ),
              emptyTitle: 'No documents',
              emptyMessage:
                  'Documents uploaded by the society office appear here.',
              emptyIcon: Icons2.documents,
              itemBuilder: (context, d, _) => ListRow(
                title: d.title,
                subtitle: [
                  d.category,
                  if (d.fileName != null) d.fileName!,
                  if (d.sizeBytes != null) Fmt.fileSize(d.sizeBytes!),
                  if (d.uploadedAt != null) Fmt.relative(d.uploadedAt),
                ].join(' · '),
                icon: d.isSocietyDoc ? Icons2.community : Icons2.file,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MetaTag(d.scope),
                    IconButton(
                      tooltip: 'Delete document',
                      icon: AppIcon(
                        Icons2.delete,
                        size: IconSize.row,
                        color: Tokens.inkFaint,
                      ),
                      onPressed: () => _delete(d),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _upload() async {
    final doc = await AppServices.instance.media.document();
    if (doc == null || !mounted) return;
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _TitleDialog(fileName: doc.name),
    );
    if (title == null || title.trim().isEmpty) return;
    try {
      if (!mounted) return;
      showMessage(context, 'Uploading…');
      final fileId = await AppServices.instance.media.upload(
        doc,
        purpose: UploadPurpose.document,
        visibility: 'SOCIETY',
      );
      await AppServices.instance.admin.createDocument(
        title: title.trim(),
        category: 'OTHER',
        fileId: fileId,
      );
      if (!mounted) return;
      showMessage(context, 'Document uploaded.');
      setState(() => _revision++);
    } catch (e) {
      if (mounted) showMessage(context, '$e', error: true);
    }
  }

  Future<void> _delete(DocumentRecord d) async {
    final ok = await confirmDialog(
      context,
      title: 'Delete this document?',
      message:
          '“${d.title}” will be removed from the society’s records. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await AppServices.instance.admin.deleteDocument(d.id);
      if (!mounted) return;
      showMessage(context, 'Document deleted.');
      setState(() => _revision++);
    } catch (e) {
      if (mounted) showMessage(context, '$e', error: true);
    }
  }
}

class _TitleDialog extends StatefulWidget {
  const _TitleDialog({required this.fileName});

  final String fileName;

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  late final _controller = TextEditingController(
    text: widget.fileName.replaceAll(RegExp(r'\.[^.]+$'), ''),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Tokens.surface,
      title: const Text('What is this file?'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Title',
          helperText: 'e.g. Lease agreement 2025',
        ),
        onSubmitted: (_) => Navigator.of(context).pop(_controller.text.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          style: FilledButton.styleFrom(backgroundColor: Tokens.accent),
          child: const Text('Upload'),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Tokens.accentTint : Tokens.surface,
      borderRadius: BorderRadius.circular(Tokens.radiusFull),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Tokens.space3,
            vertical: Tokens.space2,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.radiusFull),
            border: Border.all(color: selected ? Tokens.accent : Tokens.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: Tokens.fontFamily,
              fontSize: Tokens.typeSm,
              fontWeight: FontWeight.w500,
              color: selected ? Tokens.accent : Tokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
