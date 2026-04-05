/// Maps to a future `inventory_items` (or similar) table — stub for layer wiring.
class StockRow {
  const StockRow({
    required this.skuId,
    required this.quantity,
  });

  final String skuId;
  final double quantity;
}
