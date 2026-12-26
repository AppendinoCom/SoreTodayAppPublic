import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, Object?>;

/// A file of `fixtures/` the API reads too; the app is the reference.
Json sharedFile(String name) =>
    jsonDecode(File('../fixtures/$name.json').readAsStringSync()) as Json;

/// The cases of [group] in [file].
List<Json> casesOf(Json file, String group) =>
    (file[group]! as List<Object?>).cast<Json>();

/// [value] as it reads back from JSON: whole doubles stay doubles, enums
/// and typed maps are gone.
Object? asJson(Object? value) => jsonDecode(jsonEncode(value));
