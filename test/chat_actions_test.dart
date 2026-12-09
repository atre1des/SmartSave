import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_save/ai/conversations.dart';
import 'package:smart_save/ai/models.dart';
import 'package:smart_save/data/finance_repository.dart';
import 'package:smart_save/data/providers.dart';
import 'package:smart_save/features/advice/ai_assistant_screen.dart';
import 'package:smart_save/l10n/generated/app_localizations.dart';
import 'package:smart_save/shared/theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> seedChats(FinanceRepository repo) =>
    repo.saveAssistantConversationHistory(
      jsonEncode({
        'activeId': 'first',
        'conversations': [
          {
            'id': 'first',
            'messages': [
              AIMessage.user('Cәлем!').toJson(),
              AIMessage.assistant('**Жауап**').toJson(),
            ],
          },
          {
            'id': 'second',
            'messages': [AIMessage.user('Separate chat').toJson()],
          },
        ],
      }),
    );

Future<AIConversations> loadChats(FinanceRepository repo) async {
  final store = AIConversations(repo);
  while (!store.ready) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  return store;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  test(
    'clear and delete persist separately, and finished requests cannot undo them',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'smartsave-chat-actions',
      );
      addTearDown(() => directory.delete(recursive: true));
      var repo = await FinanceRepository.openForAccount(
        'alice',
        directory: directory.path,
      );
      await seedChats(repo);
      var store = await loadChats(repo);
      final pending = store.begin('Test request')!;
      expect(await store.clear('first'), isFalse);
      expect(await store.delete('first'), isFalse);
      await store.finish(pending, reply: AIMessage.assistant('Test reply'));
      expect(await store.clear('first'), isTrue);
      await store.finish(pending, reply: AIMessage.assistant('Late reply'));
      expect(store.messages, isEmpty);
      expect(store.activeId, 'first');
      expect(store.entries.map((e) => e.key), ['first', 'second']);

      store.dispose();
      await repo.close();
      repo = await FinanceRepository.openForAccount(
        'alice',
        directory: directory.path,
      );
      store = await loadChats(repo);
      expect(store.activeId, 'first');
      expect(store.messages, isEmpty);
      expect(await store.delete('first'), isTrue);
      store.dispose();
      await repo.close();

      repo = await FinanceRepository.openForAccount(
        'alice',
        directory: directory.path,
      );
      store = await loadChats(repo);
      expect(store.activeId, isNull);
      expect(store.entries.single.key, 'second');
      store.startNew();
      await store.select('second');
      expect(store.messages.single.content, 'Separate chat');
      store.dispose();
      await repo.close();

      repo = await FinanceRepository.openForAccount(
        'bob',
        directory: directory.path,
      );
      store = await loadChats(repo);
      expect(store.entries, isEmpty);
      store.dispose();
      await repo.close();
    },
  );

  for (final (language, mode) in [
    ('en', Brightness.light),
    ('kk', Brightness.dark),
    ('ru', Brightness.light),
  ]) {
    testWidgets('localized chat menu actions in $language', (tester) async {
      final repo = await FinanceRepository.open(
        databasePath: inMemoryDatabasePath,
        seed: false,
      );
      addTearDown(repo.close);
      await seedChats(repo);
      final strings = lookupAppLocalizations(Locale(language));
      const channel = MethodChannel('smartsave/chat_share');
      String? shared;
      var shareAvailable = true;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'shareText');
        shared = call.arguments as String;
        return shareAvailable;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [financeRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: buildAppTheme(mode),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AIAssistantScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> menu() async {
        await tester.tap(find.byTooltip(strings.chatActions));
        await tester.pumpAndSettle();
      }

      Future<void> choose(String label) async {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await menu();
      final items = tester.widgetList<PopupMenuItem>(
        find.byWidgetPredicate((widget) => widget is PopupMenuItem),
      );
      expect(items.length, 4);
      final labels = [
        strings.newChat,
        strings.shareChat,
        strings.clearChat,
        strings.deleteChat,
      ];
      expect(
        labels.map((label) => tester.getTopLeft(find.text(label)).dy),
        orderedEquals(
          labels.map((label) => tester.getTopLeft(find.text(label)).dy).toList()
            ..sort(),
        ),
      );
      await choose(strings.shareChat);
      expect(
        shared,
        '${strings.chatSpeakerYou}\nCәлем!\n\n${strings.assistant}\n**Жауап**',
      );
      if (language == 'en') {
        shareAvailable = false;
        String? copied;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await menu();
        await choose(strings.shareChat);
        expect(find.text(strings.copyChatFallback), findsOneWidget);
        await choose(strings.copyChat);
        expect(copied, shared);
      }
      await menu();
      await choose(strings.clearChat);
      expect(find.text(strings.clearChatQuestion), findsOneWidget);
      await choose(strings.cancel);
      expect(find.text('Cәлем!'), findsOneWidget);
      await menu();
      await choose(strings.clearChat);
      await choose(strings.clearChat);
      expect(find.text('Cәлем!'), findsNothing);
      await menu();
      await choose(strings.shareChat);
      expect(find.text(strings.nothingToShare), findsOneWidget);
      await menu();
      await choose(strings.deleteChat);
      expect(find.text(strings.deleteChatQuestion), findsOneWidget);
      await choose(strings.delete);
      await tester.tap(find.byTooltip(strings.conversationHistory));
      await tester.pumpAndSettle();
      final historyEntry = find.text('Separate chat').hitTestable();
      final sheetList = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(historyEntry, 100, scrollable: sheetList);
      await tester.tap(historyEntry);
      await tester.pumpAndSettle();
      expect(find.text('Separate chat'), findsOneWidget);
      await menu();
      await choose(strings.newChat);
      expect(find.text('Separate chat'), findsNothing);
      await tester.tap(find.byTooltip(strings.conversationHistory));
      await tester.pumpAndSettle();
      expect(find.text('Separate chat'), findsOneWidget);
      expect(find.text(strings.untitledChat), findsNothing);
    });
  }
}
