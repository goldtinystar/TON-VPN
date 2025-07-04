import 'dart:convert';

class ServerModel {
  bool? status;
  List<Country>? countries;

  ServerModel({this.status, this.countries});

  factory ServerModel.fromRawJson(String str) =>
      ServerModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServerModel.fromJson(Map<String, dynamic> json) => ServerModel(
    status: json["status"],
    countries:
        json["countries"] == null
            ? []
            : List<Country>.from(
              json["countries"]!.map((x) => Country.fromJson(x)),
            ),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "countries":
        countries == null
            ? []
            : List<dynamic>.from(countries!.map((x) => x.toJson())),
  };
}

class Country {
  String? countryName;
  String? countrySlug;
  String? countryFlag;

  Country({this.countryName, this.countrySlug, this.countryFlag});

  factory Country.fromRawJson(String str) => Country.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Country.fromJson(Map<String, dynamic> json) => Country(
    countryName: json["country_name"],
    countrySlug: json["country_slug"],
    countryFlag: json["country_flag"],
  );

  Map<String, dynamic> toJson() => {
    "country_name": countryName,
    "country_slug": countrySlug,
    "country_flag": countryFlag,
  };
}
