import 'package:flutter/material.dart';

const Color kBrandOrange = Color(0xFFF7941D);
const Color kBrandGreen = Color(0xFF00793F);

/// Branded loading indicator used instead of a bare spinner.
class AppLoading extends StatelessWidget {
  final String? label;
  const AppLoading({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(color: kBrandOrange, strokeWidth: 3.5),
          ),
          if (label != null) ...[
            const SizedBox(height: 14),
            Text(label!, style: const TextStyle(color: Colors.black54, fontSize: 13)),
          ],
        ],
      ),
    );
  }
}

/// Friendly error panel with a retry button.
class AppErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final bool arabic;
  const AppErrorView({super.key, required this.message, this.onRetry, this.arabic = false});

  @override
  Widget build(BuildContext context) {
    final offline = message.toLowerCase().contains('internet') || message.contains('الإنترنت');
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: kBrandOrange.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                size: 44,
                color: kBrandOrange,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(arabic ? 'إعادة المحاولة' : 'Try again'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                ),
              ),
            ],
            // These pages only have a hairline app bar, so give a way out
            if (Navigator.of(context).canPop()) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(arabic ? 'رجوع' : 'Go back'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty list placeholder.
class AppEmptyView extends StatelessWidget {
  final String message;
  final IconData icon;
  const AppEmptyView({super.key, required this.message, this.icon = Icons.inbox_rounded});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Colors.black26),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black45),
            ),
          ],
        ),
      ),
    );
  }
}

/// One consistent snackbar for success and failure feedback.
void showAppSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: error ? const Color(0xFFC62828) : kBrandGreen,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: error ? 4 : 2),
      ),
    );
}
