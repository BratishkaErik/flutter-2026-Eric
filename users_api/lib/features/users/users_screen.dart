import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/profile/profile_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/user.dart';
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
          appBar: AppBar(title: const Text('Users')),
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
          appBar: AppBar(title: const Text('Users')),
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
          appBar: AppBar(title: const Text('Users')),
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
          appBar: AppBar(title: const Text('Users')),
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

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<NewUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final draft = User(
      id: 0,
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      phone: '123-456-7890',
      address: const Address(
        street: 'Main St',
        suite: 'Apt 1',
        city: 'Metropolis',
        zipcode: '12345',
        geo: Geo(lat: 0.0, lng: 0.0),
      ),
      company: (name: 'Default Co', catchPhrase: 'Innovation first'),
    );

    final model = context.read<UsersModel>();
    final success = await model.createUser(draft);

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(model.error?.toString() ?? 'Failed to create user'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New User')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a username';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
