import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/features/parental/widgets/delete_confirm_dialog.dart';

void main() {
  testWidgets('点删除返回 true', (tester) async {
    BuildContext? ctx;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) { ctx = c; return const Scaffold(body: SizedBox()); }),
    ));
    final future = showDeleteConfirmDialog(ctx!, title: '测试', content: '影响范围');
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(await future, true);
  });

  testWidgets('点取消返回 false', (tester) async {
    BuildContext? ctx;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) { ctx = c; return const Scaffold(body: SizedBox()); }),
    ));
    final future = showDeleteConfirmDialog(ctx!, title: '测试', content: '影响范围');
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await future, false);
  });
}
