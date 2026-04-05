import 'package:supabase_flutter/supabase_flutter.dart';

/// Holds the initialized Supabase client when [Supabase.initialize] has run.
class SupabaseClientHolder {
  SupabaseClientHolder._();

  static SupabaseClient? get clientOrNull {
    try {
      return Supabase.instance.client;
    } on Exception {
      return null;
    }
  }
}
