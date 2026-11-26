import 'package:flutter/material.dart';
import 'package:users_api/core/api/api_exception.dart';

class UsersErrorView extends StatelessWidget {
  const UsersErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, color, message) = switch (error) {
      NoConnectionException() => (Icons.wifi_off, Colors.grey, 'No connection'),
      NotFoundException() || UnauthorizedException() => (
        Icons.error_outline,
        Colors.amber,
        'Access error or resource not found',
      ),
      ServerException(:final status) => (
        Icons.dns,
        Colors.red,
        'Server Error ($status)',
      ),
      BadResponseException() => (
        Icons.bug_report,
        Colors.orange,
        'Bad response format',
      ),
    };

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: color),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
