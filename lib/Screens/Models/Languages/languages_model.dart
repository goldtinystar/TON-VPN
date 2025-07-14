import 'dart:convert';

// class Langaugesmodel {
//   bool status;
//   List<Language> language;

//   Langaugesmodel({required this.status, required this.language});

//   factory Langaugesmodel.fromRawJson(String str) =>
//       Langaugesmodel.fromJson(json.decode(str));

//   String toRawJson() => json.encode(toJson());

//   factory Langaugesmodel.fromJson(Map<String, dynamic> json) => Langaugesmodel(
//     status: json["status"],
//     language: List<Language>.from(
//       json["language"].map((x) => Language.fromJson(x)),
//     ),
//   );

//   Map<String, dynamic> toJson() => {
//     "status": status,
//     "language": List<dynamic>.from(language.map((x) => x.toJson())),
//   };
// }

// class Language {
//   String name;
//   String slug;
//   String flag;
//   String filePath;

//   Language({
//     required this.name,
//     required this.slug,
//     required this.flag,
//     required this.filePath,
//   });

//   factory Language.fromRawJson(String str) =>
//       Language.fromJson(json.decode(str));

//   String toRawJson() => json.encode(toJson());

//   factory Language.fromJson(Map<String, dynamic> json) => Language(
//     name: json["name"],
//     slug: json["slug"],
//     flag: json["flag"],
//     filePath: json["file_path"],
//   );

//   Map<String, dynamic> toJson() => {
//     "name": name,
//     "slug": slug,
//     "flag": flag,
//     "file_path": filePath,
//   };
// }
