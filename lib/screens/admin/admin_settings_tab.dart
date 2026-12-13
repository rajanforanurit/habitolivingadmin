import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/ui/icons.dart';
import 'package:habitoliving_shared/ui/tokens.dart';
import 'package:habitoliving_shared/ui/widgets/app_scaffold.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import '../change_password_screen.dart';
import '../documents_screen.dart';
import '../lost_found_screen.dart';
import '../notifications_inbox_screen.dart';
import '../settings_screen.dart';
import 'gates_screen.dart';
import 'guards_screen.dart';
import 'maids_screen.dart';
import '../calls/call_contacts_screen.dart';
import 'community_moderation_screen.dart';
import 'emergency_alarms_screen.dart';
import 'helpdesk_screen.dart';
import 'platform_monitor_screen.dart';
import 'society_info_screen.dart';
import 'amenities_screen.dart';
import 'marketplace_admin_screen.dart';
import 'property_admin_screen.dart';
import 'polls_screen.dart';
import 'posts_screen.dart';
import 'incidents_screen.dart';
import 'emergency_contacts_screen.dart';
import 'setup/roles_screen.dart';
import 'setup/staff_screen.dart';
import 'vendors_screen.dart';

class AdminSettingsTab extends StatelessWidget {
  const AdminSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AppServices.instance.session;
    final name = session.displayName;
    final permissions = session.identity?.permissions;

    Widget protectedRow({
      required String title,
      required String subtitle,
      required IconData icon,
      required String permission,
      required WidgetBuilder page,
    }) {
      final allowed = permissions?.contains(permission) ?? true;
      return ListRow(
        title: title,
        subtitle: allowed ? subtitle : 'Restricted by your society role',
        icon: icon,
        trailing: allowed ? null : const Icon(Icons.lock_outline, size: 18),
        onTap: allowed
            ? () => Navigator.of(context).push(MaterialPageRoute(builder: page))
            : null,
      );
    }

