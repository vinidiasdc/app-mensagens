class ConfiguracaoApp {
  ConfiguracaoApp._();

  static const String urlBase = String.fromEnvironment(
    'URL_BASE',
    defaultValue: 'http://10.0.2.2:5000',
  );

  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
}
