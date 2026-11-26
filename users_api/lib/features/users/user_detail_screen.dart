import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/users/user.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({super.key, required this.user});

  Future<void> _openUri(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final website = user.website;
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.email),
              title: Text(user.email),
              subtitle: Text('ID: ${user.id} · @${user.username}'),
              onTap: () =>
                  _openUri(context, Uri(scheme: 'mailto', path: user.email)),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.phone),
              title: Text(user.phone),
              subtitle: Text('Digits: ${user.phoneDigits}'),
              onTap: () =>
                  _openUri(context, Uri(scheme: 'tel', path: user.phoneDigits)),
            ),
          ),
          if (website != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.language),
                title: Text(website),
                onTap: () => _openUri(context, Uri.parse('https://$website')),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Address',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Divider(),
                  Text('${user.address.street}, ${user.address.suite}'),
                  Text('${user.address.city}, ${user.address.zipcode}'),
                  Text(
                    'Geo: (${user.address.geo.lat}, ${user.address.geo.lng})',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Company',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Divider(),
                  Text(
                    user.company.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('"${user.company.catchPhrase}"'),
                ],
              ),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copy token to clipboard'),
              onPressed: () async {
                final token = context.read<AuthModel>().token ?? '';
                await Clipboard.setData(ClipboardData(text: token));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Token copied to clipboard')),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
