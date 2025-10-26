/// Generates the standard MIME type string based on the given file extension.
///
/// Returns 'application/octet-stream' for unsupported or unknown extensions.
String getMimeTypeFromExtension(String extension) {
  final normalizedExtension = extension.toLowerCase().trim();

  switch (normalizedExtension) {
    case 'pdf':
      return 'application/pdf';
    case 'doc':
      return 'application/msword'; // Older Microsoft Word document
    case 'docx':
      // Open XML Document format
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'png':
      return 'image/png';
    case 'jpeg':
    case 'jpg': // Include common abbreviation for convenience
      return 'image/jpeg';
    default:
      // Default for unknown or unsupported file types
      return 'application/octet-stream';
  }
}
