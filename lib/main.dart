import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://tjqsnvjksyrwkgdwhbcv.supabase.co',
    anonKey: 'sb_publishable_nNP__Jabzs82gJClLQNoXg_VrSquEya',
  );
  runApp(const BobaFlowApp());
}

class BobaFlowApp extends StatelessWidget {
  const BobaFlowApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true, brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFFDFBF9),
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3A2C29), brightness: Brightness.light),
            appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF3A2C29), foregroundColor: Colors.white, elevation: 2),
          ),
          darkTheme: ThemeData(
            useMaterial3: true, brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF221B1A),
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD6A36C), brightness: Brightness.dark),
            appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1A1413), foregroundColor: Colors.white, elevation: 2),
            cardColor: const Color(0xFF2D2422),
          ),
          home: const MainGatekeeper(),
        );
      },
    );
  }
}

class MainGatekeeper extends StatefulWidget {
  const MainGatekeeper({super.key});
  @override
  State<MainGatekeeper> createState() => _MainGatekeeperState();
}

class _MainGatekeeperState extends State<MainGatekeeper> {
  Map<String, dynamic>? _selectedStaff;
  @override
  Widget build(BuildContext context) {
    if (_selectedStaff == null) {
      return PinLoginScreen(onLoginSuccess: (staff) => setState(() => _selectedStaff = staff));
    }
    return InventoryScreen(currentStaff: _selectedStaff!, onLogout: () => setState(() => _selectedStaff = null));
  }
}

// 🔢 LOGIN SCREEN
class PinLoginScreen extends StatefulWidget {
  final Function(Map<String, dynamic>) onLoginSuccess;
  const PinLoginScreen({super.key, required this.onLoginSuccess});
  @override
  State<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  String _pin = "";
  bool _isError = false;

