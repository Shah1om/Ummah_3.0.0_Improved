import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Карточка с единым стилем.
class InfoCard extends StatelessWidget {
  const InfoCard(
      {super.key,
      required this.child,
      this.color,
      this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Сообщение об ошибке с кнопкой повтора.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off,
                size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: const Text('Повторить')),
            ],
          ],
        ),
      ),
    );
  }
}

/// Открывает ссылку во внешнем приложении; при ошибке показывает сообщение.
Future<void> openExternalUrl(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final uri = Uri.parse(url);
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) throw Exception('не открылось');
  } catch (_) {
    messenger?.showSnackBar(
        const SnackBar(content: Text('Не удалось открыть ссылку')));
  }
}
