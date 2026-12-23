import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rdrps_mobile/app/app.dart';
import 'package:rdrps_mobile/app/theme.dart';
import 'package:rdrps_mobile/features/auth/auth_service.dart';
import 'package:rdrps_mobile/features/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('shows login/signup screen, theme toggle, and demo mode entry',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RdrpsApp());
    await tester.pumpAndSettle();

    expect(find.text('RaastaCare'), findsOneWidget);
    expect(find.text('Log In'), findsWidgets);
    expect(find.text('Sign Up'), findsOneWidget);

    // Toggle dark mode and back
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    await tester.tap(find.text('Continue in Demo Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Recent Issues'), findsOneWidget);
  });

  testWidgets('shows citizen home, floating nav bar, and real profile session',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RdrpsApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue in Demo Mode'));
    await tester.pumpAndSettle();

    expect(find.text('Recent Issues'), findsOneWidget);
    expect(find.text('Report road damage'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);

    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('Community Feed'), findsOneWidget);
    expect(find.text('Active Issues'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Reports'), findsOneWidget);
    // Uses actual session identity, never hardcoded Haseeb Ahmad
    expect(find.text('Demo User'), findsOneWidget);
    expect(find.text('Haseeb Ahmad'), findsNothing);
    expect(find.text('Confirmations'), findsNothing);
  });

  testWidgets(
      'report wizard validates empty step 1 and submits into unified store',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RdrpsApp(skipAuth: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Where is the damage?'), findsOneWidget);
    expect(find.text('Area / sector'), findsOneWidget);
    expect(find.text('Road or street'), findsOneWidget);
    expect(find.text('Map preview'), findsOneWidget);

    // Tapping Continue empty shows validation messages instead of silently failing
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the area'), findsOneWidget);
    expect(find.text('Choose the road'), findsOneWidget);
    expect(
      find.text('Tap the map or use area center to place a location pin.'),
      findsOneWidget,
    );

    // Fill Step 1
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('F-7').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('College Road').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use area center'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Tell us what happened'), findsOneWidget);

    // Fill Step 2
    await tester.enterText(
      find.byType(TextFormField),
      'Large sinkhole opening near the college gate crossing',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3 Review shows category and coordinates
    expect(find.text('Check your report'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Coordinates'), findsOneWidget);

    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();

    // Verify new report is also visible on Admin verification queue
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(
      find.text('Large sinkhole opening near the college gate crossing'),
      findsOneWidget,
    );
  });

  testWidgets('bookmarking a report populates Profile Saved tab',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RdrpsApp(skipAuth: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Deep pothole near bus stop').first);
    await tester.pumpAndSettle();

    expect(find.text('Category'), findsOneWidget);
    expect(find.text('Need help with this report?'), findsNothing);

    await tester.tap(find.byTooltip('Save report'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Deep pothole near bus stop'), findsOneWidget);
  });

  testWidgets(
      'authenticated staff user sees sign out and operations preserve state',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var signedOut = false;
    const adminSession = AuthSession(
      userId: 'usr-001',
      email: 'admin@rdrps.pk',
      fullName: 'Ayesha Siddiqui',
      role: 'admin',
      accessToken: 'token',
      isDemo: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: DashboardScreen(
          session: adminSession,
          onSignOut: () => signedOut = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verification queue'), findsOneWidget);
    expect(find.text('Ayesha Siddiqui'), findsOneWidget);
    expect(find.byTooltip('Sign out'), findsOneWidget);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(signedOut, isTrue);
  });

  testWidgets('role navigation opens operations dashboards and preserves crew team',
      (tester) async {
    tester.view.physicalSize = const Size(1100, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RdrpsApp(skipAuth: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    expect(find.text('Verification queue'), findsOneWidget);
    expect(find.text('Deep pothole near bus stop'), findsOneWidget);

    // Switch to Repair Team, select Beta Asphalt Team, complete a task, and verify team does not reset
    await tester.tap(find.text('Repair Team').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alpha Road Crew').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beta Asphalt Team').last);
    await tester.pumpAndSettle();
    expect(find.text('Standing rainwater blocking lane'), findsOneWidget);

    await tester.tap(find.text('Mark complete').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Attach proof photo'));
    await tester.pumpAndSettle();
    expect(
      find.text('Proof photo attached (tap to remove)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Complete task'));
    await tester.pumpAndSettle();

    // Still scoped to Beta Asphalt Team (state was NOT reset!)
    expect(find.text('Completed by Beta Asphalt Team'), findsOneWidget);

    await tester.tap(find.text('Planner').last);
    await tester.pumpAndSettle();
    expect(find.text('Area maintenance'), findsOneWidget);
    expect(find.text('Reports by area'), findsOneWidget);
  });
}
