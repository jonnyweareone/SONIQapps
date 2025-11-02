import 'package:supabase_flutter/supabase_flutter.dart';
import '../../app/constants.dart';

/// Centralized Supabase client for all API calls
class SoniqSupabase {
  static late SupabaseClient client;

  /// Initialize Supabase connection
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    client = Supabase.instance.client;
  }

  // ========== AUTHENTICATION ==========

  /// Sign in with email and password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out current user
  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  /// Get current authenticated user
  static User? get currentUser => client.auth.currentUser;

  /// Listen to auth state changes
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  // ========== DEVICE BOOTSTRAP (SIP Credentials) ==========

  /// Get SIP credentials and device configuration
  static Future<Map<String, dynamic>> deviceBootstrap({
    required String userId,
    required String orgId,
    String deviceType = 'mobile',
  }) async {
    final response = await client.functions.invoke(
      AppConstants.deviceBootstrapEndpoint,
      body: {
        'user_id': userId,
        'org_id': orgId,
        'device_type': deviceType,
      },
    );

    if (response.status != 200) {
      throw Exception('Device bootstrap failed: ${response.data}');
    }

    return response.data as Map<String, dynamic>;
  }

  // ========== TELEPHONY ACTIONS ==========

  /// Execute telephony actions (hold, transfer, supervisor, etc.)
  static Future<Map<String, dynamic>> telephonyAction({
    required String actionKey,
    required Map<String, dynamic> params,
    Map<String, dynamic>? callContext,
  }) async {
    final response = await client.functions.invoke(
      AppConstants.telephonyActionEndpoint,
      body: {
        'action_key': actionKey,
        'params': params,
        'call_context': callContext ?? {},
      },
    );

    if (response.status != 200) {
      throw Exception('Telephony action failed: ${response.data}');
    }

    return response.data as Map<String, dynamic>;
  }

  // ========== PARTNER BRANDING ==========

  /// Get effective branding for organization
  static Future<Map<String, dynamic>> getPartnerBranding(String orgId) async {
    final response = await client.rpc(
      'get_effective_branding',
      params: {'org_id_param': orgId},
    );

    return response as Map<String, dynamic>;
  }

  // ========== USER PROFILE ==========

  /// Get user profile with org and voip user info
  static Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final response = await client
        .from('profiles')
        .select('*, voip_users!inner(*)')
        .eq('id', userId)
        .single();

    return response;
  }

  // ========== CONTACTS LOOKUP ==========

  /// Lookup contact by phone number for CRM screen-pop
  static Future<Map<String, dynamic>?> lookupContact({
    required String phoneNumber,
    required String orgId,
  }) async {
    final response = await client.functions.invoke(
      AppConstants.contactsLookupEndpoint,
      body: {
        'phone_number': phoneNumber,
        'org_id': orgId,
      },
    );

    return response.data as Map<String, dynamic>?;
  }

  // ========== REAL-TIME SUBSCRIPTIONS ==========

  /// Subscribe to agent presence updates
  static RealtimeChannel subscribeToAgentPresence({
    required String orgId,
    required Function(Map<String, dynamic>) onUpdate,
  }) {
    return client
        .channel('agent_presence_$orgId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'user_presence',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'org_id',
            value: orgId,
          ),
          callback: (payload) {
            onUpdate(payload.newRecord);
          },
        )
        .subscribe();
  }

  /// Subscribe to call sessions updates
  static RealtimeChannel subscribeToCallSessions({
    required String orgId,
    required Function(Map<String, dynamic>) onUpdate,
  }) {
    return client
        .channel('call_sessions_$orgId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'call_sessions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'org_id',
            value: orgId,
          ),
          callback: (payload) {
            onUpdate(payload.newRecord);
          },
        )
        .subscribe();
  }

  /// Subscribe to queue stats updates
  static RealtimeChannel subscribeToQueueStats({
    required String orgId,
    required Function(Map<String, dynamic>) onUpdate,
  }) {
    return client
        .channel('queue_stats_$orgId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'call_queue_stats',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'org_id',
            value: orgId,
          ),
          callback: (payload) {
            onUpdate(payload.newRecord);
          },
        )
        .subscribe();
  }
}
