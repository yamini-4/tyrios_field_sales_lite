import 'package:core_common/core_common.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLeadsRepository extends Mock implements LeadsRepository {}

void main() {
  late _MockLeadsRepository repository;
  late InMemorySessionManager sessionManager;

  setUpAll(() {
    registerFallbackValue(LeadStatus.newLead);
  });

  setUp(() {
    repository = _MockLeadsRepository();
    sessionManager = InMemorySessionManager();
    sessionManager.updateSession(
      UserSession(
        userId: 'usr_rep_1',
        email: 'rep1@tyrios.test',
        role: UserRole.rep,
        accessToken: 'jwt',
        refreshToken: 'rt',
        expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      ),
    );
  });

  tearDown(() async {
    await sessionManager.dispose();
  });

  Widget buildTestWidget({required VoidCallback onSaved}) {
    return MaterialApp(
      home: BlocProvider<LeadFormCubit>(
        create: (_) => LeadFormCubit(repository, sessionManager),
        child: LeadFormPage(onSaved: onSaved),
      ),
    );
  }

  testWidgets(
    'validates required fields and Indian mobile format before allowing submission',
    (tester) async {
      var savedCallbackCount = 0;
      when(
        () => repository.createLead(
          name: any(named: 'name'),
          company: any(named: 'company'),
          phone: any(named: 'phone'),
          status: any(named: 'status'),
          assignedTo: any(named: 'assignedTo'),
        ),
      ).thenAnswer(
        (_) async => Success<Lead>(
          Lead(
            id: 'uuid-1',
            name: 'Ramesh Gowda',
            company: 'Sri Krishna Provision Store',
            phone: '+91 9845011201',
            status: LeadStatus.newLead,
            assignedTo: 'rep1@tyrios.test',
            version: 1,
            updatedAt: DateTime.utc(2026, 6, 1),
            isPendingSync: true,
          ),
        ),
      );

      await tester.pumpWidget(
        buildTestWidget(onSaved: () => savedCallbackCount++),
      );

      // 1. Submit empty form -> shows all required field errors
      await tester.tap(find.byKey(const Key('lead_save_button')));
      await tester.pump();

      expect(find.text('Contact name is required.'), findsOneWidget);
      expect(find.text('Company / store name is required.'), findsOneWidget);
      expect(find.text('Phone number is required.'), findsOneWidget);
      expect(savedCallbackCount, 0);

      // 2. Enter valid name & company, but invalid Indian mobile (starts with 5 / wrong digits)
      await tester.enterText(
        find.byKey(const Key('lead_name_field')),
        'Ramesh Gowda',
      );
      await tester.enterText(
        find.byKey(const Key('lead_company_field')),
        'Sri Krishna Provision Store',
      );
      await tester.enterText(
        find.byKey(const Key('lead_phone_field')),
        '5123456789',
      );
      await tester.tap(find.byKey(const Key('lead_save_button')));
      await tester.pump();

      expect(
        find.text('Enter a valid Indian mobile number (e.g. +91 9845011201).'),
        findsOneWidget,
      );
      expect(savedCallbackCount, 0);

      // 3. Enter valid Indian mobile (+91 9845011201) -> submits cleanly
      await tester.enterText(
        find.byKey(const Key('lead_phone_field')),
        '+91 9845011201',
      );
      await tester.tap(find.byKey(const Key('lead_save_button')));
      await tester.pumpAndSettle();

      expect(savedCallbackCount, 1);
      verify(
        () => repository.createLead(
          name: 'Ramesh Gowda',
          company: 'Sri Krishna Provision Store',
          phone: '+91 9845011201',
          status: LeadStatus.newLead,
          assignedTo: 'rep1@tyrios.test',
        ),
      ).called(1);
    },
  );
}
