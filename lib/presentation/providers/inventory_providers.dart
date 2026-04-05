import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/inventory_repository_impl.dart';
import '../../domain/repositories/inventory_repository.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepositoryImpl(),
);

final trackedSkuCountProvider = FutureProvider<int>(
  (ref) => ref.watch(inventoryRepositoryProvider).countTrackedSkus(),
);
