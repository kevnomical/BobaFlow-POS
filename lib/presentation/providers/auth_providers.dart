import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final currentStaffProvider =
    NotifierProvider<CurrentStaffNotifier, Map<String, dynamic>?>(
  CurrentStaffNotifier.new,
);

class CurrentStaffNotifier extends Notifier<Map<String, dynamic>?> {
  @override
  Map<String, dynamic>? build() => null;

  /// Returns true on success, false on bad PIN.
  Future<bool> loginWithPin(String pin) async {
    final staff = await Supabase.instance.client
        .from('staff')
        .select()
        .eq('pin_code', pin)
        .eq('is_active', true)
        .maybeSingle();
    if (staff != null) {
      state = staff;
      return true;
    }
    return false;
  }

  void logout() => state = null;
}
