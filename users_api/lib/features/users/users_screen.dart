import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/profile/profile_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/settings/settings_screen.dart';
import 'package:users_api/features/users/new_user_screen.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_detail_screen.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/widgets/offline_banner.dart';
import 'package:users_api/features/users/widgets/user_tile.dart';
import 'package:users_api/features/users/widgets/users_empty_view.dart';
import 'package:users_api/features/users/widgets/users_error_view.dart';
import 'package:users_api/features/users/widgets/users_filter_row.dart';
import 'package:users_api/features/users/widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final cities = m.items.map((u) => u.address.city).toSet().toList()..sort();
    final visible = settings.city == null
        ? m.items
        : m.items.where((u) => u.address.city == settings.city).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => _push(context, const ProfileScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _push(context, const SettingsScreen()),
          ),
        ],
      ),
      floatingActionButton: m.loading || m.error != null
          ? null
          : FloatingActionButton(
              onPressed: () => _push(context, const NewUserScreen()),
              child: const Icon(Icons.add),
            ),
      body: _UsersBody(
        model: m,
        visible: visible,
        cities: cities,
        selectedCity: settings.city,
        onSelectCity: (c) => unawaited(settings.setCity(c)),
        onOpenUser: (u) => _push(context, UserDetailScreen(user: u)),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    unawaited(
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen)),
    );
  }
}

class _UsersBody extends StatelessWidget {
  const _UsersBody({
    required this.model,
    required this.visible,
    required this.cities,
    required this.selectedCity,
    required this.onSelectCity,
    required this.onOpenUser,
  });

  final UsersModel model;
  final List<User> visible;
  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onSelectCity;
  final ValueChanged<User> onOpenUser;

  @override
  Widget build(BuildContext context) {
    if (model.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (model.error != null) {
      return UsersErrorView(
        error: model.error!,
        onRetry: () => unawaited(model.load()),
      );
    }
    if (visible.isEmpty) {
      return UsersEmptyView(onRefresh: () => unawaited(model.load()));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (model.fromCache)
          OfflineBanner(onRetry: () => unawaited(model.load())),
        UsersHeader(count: visible.length),
        UsersFilterRow(
          cities: cities,
          selectedCity: selectedCity,
          onSelected: onSelectCity,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: model.load,
            child: ListView.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, index) => UserTile(
                user: visible[index],
                onTap: () => onOpenUser(visible[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
