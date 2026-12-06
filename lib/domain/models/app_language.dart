enum AppLanguage {
  id('ID', 'Indonesia'),
  en('EN', 'English');

  const AppLanguage(this.code, this.displayName);

  final String code;
  final String displayName;
}
