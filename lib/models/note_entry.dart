class NoteEntry {
  const NoteEntry({
    required this.fileName,
    required this.path,
    required this.title,
    required this.modified,
  });

  final String fileName;
  final String path;
  final String title;
  final DateTime modified;
}
