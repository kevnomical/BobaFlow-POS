/// Contract for inventory reads/writes; implemented in [data].
abstract class InventoryRepository {
  /// Placeholder until catalog and stock models are wired to Supabase.
  Future<int> countTrackedSkus();
}
