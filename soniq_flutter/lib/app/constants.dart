/// Application-wide constants and configuration
class AppConstants {
  // App Identity
  static const String appName = 'SONIQ';
  static const String appVersion = '1.0.0';
  static const String companyName = 'Guardian Voice';

  // Supabase Configuration
  static const String supabaseUrl = 'https://mjlpevgniiormidhgoih.supabase.co';
  static const String supabaseAnonKey = 
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1qbHBldmduaWlvcm1pZGhnb2loIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkxNjExNTcsImV4cCI6MjA3NDczNzE1N30.pdMnQ0w582LPT8FHXZXiuak6OIGN4hdVtUd6RSnPiSA';

  // Edge Function Endpoints
  static const String deviceBootstrapEndpoint = 'device-bootstrap';
  static const String telephonyActionEndpoint = 'telephony-action-handler';
  static const String contactsLookupEndpoint = 'contacts-lookup';
  static const String recordingsSearchEndpoint = 'guardian-recordings-search';

  // Bundle/Package IDs
  static const String androidPackage = 'com.soniq.app';
  static const String iosBundleId = 'com.soniq.app';

  // Branding (Official SONIQ Colors from Brand Guide)
  static const String defaultPrimaryColor = '#0052A5'; // SONIQ Blue
  static const String defaultSecondaryColor = '#FF7A00'; // SONIQ Orange
  static const String defaultAccentColor = '#B14CF0'; // Purple Accent
  static const String defaultSuccessColor = '#16A34A'; // Success Green
  static const String defaultWarningColor = '#F59E0B'; // Warning Yellow
  static const String defaultErrorColor = '#DC2626'; // Destructive Red
  
  // Logo placeholder until actual logo is provided
  static const String defaultLogoUrl = 'https://via.placeholder.com/150/0052A5/FFFFFF?text=SONIQ';
}
