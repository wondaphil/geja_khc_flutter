
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../core/api_error_message.dart';

class ApiErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const ApiErrorView({
    super.key,
    required this.error,
    required this.onRetry,
  });

  IconData _errorIcon() {
    if (error is DioException) {
      final e = error as DioException;
      final statusCode = e.response?.statusCode;

      if (statusCode == 401 || statusCode == 403) {
        return Icons.lock_outline;
      }

      if (statusCode != null && statusCode >= 500) {
        return Icons.cloud_off_outlined;
      }

      if (statusCode != null) {
        return Icons.error_outline;
      }

      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return Icons.wifi_off_rounded;
      }
    }

    return Icons.error_outline_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final message = ApiErrorMessage.from(error);
    final lines = message.split('\n');

    final title = lines.first.trim();

    final details = lines.length > 1
        ? lines.skip(1).join('\n').trim()
        : 'እባክዎ እንደገና ይሞክሩ።';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Large error icon
              Icon(
                _errorIcon(),
                size: 90,
                color: Colors.grey.shade500,
              ),

              const SizedBox(height: 36),

              // Red error heading
              Text(
                title.startsWith('⚠️') ? title : '⚠️ $title',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 16),

              // Explanation / suggested action
              Text(
                details,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 36),

              // Retry button
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('ደግመው ይሞክሩ'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
