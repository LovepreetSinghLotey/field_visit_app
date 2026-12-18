import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Small per-profile files. Rename only after the replacement is complete.
class FieldFiles {
  FieldFiles(this.directory, this.profile);
  final String directory, profile;
  File file(String name) => File('$directory/field-$profile-$name');
  Map<String, dynamic>? read(String name) {
    final f = file(name);
    if (!f.existsSync()) return null;
    return jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  }

  void bytes(String name, Uint8List data) {
    final dest = file(name);
    File('${dest.path}.tmp')
      ..writeAsBytesSync(data, flush: true)
      ..renameSync(dest.path);
  }

  void write(String name, Map<String, dynamic> data) =>
      bytes(name, utf8.encode(jsonEncode(data)));
  void remove(String name) {
    final f = file(name);
    if (f.existsSync()) f.deleteSync();
  }
}
