import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:pdf_image_renderer/pdf_image_renderer.dart';
import 'package:path_provider/path_provider.dart';


Future<List<String>> convertPdfPagesToTempImageFiles(String pdfFilePath) async {
  final List<String> imagePaths = [];

  // 1. Initialize the renderer with the PDF file path
  final pdfRenderer = PdfImageRenderer(path: pdfFilePath);

  try {
    // 2. Open the PDF document
    await pdfRenderer.open();

    // 3. Get the number of pages
    final int pageCount = await pdfRenderer.getPageCount();

    for (int i = 0; i < pageCount; i++) {
      // 4. Open the specific page
      await pdfRenderer.openPage(pageIndex: i);

      // 5. Get the page size to render the full page
      final size = await pdfRenderer.getPageSize(pageIndex: i);

      // 6. Render the page to image bytes (Uint8List)
      final Uint8List? imageBytes = await pdfRenderer.renderPage(
        pageIndex: i,
        x: 0,
        y: 0,
        width: size.width,
        height: size.height,
        scale: 2, // Use scale: 2 for better image quality
        background: const Color(0xFFFFFFFF), // White background
      );

      if (imageBytes != null) {
        // 7. Save image bytes as PNG to a temporary file
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/pdf_page_${i}_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(filePath);
        await file.writeAsBytes(imageBytes);
        imagePaths.add(filePath);
      }

      // 8. Close the page
      await pdfRenderer.closePage(pageIndex: i);
    }
  } catch (e) {
    // Handle any potential errors during PDF processing
    debugPrint('Error converting PDF page: $e');
  } finally {
    // 9. Close the PDF document
    await pdfRenderer.close();
  }

  return imagePaths;
}