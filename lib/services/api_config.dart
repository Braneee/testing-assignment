// lib/services/api_config.dart

class ApiConfig {
  // Ganti URL dan Anon Key di bawah ini dengan milik project Supabase Anda.
  // Contoh: 'https://xyzcompany.supabase.co'
  static const String baseUrl = 'https://lnonnyhfegemnmhvkgms.supabase.co/rest/v1/';
  
  // Anon Key (public) dari dashboard Supabase Anda.
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imxub25ueWhmZWdlbW5taHZrZ21zIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODExOTUxMDcsImV4cCI6MjA5Njc3MTEwN30.ytxob-iUtWHBjhLK4HL3TyFCnW7d7jX3giUHjE4tPFY';

  // Mendapatkan header default untuk request ke Supabase REST API (PostgREST)
  static Map<String, String> getHeaders({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'apikey': anonKey,
      'Authorization': token != null ? 'Bearer $token' : 'Bearer $anonKey',
    };
    return headers;
  }
}
