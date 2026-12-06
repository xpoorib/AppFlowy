import 'package:appflowy/workspace/presentation/settings/pages/account/account_user_profile.dart';
import 'package:appflowy_ui/appflowy_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_material_app.dart';

void main() {
  group('AccountUserProfile', () {
    Future<void> pumpUserProfile(WidgetTester tester, String name) async {
      await tester.pumpWidget(
        WidgetTestApp(
          child: AppFlowyTheme(
            data: AppFlowyDefaultTheme().light(),
            child: AccountUserProfile(
              name: name,
              iconUrl: '',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'shows the latest profile name and seeds the editor with it',
      (tester) async {
        await pumpUserProfile(tester, 'Cached Name');

        // The displayed name should match the value provided on first build.
        expect(find.text('Cached Name'), findsOneWidget);

        // Simulate the bloc delivering a fresher profile name, e.g. after the
        // settings dialog has loaded the up-to-date data from the backend.
        await pumpUserProfile(tester, 'Fresh Name');

        // The display should now reflect the up-to-date name...
        expect(find.text('Fresh Name'), findsOneWidget);
        // ...and the stale cached one must no longer be shown.
        expect(find.text('Cached Name'), findsNothing);

        // Enter edit mode. The text field must be seeded with the latest name,
        // not the stale cached one. This is the regression covered by #8775.
        await tester.tap(find.byType(AFGhostButton));
        await tester.pumpAndSettle();

        final textField = tester.widget<AFTextField>(find.byType(AFTextField));
        expect(textField.controller?.text, 'Fresh Name');
      },
    );
  });
}
