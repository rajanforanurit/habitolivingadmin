import 'package:habitoliving_shared/services/errors.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/models/admin.dart';
import 'package:habitoliving_shared/models/json.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/format.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/states.dart';
import 'package:habitoliving_shared/ui/widgets/status.dart';
import '../widgets/staff_photo.dart';

/// The companies the society hires (security agency, lift AMC, housekeeping
/// contractor...). The platform team adds and edits vendors; the society
/// admin can add an optional photo or logo to each one here.
class VendorsScreen extends StatefulWidget {
  const VendorsScreen({super.key});

  @override
  State<VendorsScreen> createState() => _VendorsScreenState();
}

class _VendorsScreenState extends State<VendorsScreen> {
  int _revision = 0;
  late Future<PageResult<Vendor>> _vendors = _load();

  Future<PageResult<Vendor>> _load() =>
      AppServices.instance.admin.vendors(limit: 100);

  void _reload() => setState(() {
    _vendors = _load();
    _revision++;
  });

  Future<void> _editPhoto(Vendor vendor) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Tokens.surface,
      builder: (_) => _VendorPhotoSheet(vendor: vendor),
    );
    if (saved == true && mounted) {
      showMessage(context, 'Photo updated.');
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Vendors',
      subtitle: 'Companies the society hires',
      body: FutureBuilder<PageResult<Vendor>>(
        key: ValueKey(_revision),
        future: _vendors,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingList();
          }
          if (snapshot.hasError) {
            return ErrorState(message: snapshot.error!, onRetry: _reload);
          }
          final items = snapshot.data?.items ?? const <Vendor>[];
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons2.vendors,
              title: 'No vendors yet',
              message:
                  'The platform team adds your vendors. Once they are here you '
                  'can add a photo or logo to each one.',
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: Tokens.space8),
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Tokens.space4,
                    0,
                    Tokens.space4,
                    i == items.length - 1 ? 0 : Tokens.space2,
                  ),
                  child: _VendorCard(
                    vendor: items[i],
                    onTap: () => _editPhoto(items[i]),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({required this.vendor, required this.onTap});

  final Vendor vendor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(Tokens.radiusMd),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(Tokens.space3),
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(Tokens.radiusMd),
          border: Border.all(color: Tokens.line),
        ),
        child: Row(
          children: [
            StaffAvatar(name: vendor.name, photoFileId: vendor.photoFileId),
            SizedBox(width: Tokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeSm,
                      fontWeight: FontWeight.w600,
                      color: Tokens.ink,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    [
                      vendor.category,
                      if (vendor.contactName != null) vendor.contactName!,
                      if (vendor.phone != null) Fmt.phone(vendor.phone),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: Tokens.typeXs,
                      color: Tokens.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            StatusBadge.forStatus(
              vendor.status,
              domain: StatusDomain.generic,
              dot: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorPhotoSheet extends StatefulWidget {
  const _VendorPhotoSheet({required this.vendor});

  final Vendor vendor;

  @override
  State<_VendorPhotoSheet> createState() => _VendorPhotoSheetState();
}

class _VendorPhotoSheetState extends State<_VendorPhotoSheet> {
  late final _photo = StaffPhoto(savedFileId: widget.vendor.photoFileId);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _photo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final field = await _photo.requestField();
      if (field.isNotEmpty) {
        await AppServices.instance.admin.setVendorPhoto(
          widget.vendor.id,
          field['photoFileId'] as String?,
        );
      }
      if (mounted) Navigator.of(context).pop(field.isNotEmpty);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = friendlyError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Tokens.space5,
        Tokens.space5,
        Tokens.space5,
        Tokens.space5 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.vendor.name,
            style: TextStyle(
              fontFamily: Tokens.fontFamily,
              fontSize: Tokens.typeMd,
              fontWeight: FontWeight.w600,
              color: Tokens.ink,
            ),
          ),
          SizedBox(height: Tokens.space1),
          Text(
            'Photo or logo is optional. Other details are managed by the '
            'platform team.',
            style: TextStyle(
              fontFamily: Tokens.fontFamily,
              fontSize: Tokens.typeSm,
              color: Tokens.inkMuted,
            ),
          ),
          SizedBox(height: Tokens.space4),
          StaffPhotoField(
            photo: _photo,
            name: widget.vendor.name,
            enabled: !_busy,
          ),
          if (_error != null) ...[
            SizedBox(height: Tokens.space3),
            Text(
              _error!,
              style: TextStyle(
                fontFamily: Tokens.fontFamily,
                fontSize: Tokens.typeSm,
                color: Tokens.danger,
              ),
            ),
          ],
          SizedBox(height: Tokens.space5),
          FilledButton(
            onPressed: _busy ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: Tokens.accent,
              minimumSize: const Size.fromHeight(Tokens.controlHeight),
            ),
            child: Text(_busy ? 'Saving…' : 'Save'),
          ),
        ],
      ),
    );
  }
}
