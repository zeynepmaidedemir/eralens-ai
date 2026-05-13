/// Country → cities (must match backend `cities_data.py`).
const Map<String, List<String>> kCountryCities = {
  'Poland': ['Krakow', 'Warsaw', 'Lublin', 'Katowice', 'Wroclaw'],
  'Germany': ['Berlin', 'Munich', 'Cologne', 'Aachen'],
  'Italy': ['Rome', 'Milan', 'Florence', 'Venice'],
  'France': ['Paris', 'Lyon', 'Nice'],
  'Spain': ['Madrid', 'Barcelona', 'Valencia'],
  'Czech Republic': ['Prague', 'Brno'],
  'Austria': ['Vienna', 'Graz'],
  'Hungary': ['Budapest', 'Debrecen'],
};

List<String> sortedCountries() {
  final keys = kCountryCities.keys.toList();
  keys.sort();
  return keys;
}

List<String> citiesForCountry(String? country) {
  if (country == null) return const [];
  return kCountryCities[country] ?? const [];
}
