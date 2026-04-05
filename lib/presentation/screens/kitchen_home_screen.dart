import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/boba_colors.dart';
import '../providers/auth_providers.dart';
import '../providers/inventory_providers.dart';
import '../widgets/thumb_zone.dart';

class KitchenHomeScreen extends ConsumerWidget {
  const KitchenHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(trackedSkuCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BobaFlow'),
        actions: [
          IconButton(
            onPressed: () {},
            tooltip: 'Scan',
            icon: Icon(LucideIcons.scanBarcode),
          ),
          IconButton(
            onPressed: () => ref.read(currentStaffProvider.notifier).logout(),
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Kitchen mode',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Dark theme only — optimized for BOH tablets.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.package2,
                        size: 40,
                        color: BobaColors.brownSugar,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tracked SKUs',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            countAsync.when(
                              data: (n) => Text(
                                '$n (connect Supabase + catalog to populate)',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              loading: () => const LinearProgressIndicator(),
                              error: (e, _) => Text(
                                'Error: $e',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.error,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ThumbZone(
                child: FilledButton.icon(
                  onPressed: () {},
                  icon: Icon(LucideIcons.clipboardList),
                  label: const Text('Start cycle count'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
