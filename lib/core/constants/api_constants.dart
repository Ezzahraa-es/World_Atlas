class ApiConstants {
  static const String baseUrl        = 'https://restcountries.com/v3.1';

  // endpoints
  static const String all            = '$baseUrl/all';
  static String byName(String name)  => '$baseUrl/name/$name';
  static String byRegion(String r)   => '$baseUrl/region/$r';
  static String byCode(String code)  => '$baseUrl/alpha/$code';
  static String byCodes(List<String> codes) =>
      '$baseUrl/alpha?codes=${codes.join(',')}';

  // fields à récupérer (optimise la réponse API)
  static const String fields =
      'fields=name,capital,region,subregion,population,'
      'flags,languages,currencies,borders,cca3,area,timezones';
}