import 'package:flutter/foundation.dart';

import '../models/user.dart';

class ResidentProperty {
  const ResidentProperty({
    required this.societyId,
    required this.societyName,
    this.flat,
  });

  final String societyId;
  final String societyName;
  final MemberFlat? flat;

  String get key => '$societyId::${flat?.flatId ?? ''}';

  String get title {
    final label = (flat?.label ?? flat?.flatId ?? '').trim();
    return label.isEmpty ? societyName : label;
  }

  String get subtitle => flat == null ? 'No flat linked yet' : societyName;
}

class Session extends ChangeNotifier {
  AuthIdentity? _identity;
  AuthIdentity? get identity => _identity;
  AppUser? get user => _identity?.user;
  bool get isSignedIn => _identity != null;

  String? get activeSocietyId {
    final id = _identity?.activeSocietyId;
    if (id != null) return id;
    final societies = _identity?.societies ?? const [];
    return societies.isEmpty ? null : societies.first.societyId;
  }

  String get userType => _identity?.user.userType ?? '';

  UserRole get role => UserRole.fromWire(userType);

  bool get isSuperAdmin => userType == 'SUPER_ADMIN';
  bool get isSocietyAdmin => userType == 'SOCIETY_ADMIN';
  bool get isGuard => userType == 'GUARD';
  bool get isResident => userType == 'RESIDENT';

  SocietyMembership? get membership {
    final id = activeSocietyId;
    final societies = _identity?.societies ?? const [];
    if (id != null) {
      for (final s in societies) {
        if (s.societyId == id) return s;
      }
    }
    return societies.isEmpty ? null : societies.first;
  }

  List<SocietyMembership> get societies => _identity?.societies ?? const [];

  List<MemberFlat> get flats => _identity?.allFlats ?? const [];

  String get societyName => membership?.societyName ?? 'Society';

  String get displayName => user?.name ?? 'User';

  String? _selectedPropertyKey;

  List<ResidentProperty> get properties {
    final out = <ResidentProperty>[];
    for (final s in societies) {
      if (s.flats.isEmpty) {
        out.add(ResidentProperty(societyId: s.societyId, societyName: s.societyName));
      } else {
        for (final f in s.flats) {
          out.add(
            ResidentProperty(
              societyId: s.societyId,
              societyName: s.societyName,
              flat: f,
            ),
          );
        }
      }
    }
    return out;
  }

  ResidentProperty? get selectedProperty {
    final all = properties;
    if (all.isEmpty) return null;
    final activeId = activeSocietyId;
    final inActive = all.where((p) => p.societyId == activeId).toList();
    final pool = inActive.isEmpty ? all : inActive;
    for (final p in pool) {
      if (p.key == _selectedPropertyKey) return p;
    }
    return pool.first;
  }

  void selectProperty(ResidentProperty property) {
    _selectedPropertyKey = property.key;
    notifyListeners();
  }

  void update(AuthIdentity? identity) {
    _identity = identity;
    notifyListeners();
  }

  void setIdentity(AuthIdentity identity) => update(identity);

  void clear() {
    _identity = null;
    _selectedPropertyKey = null;
    notifyListeners();
  }
}
