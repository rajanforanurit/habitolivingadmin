import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitoliving_shared/models/user.dart';
import 'package:habitoliving_shared/services/api_client.dart';
import 'package:habitoliving_shared/services/app_services.dart';
import 'package:habitoliving_shared/ui/widgets/bottom_nav.dart';
import 'package:habitoliving_shared/ui/widgets/primitives.dart';
import 'package:habitolivingadmin/screens/admin/overview_tab.dart';
import 'package:habitolivingadmin/screens/admin/approvals_tab.dart';
import 'package:habitolivingadmin/screens/admin/residents_tab.dart';
import 'package:habitolivingadmin/screens/admin/admin_settings_tab.dart';
import 'package:habitolivingadmin/screens/admin/gates_screen.dart';
import 'package:habitolivingadmin/screens/admin/amenities_screen.dart';
import 'package:habitolivingadmin/screens/admin/emergency_contacts_screen.dart';
import 'package:habitolivingadmin/screens/admin/guards_screen.dart';
import 'package:habitolivingadmin/screens/admin/helpdesk_screen.dart';
import 'package:habitolivingadmin/screens/admin/notices_screen.dart';
import 'package:habitolivingadmin/screens/admin/polls_screen.dart';
import 'package:habitolivingadmin/screens/admin/setup/staff_screen.dart';
import 'package:habitolivingadmin/screens/lost_found_screen.dart';
import 'package:habitolivingadmin/screens/profile_edit_screen.dart';
import 'package:habitolivingadmin/screens/super_admin/super_admin_shell.dart';
import 'package:habitolivingadmin/screens/widgets/future_body.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Map<String, dynamic>? createdGate;
  var gateRequests = 0;
  var failNextGateRequest = false;
  var includeGuard = false;
  var includeBooking = false;
  final adminWrites = <(String, String, Object?)>[];

  setUpAll(() {
    http.runWithClient(
      () => AppServices.instance.api,
      () => MockClient((request) async {
        if (request.method != 'GET') {
          adminWrites.add((
            request.method,
            request.url.path,
            request.body.isEmpty ? null : jsonDecode(request.body),
          ));
        }
        if (request.url.path.endsWith('/admin/guards')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                if (includeGuard)
                  {
                    'id': 'guard-1',
                    'name': 'Test Guard',
                    'phone': '+919876543210',
                    'status': 'ACTIVE',
                  },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/admin/gates')) {
          if (request.method == 'POST') {
            gateRequests++;
            if (failNextGateRequest) {
              failNextGateRequest = false;
              return http.Response(
                '{"success":false,"error":{"code":"GATE_SAVE_FAILED","message":"Could not save gate"}}',
                503,
                headers: {'content-type': 'application/json'},
              );
            }
            createdGate = {
              ...jsonDecode(request.body) as Map<String, dynamic>,
              'id': 'gate-1',
            };
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'data': request.method == 'POST' ? createdGate : [?createdGate],
            }),
            request.method == 'POST' ? 201 : 200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/user/profile')) {
          return http.Response(
            '{"success":false,"error":{"code":"FORBIDDEN","message":"Resident access required"}}',
            403,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/auth/me')) {
          return http.Response(
            '{"success":true,"data":{"user":{"name":"Admin Profile Test","email":"test@example.invalid"}}}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/admin/security/lost-found')) {
          return http.Response(
            '{"success":false,"error":{"code":"ROUTE_NOT_FOUND","message":"Route not found"}}',
            404,
            headers: {'content-type': 'application/json'},
          );
        }
        if (request.url.path.endsWith('/admin/amenities/bookings')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                if (includeBooking)
                  {
                    'id': 'booking-1',
                    'amenityName': 'Gym booking',
                    'status': 'PENDING',
                  },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final collection =
            request.url.path.endsWith('/approvals') ||
            request.url.path.endsWith('/residents') ||
            request.url.path.endsWith('/super-admin/societies') ||
            request.url.path.endsWith('/alerts');
        return http.Response(
          jsonEncode({'success': true, 'data': collection ? [] : {}}),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
  });

  setUp(() {
    createdGate = null;
    gateRequests = 0;
    failNextGateRequest = false;
    includeGuard = false;
    includeBooking = false;
    adminWrites.clear();
  });

  Future<void> mount(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Approvals capsules have the same visible height as Residents', (
    tester,
  ) async {
    Finder surfaceOf(String label) => find.descendant(
      of: find.widgetWithText(CompactFilterChip, label),
      matching: find.byType(Container),
    );

    await tester.pumpWidget(const MaterialApp(home: ResidentsTab()));
    await tester.pumpAndSettle();
    final residentHeight = tester
        .getSize(surfaceOf('Property requests'))
        .height;
    await tester.pumpWidget(const MaterialApp(home: ApprovalsTab()));
    await tester.pumpAndSettle();
    final approvalsHeight = tester.getSize(surfaceOf('To review')).height;
    expect(approvalsHeight, residentHeight);
    expect(
      approvalsHeight,
      lessThan(
        tester
            .getSize(find.widgetWithText(CompactFilterChip, 'To review'))
            .height,
      ),
    );
  });

  testWidgets('Super Admin overview links to societies and platform tools', (
    tester,
  ) async {
    await mount(tester, const SuperAdminShell());
    final view = find.text('View all societies');
    await tester.ensureVisible(view);
    await tester.tap(view);
    await tester.pumpAndSettle();
    expect(find.byTooltip('New society'), findsOneWidget);

    await tester.tap(find.byTooltip('Tools'));
    await tester.pumpAndSettle();
    expect(find.text('Platform tools'), findsOneWidget);
    expect(find.text('Announcements'), findsOneWidget);
  });

  testWidgets(
    'form capsules wrap at their labels instead of taking a row each',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: Wrap(
                spacing: 8,
                children: [
                  CompactFilterChip(
                    label: 'Gardener',
                    selected: true,
                    onTap: () {},
                  ),
                  CompactFilterChip(
                    label: 'Plumber',
                    selected: false,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final first = find.widgetWithText(CompactFilterChip, 'Gardener');
      final second = find.widgetWithText(CompactFilterChip, 'Plumber');
      expect(tester.getSize(first).width, lessThan(160));
      expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);
      expect(
        tester.getTopLeft(first).dx,
        lessThan(tester.getTopLeft(second).dx),
      );
    },
  );

  test(
    'Admin guard, booking, and complaint actions use live API routes',
    () async {
      final api = AppServices.instance.admin;
      await api.deactivateGuard('guard-1');
      await api.removeGuard('guard-1');
      await api.markBooking('booking-1', status: 'approved');
      await api.markBooking(
        'booking-1',
        status: 'rejected',
        reason: 'Closed for maintenance',
      );
      await api.updateComplaintStatus(id: 'complaint-1', status: 'RESOLVED');
      expect(
        [
          for (final (method, path, body) in adminWrites) [method, path, body],
        ],
        [
          [
            'PATCH',
            '/api/v1/admin/guards/guard-1',
            {'status': 'INACTIVE'},
          ],
          ['DELETE', '/api/v1/admin/guards/guard-1', null],
          ['POST', '/api/v1/admin/amenities/bookings/booking-1/approve', {}],
          [
            'POST',
            '/api/v1/admin/amenities/bookings/booking-1/reject',
            {'reason': 'Closed for maintenance'},
          ],
          [
            'PATCH',
            '/api/v1/admin/complaints/complaint-1',
            {'status': 'RESOLVED'},
          ],
        ],
      );
    },
  );

  test('Staff and category creation send required fields', () async {
    final api = AppServices.instance.admin;
    await api.createStaff(
      name: 'Test Staff',
      staffType: 'GARDENER',
      mobile: '+919876543210',
    );
    await api.createCategory(name: 'Home goods', slug: 'home-goods');
    expect(
      [
        for (final (method, path, body) in adminWrites) [method, path, body],
      ],
      [
        [
          'POST',
          '/api/v1/admin/staff',
          {
            'name': 'Test Staff',
            'staffType': 'GARDENER',
            'mobile': '+919876543210',
          },
        ],
        [
          'POST',
          '/api/v1/admin/marketplace/categories',
          {'name': 'Home goods', 'slug': 'home-goods'},
        ],
      ],
    );
  });

  testWidgets('Rejecting a booking sends the reason from the form', (
    tester,
  ) async {
    includeBooking = true;
    await mount(tester, const AmenitiesScreen());
    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    final action = find.text('Reject');
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
    final submit = find.descendant(
      of: find.byType(AlertDialog),
      matching: action,
    );
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a reason'), findsOneWidget);
    expect(adminWrites, isEmpty);
    await tester.enterText(find.byType(TextField), 'Closed for maintenance');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    final (method, path, body) = adminWrites.single;
    expect(method, 'POST');
    expect(path, '/api/v1/admin/amenities/bookings/booking-1/reject');
    expect(body, {'reason': 'Closed for maintenance'});
  });

  testWidgets('the compact dock keeps all five Admin destinations available', (
    tester,
  ) async {
    var selected = 0;
    const labels = [
      'Overview',
      'Approvals',
      'Residents',
      'Reports',
      'Settings',
    ];
    await mount(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          return RoleShell(
            destinations: [
              for (final label in labels)
                NavDestination(
                  icon: Icons.home,
                  activeIcon: Icons.home,
                  label: label,
                ),
            ],
            index: selected,
            onSelected: (index) => setState(() => selected = index),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
    for (final label in labels) {
      expect(find.byTooltip(label), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(selected, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Admin overview keeps its work shortcuts readable at large type',
    (tester) async {
      await mount(tester, const OverviewTab());
      for (final label in [
        'Maid management',
        'Gate & visitors',
        'Guards',
        'Notices',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Admin profile loads through the shared authenticated account route',
    (tester) async {
      await mount(tester, const ProfileEditScreen());
      expect(find.text('Admin Profile Test'), findsOneWidget);
      expect(find.text('Could not load'), findsNothing);
    },
  );

  testWidgets(
    'Settings sections use the same left gutter as the profile card',
    (tester) async {
      await mount(tester, const AdminSettingsTab());
      expect(
        tester.getTopLeft(find.text('Building')).dx,
        tester.getTopLeft(find.text('Settings')).dx,
      );
    },
  );

  testWidgets('Restricted Admin pages show the access requirement', (
    tester,
  ) async {
    await mount(
      tester,
      FutureBody<String>(
        load: () async => throw ApiException(
          'Missing required permission: platform:read',
          statusCode: 403,
          code: 'PERMISSION_DENIED',
        ),
        builder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    expect(find.text('Access restricted'), findsOneWidget);
    expect(find.text('Could not load'), findsNothing);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('Settings marks restricted destinations before loading them', (
    tester,
  ) async {
    final session = AppServices.instance.session;
    addTearDown(session.clear);
    session.update(
      AuthIdentity.fromJson({
        'user': {'id': 'admin', 'name': 'Manager', 'userType': 'SOCIETY_ADMIN'},
        'societies': [],
        'permissions': ['guard:manage'],
      }),
    );
    await mount(tester, const AdminSettingsTab());
    final roles = find.text('Roles and permissions');
    final row = tester.widget<ListRow>(
      find.ancestor(of: roles, matching: find.byType(ListRow)),
    );
    expect(row.subtitle, 'Restricted by your society role');
    expect(row.onTap, isNull);
  });

  testWidgets('Lost and Found identifies a missing backend route', (
    tester,
  ) async {
    await mount(tester, const LostFoundScreen());
    expect(find.text('Requires a backend update'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('Add gate can cancel with a populated name field', (
    tester,
  ) async {
    await mount(tester, const GatesScreen());
    await tester.tap(find.text('Add gate'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'North gate');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Cancel'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(gateRequests, 0);
    expect(find.text('No gates yet'), findsOneWidget);
  });

  testWidgets('A guard edit dialog can be cancelled with the keyboard open', (
    tester,
  ) async {
    includeGuard = true;
    await mount(tester, const GuardsScreen());
    await tester.tap(find.text('Test Guard'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Changed Guard');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Cancel'));
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('Test Guard'), findsOneWidget);
    expect(find.text('Changed Guard'), findsNothing);
  });

  testWidgets(
    'Add gate validates, retains input on failure, and saves once on retry',
    (tester) async {
      failNextGateRequest = true;
      await mount(tester, const GatesScreen());
      await tester.tap(find.text('Add gate'));
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      final add = find.descendant(of: dialog, matching: find.text('Add gate'));
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('Enter a gate name'), findsOneWidget);
      expect(gateRequests, 0);
      await tester.enterText(find.byType(TextField), '  Loading gate  ');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delivery').last);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text(kUnavailableErrorMessage), findsOneWidget);
      expect(find.text('  Loading gate  '), findsOneWidget);
      expect(gateRequests, 1);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(find.text('Loading gate'), findsOneWidget);
      expect(createdGate?['type'], 'DELIVERY');
      expect(gateRequests, 2);
    },
  );

  const forms = <(String, Widget, String?)>[
    ('guard', GuardsScreen(), null),
    ('staff member', StaffScreen(), null),
    ('poll', PollsScreen(), null),
    ('notice', NoticesScreen(), null),
    ('amenity', AmenitiesScreen(), 'Add amenity'),
    ('helpdesk contact', HelpdeskScreen(), 'Add contact'),
    ('emergency number', EmergencyContactsScreen(), 'Add number'),
  ];
  for (final (name, screen, actionLabel) in forms) {
    testWidgets(
      'Admin can open and leave the $name form with the keyboard open',
      (tester) async {
        await mount(tester, screen);
        final action = actionLabel == null
            ? find.byType(FloatingActionButton)
            : find.text(actionLabel);
        await tester.ensureVisible(action);
        await tester.tap(action);
        await tester.pumpAndSettle();
        final field = find.byType(TextField).first;
        await tester.ensureVisible(field);
        await tester.enterText(field, 'Unsubmitted data');
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.binding.handlePopRoute();
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.text('Unsubmitted data'), findsNothing);
        expect(action, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
