// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/document_sti_parser.dart';
import 'package:saferyes/features/sti/health/fhir_sti_parser.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

/// Imports the user's STI/STD test results from a document they upload — a FHIR
/// export (parsed exactly, [FhirStiParser]) or a photo/scan of a lab report
/// (on-device OCR → [DocumentStiParser]). Everything is processed on-device.
///
/// The default [UnavailableHealthDocumentImportService] does nothing (demo /
/// tests keep the illustrative parse); `main` injects the platform one.
abstract class HealthDocumentImportService {
  /// Lets the user pick a file for [source] and returns the STI results found,
  /// or an empty list if they cancelled / nothing recognizable was in it.
  Future<List<StiTestResult>> pickAndImport(final UploadSource source);
}

class UnavailableHealthDocumentImportService
    implements HealthDocumentImportService {
  const UnavailableHealthDocumentImportService();

  @override
  Future<List<StiTestResult>> pickAndImport(final UploadSource source) async =>
      const <StiTestResult>[];
}

/// Device implementation: `file_picker` to choose the file, then FHIR parsing
/// for a `.json` export or ML Kit text recognition for an image.
class PlatformHealthDocumentImportService
    implements HealthDocumentImportService {
  PlatformHealthDocumentImportService({
    final FhirStiParser fhir = const FhirStiParser(),
    final DocumentStiParser document = const DocumentStiParser(),
  }) : _fhir = fhir,
       _document = document;

  final FhirStiParser _fhir;
  final DocumentStiParser _document;

  @override
  Future<List<StiTestResult>> pickAndImport(final UploadSource source) async {
    final FilePickerResult? picked = await FilePicker.pickFiles(
      type: source == UploadSource.photos ? FileType.image : FileType.any,
    );
    if (picked == null || picked.files.isEmpty) {
      return const <StiTestResult>[];
    }
    final PlatformFile file = picked.files.first;
    final String name = file.name;
    final String lower = name.toLowerCase();

    // A FHIR / JSON export — parse it exactly. readAsBytes() loads the content
    // on demand from the picked file (file_picker 12 dropped the withData flag).
    if (lower.endsWith('.json')) {
      try {
        return _fhir.parseJson(<String>[
          utf8.decode(await file.readAsBytes()),
        ], defaultSource: name);
      } on FormatException {
        return const <StiTestResult>[];
      }
    }

    // Otherwise OCR the image and identify which tests + dates appear.
    final String? path = file.path;
    if (path == null) {
      return const <StiTestResult>[];
    }
    return _ocr(path, name);
  }

  Future<List<StiTestResult>> _ocr(
    final String path,
    final String sourceName,
  ) async {
    final TextRecognizer recognizer = TextRecognizer();
    try {
      final RecognizedText recognized = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      final Map<StiPanel, DateTime> found = _document.parse(recognized.text);
      return <StiTestResult>[
        for (final MapEntry<StiPanel, DateTime> e in found.entries)
          StiTestResult(
            panel: e.key,
            effectiveDate: e.value,
            interpretation: StiResultInterpretation.unknown,
            loincCode: '',
            source: sourceName,
          ),
      ];
    } on Object {
      return const <StiTestResult>[];
    } finally {
      await recognizer.close();
    }
  }
}
