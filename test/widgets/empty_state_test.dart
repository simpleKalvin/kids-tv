import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_tv/shared/widgets/empty_state.dart';

void main() {
  testWidgets('显示图标标题副标题', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: EmptyState(icon: Icons.movie, title: '暂无素材', subtitle: '点 + 添加'),
      ),
    ));
    expect(find.text('暂无素材'), findsOneWidget);
    expect(find.text('点 + 添加'), findsOneWidget);
    expect(find.byIcon(Icons.movie), findsOneWidget);
  });

  testWidgets('有 actionLabel 时显示动作按钮，点击触发回调', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: EmptyState(
          icon: Icons.add, title: '空',
          actionLabel: '新增', onAction: () => tapped = true,
        ),
      ),
    ));
    await tester.tap(find.text('新增'));
    expect(tapped, true);
  });
}
