import 'dart:io';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:file_picker/file_picker.dart';

class PdfService {
  /// Extract raw text from a PDF file
  Future<String> extractTextFromPdf(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw 'File not found: $filePath';
      }

      final pdfDoc = await PDFDocument.openDocument(filePath);
      final buffer = StringBuffer();

      for (int i = 0; i < pdfDoc.pageCount; i++) {
        final page = pdfDoc.getPage(i);
        final text = await page.getText();
        buffer.writeln(text);
      }

      await pdfDoc.close();
      return cleanExtractedText(buffer.toString());
    } catch (e) {
      return '';
    }
  }

  /// Extract text from TXT file
  Future<String> extractTextFromTxt(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return '';
      return cleanExtractedText(await file.readAsString());
    } catch (e) {
      return '';
    }
  }

  /// Clean extracted text: remove extra whitespace, normalize line breaks
  String cleanExtractedText(String raw) {
    return raw
        .replaceAll(RegExp(r'\r\n'), '\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  /// Segment text into sentences using punctuation boundaries
  List<String> segmentSentences(String text) {
    if (text.isEmpty) return [];
    
    // Clean the text first
    final cleaned = cleanExtractedText(text);
    
    // Split by sentence-ending punctuation (English and Persian)
    final sentences = cleaned
        .split(RegExp(r'[.!?\u066B\u061F]+[\s]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty && s.length > 2)
        .toList();
    
    return sentences;
  }

  /// Extract and segment from a file picker result
  Future<Map<String, dynamic>> processFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'txt'],
    );

    if (result == null) {
      return {'success': false, 'error': 'No file selected'};
    }

    final filePath = result.files.single.path;
    if (filePath == null) {
      return {'success': false, 'error': 'Invalid file path'};
    }

    String text;
    if (filePath.toLowerCase().endsWith('.pdf')) {
      text = await extractTextFromPdf(filePath);
    } else {
      text = await extractTextFromTxt(filePath);
    }

    if (text.isEmpty) {
      return {'success': false, 'error': 'No text extracted from file'};
    }

    final sentences = segmentSentences(text);

    return {
      'success': true,
      'filePath': filePath,
      'text': text,
      'sentences': sentences,
    };
  }
}
