import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/profile/profile_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/new_user_screen.dart';
import 'package:users_api/features/users/user_detail_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/widgets/offline_banner.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final cityFilter = context.watch<SettingsModel>().city;
    final visibleUsers = cityFilter == null
        ? m.items
        : m.items.where((u) => u.address.city == cityFilter).toList();

    final appBar = AppBar(
      title: const Text('Users'),
      actions: [
        IconButton(
          icon: const Icon(Icons.person),
          onPressed: () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
          },
        ),
      ],
    );

    if (m.loading) {
      return Scaffold(
        appBar: appBar,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final ApiException? error = m.error;
    switch (error) {
      case null:
        return Scaffold(
          appBar: appBar,
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openNewUserForm(context),
            child: const Icon(Icons.add),
          ),
          body: Column(
            children: [
              if (m.fromCache) OfflineBanner(onRetry: m.load),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: m.load,
                  child: ListView.separated(
                    itemCount: visibleUsers.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final user = visibleUsers[index];
                      return ListTile(
                        title: Text(user.name),
                        subtitle: Text('${user.email} • ${user.address.city}'),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => UserDetailScreen(user: user),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );

      case NoConnectionException():
        return Scaffold(
          appBar: appBar,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No Internet Connection'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: m.load, child: const Text('Retry')),
              ],
            ),
          ),
        );

      case NotFoundException() || UnauthorizedException():
        return Scaffold(
          appBar: appBar,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.amber),
                const SizedBox(height: 16),
                const Text('Access error or resource not found'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: m.load, child: const Text('Retry')),
              ],
            ),
          ),
        );

      case ServerException(:final status):
        return Scaffold(
          appBar: appBar,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.dns, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Server Error ($status)'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: m.load, child: const Text('Retry')),
              ],
            ),
          ),
        );

      case BadResponseException():
        return Scaffold(
          appBar: appBar,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.bug_report, size: 64, color: Colors.orange),
                const SizedBox(height: 16),
                const Text('Bad response format'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: m.load, child: const Text('Retry')),
              ],
            ),
          ),
        );
    }
  }

  void _openNewUserForm(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const NewUserScreen()));
  }
}
