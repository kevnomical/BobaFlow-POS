import '../../domain/repositories/inventory_repository.dart';

/// Supabase-backed implementation once `skus` / stock tables exist.
class InventoryRepositoryImpl implements InventoryRepository {
  @override
  Future<int> countTrackedSkus() async {
    return 0;
  }
}
