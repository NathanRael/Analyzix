import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;

import 'package:file_picker/file_picker.dart' show PlatformFile;
import 'package:flutter/cupertino.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class ResumeExtractorService {
  Future<String?> extractText(PlatformFile file) async {
    final fileBytes = file.bytes!;
    final ext = file.extension;
    final filePath = file.path;
    if (ext == "txt") {
      return String.fromCharCodes(fileBytes);
    }

    if (ext == "pdf") {
      return extractFromPdf(fileBytes);
    } else if (["png", "jpg", "jpeg"].contains(ext)) {
      if (filePath != null) {
        return await extractFromImage(filePath);
      } else {
        return 'Image OCR from file path is not available on web.';
      }
    }
    return null;
  }

  String? extractFromPdf(Uint8List pdfBytes) {
    try {
      final doc = PdfDocument(inputBytes: pdfBytes as List<int>);
      String text = PdfTextExtractor(doc).extractText(startPageIndex: 0);
      doc.dispose();
      return text;
    } catch (e) {
      debugPrint("Error while extracting pdf text $e");
      return null;
    }
  }

  Future<String?> extractFromImage(String filePath) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final inputImage = InputImage.fromFilePath(filePath);
    final recognizedText = await textRecognizer.processImage(inputImage);
    textRecognizer.close();
    return recognizedText.text;
  }
}
