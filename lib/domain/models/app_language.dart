/// Supported UI display languages for Thermomikos.
enum AppLanguage {
  id('ID', 'Indonesia'),
  en('EN', 'English');

  const AppLanguage(this.code, this.displayName);

  final String code;
  final String displayName;
}
