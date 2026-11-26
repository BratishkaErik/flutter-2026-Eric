import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:users_api/core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _infoFuture = PackageInfo.fromPlatform();

  String get _buildMode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: _infoFuture,
        builder: (context, snapshot) {
          final info = snapshot.data;
          final versionText = info == null
              ? 'Loading...'
              : 'Version ${info.version} (${info.buildNumber})';
          final summaryText = info == null
              ? '$_buildMode · ${Env.name} · ${Env.host}'
              : '${info.version} (${info.buildNumber}) · $_buildMode · ${Env.name} · ${Env.host}';

          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(versionText),
                subtitle: Text(summaryText),
              ),
              ListTile(
                leading: const Icon(Icons.build_outlined),
                title: const Text('Build mode'),
                subtitle: Text(_buildMode),
              ),
              const ListTile(
                leading: Icon(Icons.layers_outlined),
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                leading: Icon(Icons.cloud_outlined),
                title: Text('API host'),
                subtitle: Text(Env.host),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Open-source licenses'),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: info?.appName ?? 'Users',
                  applicationVersion: info == null
                      ? null
                      : '${info.version} (${info.buildNumber})',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