    return AppScaffold(
      title: 'Settings',
      subtitle: session.societyName,
      showBack: false,
      body: ListView(
        padding: const EdgeInsets.only(bottom: Tokens.space8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: _ProfileCard(
              name: name,
              email: currentIdentity()?.user.email ?? '',
              mobile: currentIdentity()?.user.mobile ?? '',
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ),

          const SizedBox(height: Tokens.space6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: SectionLabel('Building'),
          ),
          const SizedBox(height: Tokens.space2),
          Panel(
            margin: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Column(
              children: [
                ListRow(
                  title: 'Property details',
                  subtitle:
                      'Towers, units and hospitals (set by the platform team)',
                  icon: Icons2.property,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SocietyInfoScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                protectedRow(
                  title: 'Roles and permissions',
                  subtitle: 'What each role can do',
                  icon: Icons2.roles,
                  permission: 'role:manage',
                  page: (_) => const RolesScreen(),
                ),
                const Hairline(),
                ListRow(
                  title: 'Gates',
                  subtitle: 'Where guards are posted',
                  icon: Icons2.gate,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GatesScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Guards',
                  subtitle: 'Who watches the gates',
                  icon: Icons2.guard,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GuardsScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Staff',
                  subtitle: 'Helpers the society employs',
                  icon: Icons2.staff,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StaffScreen()),
                  ),
                ),
                const Hairline(),
                protectedRow(
                  title: 'Vendors',
                  subtitle: 'Companies the society hires · add photos',
                  icon: Icons2.vendors,
                  permission: 'vendor:manage',
                  page: (_) => const VendorsScreen(),
                ),
                const Hairline(),
                ListRow(
                  title: 'Daily Help',
                  subtitle: 'Profiles, mobile numbers and flat assignments',
                  icon: Icons.people_outline_rounded,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MaidsScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Amenities',
                  subtitle: 'Gym, clubhouse, pool — and bookings',
                  icon: Icons2.amenities,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AmenitiesScreen()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: Tokens.space6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: SectionLabel('Safety and communication'),
          ),
          const SizedBox(height: Tokens.space2),
          Panel(
            margin: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Column(
              children: [
                ListRow(
                  title: 'Emergencies',
                  subtitle: 'Live alarms, who raised them, responses',
                  icon: Icons2.panic,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EmergencyAlarmsScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Helpdesk',
                  subtitle: 'Plumber, mechanic, doctor and other numbers',
                  icon: Icons2.directory,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HelpdeskScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Calls',
                  subtitle: 'Call residents and guards in the app',
                  icon: Icons2.phone,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CallContactsScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                protectedRow(
                  title: 'Platform',
                  subtitle: 'Sign-ins and access errors in your society',
                  icon: Icons2.monitoring,
                  permission: 'platform:read',
                  page: (_) => const PlatformMonitorScreen(),
                ),
              ],
            ),
          ),

          const SizedBox(height: Tokens.space6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: SectionLabel('Shared'),
          ),
          const SizedBox(height: Tokens.space2),
          Panel(
            margin: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Column(
              children: [
                ListRow(
                  title: 'Documents',
                  subtitle: 'Society documents and notices',
                  icon: Icons2.documents,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DocumentsScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Emergency contacts',
                  subtitle: 'The numbers residents dial',
                  icon: Icons2.emergency,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EmergencyContactsScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Incidents',
                  subtitle: 'Security reports and their status',
                  icon: Icons2.incidents,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const IncidentsScreen()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: Tokens.space6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: SectionLabel('Community'),
          ),
          const SizedBox(height: Tokens.space2),
          Panel(
            margin: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Column(
              children: [
                ListRow(
                  title: 'Marketplace',
                  subtitle: 'Listings, categories and reports',
                  icon: Icons2.marketplace,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const MarketplaceAdminScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Property',
                  subtitle: 'Property listings and reports',
                  icon: Icons2.property,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PropertyAdminScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Polls',
                  subtitle: 'Ask the society, count the votes',
                  icon: Icons2.poll,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PollsScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Community posts',
                  subtitle: 'Review pending, approved and rejected posts',
                  icon: Icons2.community,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CommunityModerationScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Published posts',
                  subtitle: 'Remove a post that is already live',
                  icon: Icons2.community,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PostsScreen()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: Tokens.space6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: SectionLabel('On site'),
          ),
          const SizedBox(height: Tokens.space2),
          Panel(
            margin: const EdgeInsets.symmetric(horizontal: Tokens.gutter),
            child: Column(
              children: [
                // The audit log is no longer listed here. Its records are kept
                // and still written; only this menu entry was removed.
                ListRow(
                  title: 'Emergency numbers',
                  subtitle: 'Society emergency contacts',
                  icon: Icons2.emergency,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EmergencyContactsScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Lost and found',
                  subtitle: 'What has been handed in',
                  icon: Icons2.lostFound,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LostFoundScreen()),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Notifications',
                  subtitle: 'Everything sent to residents',
                  icon: Icons2.notifications,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsInboxScreen(),
                    ),
                  ),
                ),
                const Hairline(),
                ListRow(
                  title: 'Change password',
                  subtitle: 'How you sign in',
                  icon: Icons2.password,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ChangePasswordScreen(),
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.email,
    required this.mobile,
    required this.onTap,
  });

  final String name;
  final String email;
  final String mobile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Panel(
      onTap: onTap,
      child: Row(
        children: [
          InitialsAvatar(name: name, size: 44),
          SizedBox(width: Tokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeBase,
                    fontWeight: FontWeight.w600,
                    color: Tokens.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  [
                    if (email.isNotEmpty) email,
                    mobile,
                  ].where((s) => s.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: Tokens.fontFamily,
                    fontSize: Tokens.typeXs,
                    color: Tokens.inkMuted,
                  ),
                ),
                SizedBox(height: Tokens.space1),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Tokens.space2,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Tokens.surfaceAlt,
                    borderRadius: BorderRadius.circular(Tokens.radiusFull),
                  ),
                  child: Text(
                    'Society admin',
                    style: TextStyle(
                      fontFamily: Tokens.fontFamily,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: Tokens.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppIcon(Icons2.forward, size: IconSize.row, color: Tokens.ink),
        ],
      ),
    );
  }
}
