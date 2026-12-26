import 'dart:io';

/// A folder of the app's own where one kind of photo is kept. Nothing in
/// it leaves the phone through the app.
class PhotoFolder {
  PhotoFolder(this._locate);

  /// Where the folder is. Asked for only when a file is needed; the folder
  /// is made with the first photo.
  final Future<Directory> Function() _locate;
  Future<Directory>? _known;

  Future<Directory> get _folder => _known ??= _locate();

  /// Copies [source] in as [name] with the source's extension; gives back
  /// the file's name.
  Future<String> keep(File source, {required String name}) async {
    final folder = await _folder;
    await folder.create(recursive: true);
    final dot = source.path.lastIndexOf('.');
    final extension = dot < 0 ? '.jpg' : source.path.substring(dot);
    final fileName = '$name${extension.toLowerCase()}';
    await source.copy('${folder.path}/$fileName');
    return fileName;
  }

  Future<File> fileOf(String fileName) async =>
      File('${(await _folder).path}/$fileName');

  Future<void> delete(String fileName) async {
    final file = await fileOf(fileName);
    if (await file.exists()) await file.delete();
  }

  /// Deletes the folder with every file in it.
  Future<void> deleteAll() async {
    final Directory folder;
    try {
      folder = await _folder;
    } on Object {
      return; // No documents folder here, so no photos either.
    }
    if (await folder.exists()) await folder.delete(recursive: true);
  }
}