  void _handlePress(String val) async {
    if (_pin.length < 4) {
      setState(() { _pin += val; _isError = false; });
      if (_pin.length == 4) {
        if (_pin == "8080") {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("🎵 DJ kevdussy says: Turn up the vibes!", style: TextStyle(color: Color(0xFF3A2C29), fontWeight: FontWeight.bold)), backgroundColor: Color(0xFFD6A36C), duration: Duration(seconds: 3)));
          final Uri url = Uri.parse('https://open.spotify.com/playlist/0FKguwvpavwVOw2cQQfxUQ?si=0389a4b8421a4b13'); 
          try { if (await canLaunchUrl(url)) await launchUrl(url, mode: LaunchMode.externalApplication); } catch (e) { debugPrint("Could not open playlist"); }
          setState(() { _pin = ""; }); return; 
        }
        final staff = await Supabase.instance.client.from('staff').select().eq('pin_code', _pin).eq('is_active', true).maybeSingle();
        if (staff != null) widget.onLoginSuccess(staff);
        else setState(() { _pin = ""; _isError = true; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1413) : const Color(0xFF3A2C29),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onLongPress: () { if (kDebugMode) widget.onLoginSuccess({'name': 'Dev Mode', 'role': 'admin'}); },
            child: const Text("Rose Tea Lounge", style: TextStyle(color: Color(0xFFD6A36C), fontSize: 32, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
          Text(_isError ? "Invalid PIN" : "Staff Login", style: TextStyle(color: _isError ? Colors.redAccent : Colors.white70)),
          const SizedBox(height: 40),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(margin: const EdgeInsets.symmetric(horizontal: 10), width: 18, height: 18, decoration: BoxDecoration(shape: BoxShape.circle, color: i < _pin.length ? const Color(0xFFD6A36C) : Colors.white12)))),
          const SizedBox(height: 50),
          SizedBox(
            width: 280,
            child: GridView.count(
              shrinkWrap: true, crossAxisCount: 3, mainAxisSpacing: 15, crossAxisSpacing: 15,
              children: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "⌫"].map((val) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white10, shape: const CircleBorder()),
                  onPressed: () {
                    if (val == "C") setState(() => _pin = "");
                    else if (val == "⌫") setState(() => _pin = _pin.isNotEmpty ? _pin.substring(0, _pin.length-1) : "");
                    else _handlePress(val);
                  },
                  child: Text(val, style: const TextStyle(fontSize: 22, color: Colors.white)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// 📦 MASTER INVENTORY SCREEN
class InventoryScreen extends StatefulWidget {
  final Map<String, dynamic> currentStaff;
  final VoidCallback onLogout;
  const InventoryScreen({super.key, required this.currentStaff, required this.onLogout});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _supabase = Supabase.instance.client;
  List<dynamic> _inventory = [];
  bool _isLoading = true;
  String _searchQuery = "";
  
  final List<String> _categories = ['All', 'Tea', 'Dairy', 'Toppings', 'Syrups', 'Powders', 'Ice Cream', 'Food', 'Cups', 'Lids', 'Bags', 'Fruits', 'Fruit Bits', 'Sauces', 'Seasonings', 'Supplies', 'Dubai', 'Matcha', 'Coffee', 'Puree', 'Powder', 'General'];
  final List<String> _brands = ['Rose Tea Lounge', 'Rang', 'Shared'];

  @override
  void initState() { super.initState(); _fetchInitialData(); }

  Future<void> _fetchInitialData() async {
    try {
      final inv = await _supabase.from('inventory').select().order('item_name');
      setState(() { _inventory = inv; _isLoading = false; });
    } catch (e) { debugPrint("Error fetching data: $e"); }
  }

  Future<void> _updateStock(int id, String itemName, int currentStock, int change) async {
    if (change == 0) return;
    final newStock = (currentStock + change) < 0 ? 0 : (currentStock + change);
    try {
      await _supabase.from('inventory').update({'current_stock': newStock}).eq('id', id);
      await _supabase.from('stock_logs').insert({'item_name': itemName, 'change_amount': change, 'final_stock': newStock, 'manager_on_duty': widget.currentStaff['name']});
      await _fetchInitialData();
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("DB Error: $e"), backgroundColor: Colors.red)); }
  }

  // 🧮 SMART CALCULATOR (CASE COUNTING)
  void _showSmartCalculator(Map<String, dynamic> item, int currentStock) {
    int unitsPerBox = item['units_per_box'] ?? 1;
    
    if (unitsPerBox <= 1) {
      final ctrl = TextEditingController(text: currentStock.toString());
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("Update: ${item['item_name']}"),
          content: TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), decoration: const InputDecoration(labelText: "Total Shelf Quantity", border: OutlineInputBorder())),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD6A36C), foregroundColor: const Color(0xFF3A2C29)),
              onPressed: () async {
                final newStock = int.tryParse(ctrl.text);
                if (newStock != null && newStock != currentStock) await _updateStock(item['id'], item['item_name'], currentStock, newStock - currentStock);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text("Save"),
            ),
          ],
        ),
      );
      return;
    }

    int boxes = currentStock ~/ unitsPerBox;
    int loose = currentStock % unitsPerBox;

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          int calcTotal = (boxes * unitsPerBox) + loose;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Count: ${item['item_name']}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text("1 Box = $unitsPerBox units", style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _buildStepper("Full Boxes", boxes, (val) => setModalState(() => boxes = val))),
                      const SizedBox(width: 20),
                      Expanded(child: _buildStepper("Loose Items", loose, (val) => setModalState(() => loose = val))),
                    ],
                  ),
                  const Divider(height: 40),
                  Text("Total Stock: $calcTotal", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: calcTotal < (item['min_threshold'] ?? 5) ? Colors.red : const Color(0xFFD6A36C))),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD6A36C), foregroundColor: const Color(0xFF3A2C29)),
                      onPressed: () async {
                        if (calcTotal != currentStock) await _updateStock(item['id'], item['item_name'], currentStock, calcTotal - currentStock);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text("SAVE TOTAL", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    ),
                  )
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _buildStepper(String label, int value, Function(int) onChanged) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(icon: const Icon(Icons.remove), onPressed: () => value > 0 ? onChanged(value - 1) : null),
              Text("$value", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.add), onPressed: () => onChanged(value + 1)),
            ],
          ),
        )
      ],
    );
  }

  // ⚙️ THE ADMIN HUB
  void _showAdminHub() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Admin Control Center", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Divider(height: 30),
            ListTile(leading: const Icon(Icons.add_box, color: Color(0xFFD6A36C)), title: const Text("Add New Product"), onTap: () { Navigator.pop(ctx); _showEditSheet(null); }),
            ListTile(leading: const Icon(Icons.bar_chart, color: Color(0xFFD6A36C)), title: const Text("Usage Trends Analytics"), onTap: () { Navigator.pop(ctx); _showTrendsReport(); }),
            ListTile(leading: const Icon(Icons.history, color: Color(0xFFD6A36C)), title: const Text("Activity History Logs"), onTap: () { Navigator.pop(ctx); _showHistoryLogs(); }),
            ListTile(leading: const Icon(Icons.shopping_cart, color: Color(0xFFD6A36C)), title: const Text("Pending Orders"), onTap: () { Navigator.pop(ctx); _showOrderSheet(); }),
          ],
        ),
      ),
    );
  }

  // 🪄 THE NEW CONVERSATIONAL EDIT STUDIO (Handles both Add and Edit)
  void _showEditSheet(Map<String, dynamic>? item) {
    final bool isNew = item == null;
    
    final nameCtrl = TextEditingController(text: isNew ? '' : item['item_name']);
    final locCtrl = TextEditingController(text: isNew ? '' : (item['location_code'] ?? ''));
    final thresholdCtrl = TextEditingController(text: isNew ? '5' : (item['min_threshold'] ?? 5).toString());
    
    // The Smart Toggle Logic
    int initialBoxSize = isNew ? 1 : (item['units_per_box'] ?? 1);
    bool isBoxed = initialBoxSize > 1;
    final boxSizeCtrl = TextEditingController(text: initialBoxSize.toString());
    
    String selectedCat = isNew ? 'General' : (_categories.contains(item['category']) ? item['category'] : 'General');
    String selectedBrand = isNew ? 'Shared' : (_brands.contains(item['brand']) ? item['brand'] : 'Shared');

    showModalBottomSheet(
      context: context, 
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(isNew ? "Add New Product" : "Edit Product", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))
                      ]
                    ),
                    const Divider(height: 30),
                    
                    TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Product Name", border: OutlineInputBorder()), textCapitalization: TextCapitalization.words),
                    const SizedBox(height: 15),
                    
                    Row(
                      children: [
                        Expanded(child: TextField(controller: locCtrl, decoration: const InputDecoration(labelText: "Shelf / Fridge Location", border: OutlineInputBorder()))),
                        const SizedBox(width: 10),
                        Expanded(child: DropdownButtonFormField<String>(value: selectedBrand, items: _brands.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(), onChanged: (val) => setSheetState(() => selectedBrand = val!), decoration: const InputDecoration(labelText: "Brand", border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 15),
                    
                    DropdownButtonFormField<String>(value: selectedCat, items: _categories.where((c) => c != 'All').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (val) => setSheetState(() => selectedCat = val!), decoration: const InputDecoration(labelText: "Category", border: OutlineInputBorder())),
                    const SizedBox(height: 20),
                    
                    // Plain English labels
                    const Text("Stock Management", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFD6A36C))),
                    const SizedBox(height: 10),
                    TextField(controller: thresholdCtrl, decoration: const InputDecoration(labelText: "Low Stock Alert Level", helperText: "Show a warning when shelf count drops below this number.", border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    const SizedBox(height: 20),

                    // The Magic Toggle
                    Container(
                      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.withOpacity(0.2))),
                      child: SwitchListTile(
                        title: const Text("Count by the Box?", style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text("Turn on if this item comes in packs or cases."),
                        activeColor: const Color(0xFFD6A36C),
                        value: isBoxed,
                        onChanged: (val) {
                          setSheetState(() {
                            isBoxed = val;
                            if (!isBoxed) boxSizeCtrl.text = "1"; 
                          });
                        },
                      ),
                    ),
                    
                    // Progressive Disclosure: Only shows if the toggle is ON
                    if (isBoxed) ...[
                      const SizedBox(height: 15),
                      TextField(controller: boxSizeCtrl, decoration: const InputDecoration(labelText: "How many individual units are inside one full box?", border: OutlineInputBorder()), keyboardType: TextInputType.number),
                    ],

                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity, height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD6A36C), foregroundColor: const Color(0xFF3A2C29)),
                        onPressed: () async {
                          try {
                            final data = {
                              'item_name': nameCtrl.text, 'location_code': locCtrl.text, 'min_threshold': int.tryParse(thresholdCtrl.text) ?? 5,
                              'category': selectedCat, 'brand': selectedBrand, 'units_per_box': int.tryParse(boxSizeCtrl.text) ?? 1
                            };
                            if (isNew) {
                              data['current_stock'] = 0;
                              await _supabase.from('inventory').insert(data);
                            } else {
                              await _supabase.from('inventory').update(data).eq('id', item['id']);
                            }
                            await _fetchInitialData(); if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) { if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)); }
                        }, 
                        child: Text(isNew ? "CREATE PRODUCT" : "SAVE CHANGES", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                    if (!isNew) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: TextButton.icon(
                          onPressed: () async { 
                            try { await _supabase.from('inventory').delete().eq('id', item['id']); await _fetchInitialData(); if (ctx.mounted) Navigator.pop(ctx); } 
                            catch (e) { if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)); }
                          },
                          icon: const Icon(Icons.delete_forever, color: Colors.red), label: const Text("Delete Product", style: TextStyle(color: Colors.red)),
                        ),
                      )
                    ]
                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }

  // 📜 HISTORY LOGS
  void _showHistoryLogs() async {
    try {
      final logs = await _supabase.from('stock_logs').select().order('created_at', ascending: false).limit(30);
      if (!mounted) return;
      showModalBottomSheet(
        context: context, isScrollControlled: true,
        builder: (ctx) => Container(
          height: MediaQuery.of(context).size.height * 0.75, padding: const EdgeInsets.all(24),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ const Text("Activity History", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)) ]),
            const Divider(height: 30),
            Expanded(child: ListView.builder(itemCount: logs.length, itemBuilder: (ctx, i) {
              final log = logs[i]; final isAdd = (log['change_amount'] ?? 0) > 0;
              return ListTile(
                leading: Icon(isAdd ? Icons.add_circle : Icons.remove_circle, color: isAdd ? Colors.green : Colors.red, size: 28),
                title: Text(log['item_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("${log['manager_on_duty']} • ${log['created_at'].toString().substring(5, 16)}"),
                trailing: Text("${isAdd ? '+' : ''}${log['change_amount']}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isAdd ? Colors.green : Colors.red)),
              );
            })),
          ]),
        ),
      );
    } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)); }
  }

  // 📅 TRENDS REPORT
  void _showTrendsReport() async {
    DateTime startDate = DateTime.now().subtract(const Duration(days: 7)); DateTime endDate = DateTime.now();
    try {
      final initialLogs = await _supabase.from('stock_logs').select().gte('created_at', startDate.toIso8601String()).lt('created_at', endDate.add(const Duration(days: 1)).toIso8601String()).lt('change_amount', 0);
      if (!mounted) return;
      Map<String, int> initialUsage = {};
      for (var log in initialLogs) { String item = log['item_name']; int amount = (log['change_amount'] as int).abs(); initialUsage[item] = (initialUsage[item] ?? 0) + amount; }
      List<MapEntry<String, int>> currentTrends = initialUsage.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      bool isFetching = false;

      showModalBottomSheet(
        context: context, isScrollControlled: true, backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> pickDateRange() async {
              DateTimeRange? picked = await showDateRangePicker(context: context, initialDateRange: DateTimeRange(start: startDate, end: endDate), firstDate: DateTime(2025), lastDate: DateTime.now());
              if (picked != null) {
                setModalState(() => isFetching = true); startDate = picked.start; endDate = picked.end;
                final newLogs = await _supabase.from('stock_logs').select().gte('created_at', startDate.toIso8601String()).lt('created_at', endDate.add(const Duration(days: 1)).toIso8601String()).lt('change_amount', 0);
                Map<String, int> newUsage = {};
                for (var log in newLogs) { String item = log['item_name']; int amount = (log['change_amount'] as int).abs(); newUsage[item] = (newUsage[item] ?? 0) + amount; }
                setModalState(() { currentTrends = newUsage.entries.toList()..sort((a, b) => b.value.compareTo(a.value)); isFetching = false; });
              }
            }
            String formatDate(DateTime d) => "${d.month}/${d.day}/${d.year}";
            return Container(
              height: MediaQuery.of(context).size.height * 0.85, padding: const EdgeInsets.all(24),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ const Text("Usage Trends", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)) ]),
                const SizedBox(height: 15),
                InkWell(
                  onTap: pickDateRange, borderRadius: BorderRadius.circular(12),
                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), decoration: BoxDecoration(color: const Color(0xFFD6A36C).withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD6A36C).withOpacity(0.5))), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ Text("${formatDate(startDate)}  -  ${formatDate(endDate)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const Icon(Icons.edit_calendar, size: 20, color: Color(0xFFD6A36C)) ])),
                ),
                const Divider(height: 30),
                if (isFetching) const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFFD6A36C)))),
                if (!isFetching && currentTrends.isEmpty) const Expanded(child: Center(child: Text("No usage data recorded.", style: TextStyle(color: Colors.grey)))),
                if (!isFetching && currentTrends.isNotEmpty) Expanded(child: ListView.builder(itemCount: currentTrends.length, itemBuilder: (ctx, i) {
                  final trend = currentTrends[i]; return Card(elevation: 0, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.withOpacity(0.2))), child: ListTile(leading: Text("#${i + 1}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)), title: Text(trend.key, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), trailing: Text("${trend.value} Used", style: const TextStyle(fontWeight: FontWeight.bold))));
                })),
              ]),
            );
          }
        ),
      );
    } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red)); }
  }

  // 🛒 ORDER SHEET
  void _showOrderSheet() {
    final lowItems = _inventory.where((item) => (item['current_stock'] ?? 0) < (item['min_threshold'] ?? 5)).toList();
    showModalBottomSheet(
      context: context, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75, padding: const EdgeInsets.all(24.0),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [ const Text("Pending Orders", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)) ]),
          const Divider(height: 30),
          if (lowItems.isEmpty) const Expanded(child: Center(child: Text("All stock healthy! ✅", style: TextStyle(fontSize: 18, color: Colors.grey)))),
          if (lowItems.isNotEmpty) Expanded(child: ListView.builder(itemCount: lowItems.length, itemBuilder: (ctx, i) {
            final item = lowItems[i]; return Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(title: Text(item['item_name'], style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text("Current: ${item['current_stock']} • Alert Level: ${item['min_threshold']}"), trailing: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD6A36C), foregroundColor: const Color(0xFF3A2C29)), onPressed: () async {
              final String body = "Order Request\n\nItem: ${item['item_name']}\nCurrent Stock: ${item['current_stock']}\nPlease let us know when this can be delivered."; final Uri emailUri = Uri(scheme: 'mailto', query: 'subject=Restock Order: ${item['item_name']}&body=$body'); if (await canLaunchUrl(emailUri)) await launchUrl(emailUri);
            }, icon: const Icon(Icons.email_outlined, size: 18), label: const Text("ORDER"))));
          })),
        ]),
      ),
    );
  }

  Widget _buildBrandBadge(String brand) {
    Color badgeColor; String cleanBrand = brand.trim().toLowerCase(); 
    if (cleanBrand == 'rose tea lounge') badgeColor = const Color(0xFFD6A36C); 
    else if (cleanBrand == 'rang') badgeColor = Colors.green.shade600; 
    else badgeColor = Colors.grey.shade500; 
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: badgeColor.withOpacity(0.15), border: Border.all(color: badgeColor.withOpacity(0.5)), borderRadius: BorderRadius.circular(4)),
      child: Text(brand.toUpperCase(), style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: badgeColor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = widget.currentStaff['role']?.toString().toLowerCase() == 'admin';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: _categories.length,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.logout, color: Color(0xFFD6A36C)), onPressed: widget.onLogout),
          title: TextField(style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Search inventory...', border: InputBorder.none, hintStyle: TextStyle(color: Colors.white38)), onChanged: (value) => setState(() => _searchQuery = value)),
          actions: [
            IconButton(icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: const Color(0xFFD6A36C)), onPressed: () => themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark),
            if (isAdmin) IconButton(icon: const Icon(Icons.settings, color: Color(0xFFD6A36C)), onPressed: _showAdminHub, tooltip: "Admin Controls"),
          ],
          bottom: TabBar(isScrollable: true, indicatorColor: const Color(0xFFD6A36C), labelColor: const Color(0xFFD6A36C), unselectedLabelColor: Colors.white60, tabs: _categories.map((cat) => Tab(text: cat)).toList()),
        ),
        body: _isLoading ? const Center(child: CircularProgressIndicator()) : TabBarView(
          children: _categories.map((category) {
            final filteredList = _inventory.where((item) {
              final bool matchesCategory = category == 'All' || (item['category'] ?? 'General') == category;
              return matchesCategory && (item['item_name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()));
            }).toList();

            return ListView.builder(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
              itemCount: filteredList.length,
              itemBuilder: (ctx, i) {
                final item = filteredList[i]; final int stock = item['current_stock'] ?? 0; final bool isLow = stock < (item['min_threshold'] ?? 5);
                final String brand = item['brand'] ?? 'Shared'; 

                return Card(
                  elevation: 0,
                  color: isLow ? (isDark ? const Color(0xFF422121) : const Color(0xFFFFF1F0)) : Theme.of(context).cardColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isLow ? Colors.red.withOpacity(0.3) : Colors.grey.withOpacity(0.2))),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    // 🪄 The hidden Long Press is GONE!
                    title: Row(children: [ Flexible(child: Text(item['item_name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? Colors.white : const Color(0xFF3A2C29)), overflow: TextOverflow.ellipsis)), const SizedBox(width: 10), _buildBrandBadge(brand) ]),
                    subtitle: isLow ? const Text("⚠️ LOW STOCK ALERT", style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold)) : null,
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.remove_circle, color: Color(0xFFD6A36C), size: 32), onPressed: () => _updateStock(item['id'], item['item_name'], stock, -1)),
                      GestureDetector(
                        onTap: () => _showSmartCalculator(item, stock),
                        child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: isDark ? Colors.black26 : Colors.black12, borderRadius: BorderRadius.circular(8)), child: Text('$stock', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF3A2C29)))),
                      ),
                      IconButton(icon: const Icon(Icons.add_circle, color: Color(0xFFD6A36C), size: 32), onPressed: () => _updateStock(item['id'], item['item_name'], stock, 1)),
                      // ✨ THE NEW VISIBLE EDIT BUTTON (Admins Only)
                      if (isAdmin) IconButton(icon: const Icon(Icons.more_vert, color: Colors.grey), onPressed: () => _showEditSheet(item)),
                    ]),
                  ),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}