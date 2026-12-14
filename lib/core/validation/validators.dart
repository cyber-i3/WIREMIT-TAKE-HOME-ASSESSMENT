/// One-time codes are exactly 6 digits.
bool isValidOneTimeCode(String code) => RegExp(r'^\d{6}$').hasMatch(code);

const maxDocumentBytes = 5 * 1024 * 1024;
const allowedDocumentExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

/// Returns an error message for the customer, or null if the file is fine.
String? validateDocumentFile({
  required String fileName,
  required int sizeBytes,
}) {
  final dot = fileName.lastIndexOf('.');
  final extension = dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
  if (!allowedDocumentExtensions.contains(extension)) {
    return 'Choose a JPG, PNG or PDF file.';
  }
  if (sizeBytes > maxDocumentBytes) {
    return 'That file is over 5 MB. Choose a smaller one.';
  }
  if (sizeBytes == 0) return 'That file is empty.';
  return null;
}
