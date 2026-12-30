import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';

enum StateEnum {
  andhraPradesh(
    value: "ANDHRA_PRADESH",
    label: "Andhra Pradesh",
    country: CountryEnum.india,
  ),
  arunachalPradesh(
    value: "ARUNACHAL_PRADESH",
    label: "Arunachal Pradesh",
    country: CountryEnum.india,
  ),
  assam(value: "ASSAM", label: "Assam", country: CountryEnum.india),
  bihar(value: "BIHAR", label: "Bihar", country: CountryEnum.india),
  chhattisgarh(
    value: "CHHATTISGARH",
    label: "Chhattisgarh",
    country: CountryEnum.india,
  ),
  goa(value: "GOA", label: "Goa", country: CountryEnum.india),
  gujarat(value: "GUJARAT", label: "Gujarat", country: CountryEnum.india),
  haryana(value: "HARYANA", label: "Haryana", country: CountryEnum.india),
  himachalPradesh(
    value: "HIMACHAL_PRADESH",
    label: "Himachal Pradesh",
    country: CountryEnum.india,
  ),
  jharkhand(value: "JHARKHAND", label: "Jharkhand", country: CountryEnum.india),
  karnataka(value: "KARNATAKA", label: "Karnataka", country: CountryEnum.india),
  kerala(value: "KERALA", label: "Kerala", country: CountryEnum.india),
  madhyaPradesh(
    value: "MADHYA_PRADESH",
    label: "Madhya Pradesh",
    country: CountryEnum.india,
  ),
  maharashtra(
    value: "MAHARASHTRA",
    label: "Maharashtra",
    country: CountryEnum.india,
  ),
  manipur(value: "MANIPUR", label: "Manipur", country: CountryEnum.india),
  meghalaya(value: "MEGHALAYA", label: "Meghalaya", country: CountryEnum.india),
  mizoram(value: "MIZORAM", label: "Mizoram", country: CountryEnum.india),
  nagaland(value: "NAGALAND", label: "Nagaland", country: CountryEnum.india),
  odisha(value: "ODISHA", label: "Odisha", country: CountryEnum.india),
  punjab(value: "PUNJAB", label: "Punjab", country: CountryEnum.india),
  rajasthan(value: "RAJASTHAN", label: "Rajasthan", country: CountryEnum.india),
  sikkim(value: "SIKKIM", label: "Sikkim", country: CountryEnum.india),
  tamilNadu(
    value: "TAMIL_NADU",
    label: "Tamil Nadu",
    country: CountryEnum.india,
  ),
  telangana(value: "TELANGANA", label: "Telangana", country: CountryEnum.india),
  tripura(value: "TRIPURA", label: "Tripura", country: CountryEnum.india),
  uttarPradesh(
    value: "UTTAR_PRADESH",
    label: "Uttar Pradesh",
    country: CountryEnum.india,
  ),
  uttarakhand(
    value: "UTTARAKHAND",
    label: "Uttarakhand",
    country: CountryEnum.india,
  ),
  westBengal(
    value: "WEST_BENGAL",
    label: "West Bengal",
    country: CountryEnum.india,
  ),
  andamanAndNicobarIslands(
    value: "ANDAMAN_AND_NICOBAR_ISLANDS",
    label: "Andaman and Nicobar Islands",
    country: CountryEnum.india,
  ),
  chandigarh(
    value: "CHANDIGARH",
    label: "Chandigarh",
    country: CountryEnum.india,
  ),
  dadraAndNagarHaveliAndDamanAndDiu(
    value: "DADRA_AND_NAGAR_HAVELI_AND_DAMAN_AND_DIU",
    label: "Dadra and Nagar Haveli and Daman and Diu",
    country: CountryEnum.india,
  ),
  jammuAndKashmir(
    value: "JAMMU_AND_KASHMIR",
    label: "Jammu and Kashmir",
    country: CountryEnum.india,
  ),
  ladakh(value: "LADAKH", label: "Ladakh", country: CountryEnum.india),
  lakshadweep(
    value: "LAKSHADWEEP",
    label: "Lakshadweep",
    country: CountryEnum.india,
  ),
  delhi(value: "DELHI", label: "Delhi", country: CountryEnum.india),
  puducherry(
    value: "PUDUCHERRY",
    label: "Puducherry",
    country: CountryEnum.india,
  );

  final String value;
  final String label;
  final CountryEnum country;

  const StateEnum({
    required this.value,
    required this.label,
    required this.country,
  });

  static List<StateEnum> getStatesForCountry(CountryEnum? country) {
    if (country == null) return StateEnum.values;
    return StateEnum.values.where((s) => s.country == country).toList();
  }

  static StateEnum fromValue(String? v) {
    if (v == null || v.trim().isEmpty) return StateEnum.bihar;
    final clean = v.trim().toLowerCase();
    return StateEnum.values.firstWhere(
      (e) =>
          e.value.toLowerCase() == clean ||
          e.name.toLowerCase() == clean ||
          e.label.toLowerCase() == clean,
      orElse: () => StateEnum.bihar,
    );
  }
}
