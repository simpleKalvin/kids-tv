import 'package:flutter/material.dart';

/// 4 位 PIN 输入键盘。大点击区，儿童友好风格（家长操作但保持一致视觉）。
///
/// 累计输入数字，满 4 位自动触发 [onComplete] 并清空缓冲，便于再次输入。
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onComplete});

  /// 输入满 4 位时回调，传入完整的 4 位 PIN 字符串。
  final ValueChanged<String> onComplete;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _input = '';

  void _tap(String d) {
    if (_input.length >= 4) return;
    setState(() => _input += d);
    if (_input.length == 4) {
      final pin = _input;
      setState(() => _input = '');
      widget.onComplete(pin);
    }
  }

  void _backspace() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // PIN 圆点指示：已输入位高亮。
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            4,
            (i) => Container(
              margin: const EdgeInsets.all(8),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _input.length
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade300,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // 数字键盘 1-9
        for (final row in [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (final d in row) _key(d)],
            ),
          ),
        // 0 + 删除
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 72), // 左侧占位，使 0 居中
              _key('0'),
              IconButton(
                iconSize: 40,
                icon: const Icon(Icons.backspace_outlined),
                onPressed: _backspace,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _key(String d) => Padding(
        padding: const EdgeInsets.all(8),
        child: SizedBox(
          width: 72,
          height: 72,
          child: ElevatedButton(
            onPressed: () => _tap(d),
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(),
              textStyle: const TextStyle(fontSize: 28),
            ),
            child: Text(d),
          ),
        ),
      );
}
