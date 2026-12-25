import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';
import 'package:widget_layout_example2/core/config/router/app_navigation.dart';

@RoutePage(name: RouteName.swipeToConfirm)
class SwipeToConfirmPage extends StatefulWidget {
  const SwipeToConfirmPage({super.key});

  @override
  State<SwipeToConfirmPage> createState() => _SwipeToConfirmPageState();
}

class _SwipeToConfirmPageState extends State<SwipeToConfirmPage> {
  late final SwipeToConfirmController _controller;

  SwipeToConfirmStatus _status = SwipeToConfirmStatus.idle;
  bool _simulateFailure = false;
  int _confirmationCount = 0;
  String _lastResult = '还没有确认操作。';

  @override
  void initState() {
    super.initState();
    _controller = SwipeToConfirmController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    if (!mounted) return;
    setState(() {
      _lastResult = '正在处理订单……';
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (_simulateFailure) {
      throw StateError('模拟请求失败，请关闭失败开关后重试。');
    }

    if (!mounted) return;
    setState(() {
      _confirmationCount++;
      _lastResult = '订单已确认，这是第 $_confirmationCount 次成功确认。';
    });
  }

  void _handleError(Object error, StackTrace stackTrace) {
    if (!mounted) return;
    setState(() {
      _lastResult = error.toString().replaceFirst('Bad state: ', '');
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_lastResult)));
  }

  void _handleStatusChanged(SwipeToConfirmStatus status) {
    if (!mounted) return;
    setState(() {
      _status = status;
    });
  }

  void _resetController() {
    _controller.reset();
    setState(() {
      _status = SwipeToConfirmStatus.idle;
      _lastResult = '已通过控制器重置。';
    });
  }

  String _statusLabel(SwipeToConfirmStatus status) {
    switch (status) {
      case SwipeToConfirmStatus.idle:
        return 'idle';
      case SwipeToConfirmStatus.dragging:
        return 'dragging';
      case SwipeToConfirmStatus.loading:
        return 'loading';
      case SwipeToConfirmStatus.success:
        return 'success';
      case SwipeToConfirmStatus.failure:
        return 'failure';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('swipe_to_confirm')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _IntroCard(colorScheme: colorScheme),
          const SizedBox(height: 16),
          _SectionCard(
            title: '1. 基础用法：异步成功',
            description: '把业务请求放进 onConfirm。Future 完成后，按钮会显示成功状态，并在指定时间后自动复位。',
            child: SwipeToConfirm(
              text: '向右滑动确认订单',
              onConfirm: _confirmOrder,
              onError: _handleError,
              resetAfterSuccess: const Duration(seconds: 2),
              onStatusChanged: _handleStatusChanged,
              shimmer: true,
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: '2. 失败处理：onError',
            description: '打开失败开关后，onConfirm 抛出异常，组件显示 failure 状态并自动回到起点。',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '模拟请求失败',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    Switch(
                      value: _simulateFailure,
                      onChanged: (bool value) {
                        setState(() {
                          _simulateFailure = value;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwipeToConfirm.adaptive(
                  text: '向右滑动测试失败',
                  onConfirm: _confirmOrder,
                  onError: _handleError,
                  onStatusChanged: _handleStatusChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: '3. Controller：读取状态和编程式操作',
            description:
                'Controller 可以读取当前状态，也可以调用 confirm() 触发确认，或调用 reset() 复位滑块。',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Chip(label: Text('status: ${_statusLabel(_status)}')),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _lastResult,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwipeToConfirm(
                  text: '向右滑动确认（Controller）',
                  controller: _controller,
                  onConfirm: _confirmOrder,
                  onError: _handleError,
                  onStatusChanged: _handleStatusChanged,
                  thumbColor: colorScheme.secondary,
                  progressColor: colorScheme.secondary.withValues(alpha: 0.24),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: _controller.confirm,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('调用 confirm()'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _resetController,
                      icon: const Icon(Icons.refresh),
                      label: const Text('调用 reset()'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: '关键参数',
            description: '常用参数可以覆盖默认外观和交互行为。',
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _ParameterRow(name: 'text', description: '滑轨上的提示文案。'),
                _ParameterRow(name: 'onConfirm', description: '滑动完成后的同步或异步回调。'),
                _ParameterRow(
                  name: 'onError',
                  description: '接收 onConfirm 抛出的异常。',
                ),
                _ParameterRow(
                  name: 'resetAfterSuccess',
                  description: '成功状态持续多久后自动复位。',
                ),
                _ParameterRow(
                  name: 'controller',
                  description: '读取状态，或从代码调用 confirm()/reset()。',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.swipe_right_alt, color: colorScheme.onPrimaryContainer),
            const SizedBox(height: 12),
            Text(
              '用滑动手势确认重要操作',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '适合支付、删除、提交订单等不希望被误触发的操作。组件原生支持异步状态、错误反馈、无障碍和键盘确认。',
              style: TextStyle(color: colorScheme.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(description),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _ParameterRow extends StatelessWidget {
  const _ParameterRow({required this.name, required this.description});

  final String name;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: <InlineSpan>[
            TextSpan(
              text: '$name  ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: description),
          ],
        ),
      ),
    );
  }
}
