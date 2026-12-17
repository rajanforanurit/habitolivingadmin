import 'package:habitoliving_shared/services/errors.dart';
import 'package:flutter/material.dart';

import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/services/media_service.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/authed_image.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';

/// A staff member's photo, or their initials when there is none.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({
    super.key,
    required this.name,
    this.photoFileId,
    this.size = 44,
  });

  final String name;
  final String? photoFileId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = InitialsAvatar(name: name, size: size);
    final id = photoFileId;
    if (id == null || id.isEmpty) return initials;
    return ClipOval(
      child: AuthedImage(
        key: ValueKey(id),
        fileId: id,
        width: size,
        height: size,
        fallback: initials,
      ),
    );
  }
}

/// The optional photo of a guard, staff member, vendor or Daily Help while it
/// is being edited. Photos are never required.
class StaffPhoto extends ChangeNotifier {
  StaffPhoto({String? savedFileId}) : _saved = savedFileId;

  final String? _saved;
  PickedFile? _picked;
  String? _uploadedId;
  bool _removed = false;

  PickedFile? get picked => _picked;
  String? get savedFileId => _removed ? null : _saved;
  bool get hasPhoto => _picked != null || savedFileId != null;

  /// True when the saved photo should be deleted (send `photoFileId: null`).
  bool get removeRequested => _removed && _picked == null && _saved != null;

  void pick(PickedFile file) {
    _picked = file;
    _uploadedId = null;
    _removed = false;
    notifyListeners();
  }

  void remove() {
    _picked = null;
    _uploadedId = null;
    _removed = true;
    notifyListeners();
  }

  /// Uploads a newly picked photo (once, even if the save is retried) and
  /// returns its file id; null when no new photo was picked.
  Future<String?> upload({
    UploadPurpose purpose = UploadPurpose.staff,
  }) async {
    final file = _picked;
    if (file == null) return null;
    return _uploadedId ??= await AppServices.instance.media.upload(
      file,
      purpose: purpose,
    );
  }

  /// The `photoFileId` entry for a create or update request: the new file id,
  /// null to remove the saved photo, or nothing when unchanged.
  Future<Map<String, dynamic>> requestField({
    UploadPurpose purpose = UploadPurpose.staff,
  }) async {
    final id = await upload(purpose: purpose);
    if (id != null) return {'photoFileId': id};
    if (removeRequested) return {'photoFileId': null};
    return const {};
  }
}

/// Avatar with "Add photo (optional)" / "Change photo" and "Remove".
class StaffPhotoField extends StatelessWidget {
  const StaffPhotoField({
    super.key,
    required this.photo,
    required this.name,
    this.enabled = true,
  });

  final StaffPhoto photo;
  final String name;
  final bool enabled;

  Future<void> _choose(BuildContext context) async {
    final camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(sheet, true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheet, false),
            ),
          ],
        ),
      ),
    );
    if (camera == null) return;
    try {
      final media = AppServices.instance.media;
      final file = await (camera
          ? media.fromCamera(maxSide: 720)
          : media.fromGallery(maxSide: 720));
      if (file != null) photo.pick(file);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(friendlyError(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: photo,
      builder: (context, _) {
        final picked = photo.picked;
        final avatar = picked != null
            ? ClipOval(
                child: Image.memory(
                  picked.bytes,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              )
            : StaffAvatar(
                name: name.trim().isEmpty ? '?' : name,
                photoFileId: photo.savedFileId,
                size: 64,
              );
        return Row(
          children: [
            avatar,
            const SizedBox(width: Tokens.space3),
            Expanded(
              child: Wrap(
                spacing: Tokens.space2,
                runSpacing: Tokens.space1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: enabled ? () => _choose(context) : null,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(
                      photo.hasPhoto ? 'Change photo' : 'Add photo (optional)',
                    ),
                  ),
                  if (photo.hasPhoto)
                    TextButton(
                      onPressed: enabled ? photo.remove : null,
                      child: const Text('Remove'),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
