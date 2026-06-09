// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/oss_licenses.dart';

/// Screen displaying all open source licenses used in the app.
///
/// This screen allows users to browse the incredible underlying code
/// from the open source community that makes Safeword possible.
class OssLicensesScreen extends StatelessWidget {
  const OssLicensesScreen({super.key});

  @override
  Widget build(final BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Open Source Licenses'),
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Text(
                'Safeword is built on the shoulders of giants. '
                'We gratefully acknowledge the open source community '
                'whose work makes projects like this possible.',
                style: TextStyle(fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                '${allDependencies.length} packages',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: allDependencies.length,
                itemBuilder: (final context, final index) {
                  final package = allDependencies[index];
                  return _PackageTile(package: package);
                },
              ),
            ),
          ],
        ),
      );
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({required this.package});

  final Package package;

  @override
  Widget build(final BuildContext context) => ListTile(
        title: Text(package.name),
        subtitle: Text(
          package.description.isNotEmpty
              ? package.description
              : 'No description available',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (final context) => _PackageDetailScreen(package: package),
          ),
        ),
      );
}

class _PackageDetailScreen extends StatelessWidget {
  const _PackageDetailScreen({required this.package});

  final Package package;

  @override
  Widget build(final BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(package.name),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (package.description.isNotEmpty) ...[
                Text(
                  package.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
              ],
              if (package.homepage != null && package.homepage!.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(Icons.link, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        package.homepage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              if (package.version != null) ...[
                Text(
                  'Version: ${package.version}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
              ],
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'License',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  (package.license != null && package.license!.isNotEmpty)
                      ? package.license!
                      : 'No license text available',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
