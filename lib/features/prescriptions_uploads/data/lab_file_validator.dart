class LabFileValidator {
  static const allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
  static const maxBytes = 5 * 1024 * 1024;

  static void validateMetadata(String name, int? length) {
    final extension = name.split('.').last.toLowerCase();
    if (!name.contains('.') || !allowedExtensions.contains(extension)) {
      throw const FormatException('Choose a PDF, JPEG, or PNG file.');
    }
    if (length == null) {
      throw const FormatException(
        'Unable to read the file size. Choose another file.',
      );
    }
    if (length <= 0 || length > maxBytes) {
      throw const FormatException(
        'Choose a non-empty file no larger than 5 MB.',
      );
    }
  }

  static void validateHeader(String name, List<int> header) {
    final extension = name.split('.').last.toLowerCase();
    final signature = switch (extension) {
      'pdf' => [0x25, 0x50, 0x44, 0x46, 0x2d],
      'jpg' || 'jpeg' => [0xff, 0xd8, 0xff],
      'png' => [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a],
      _ => <int>[],
    };
    if (signature.isEmpty ||
        header.length < signature.length ||
        !List.generate(
          signature.length,
          (i) => i,
        ).every((i) => header[i] == signature[i])) {
      throw const FormatException(
        'The file content does not match its extension.',
      );
    }
  }
}
