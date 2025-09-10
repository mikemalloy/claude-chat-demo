import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:claude_chat_demo/main.dart';
import 'package:claude_chat_demo/providers/chat_provider.dart';
import 'package:claude_chat_demo/screens/chat_screen.dart';

void main() {
  testWidgets('ChatScreen displays welcome message when no messages', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => ChatProvider(),
          child: const ChatScreen(),
        ),
      ),
    );

    expect(find.text('Welcome to Claude Chat'), findsOneWidget);
    expect(find.text('Start a conversation with Claude'), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
  });

  testWidgets('ChatScreen has AppBar with correct title', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => ChatProvider(),
          child: const ChatScreen(),
        ),
      ),
    );

    expect(find.text('Claude Chat'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('ChatInput has correct placeholder text', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => ChatProvider(),
          child: const ChatScreen(),
        ),
      ),
    );

    expect(find.text('Message Claude...'), findsOneWidget);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
  });
}