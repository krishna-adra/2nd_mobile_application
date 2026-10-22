import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/components/employer/applicants/document_viewer_screen.dart';
import 'package:second_careers/components/employer/applicants/document_viewer_skeleton.dart';
import 'package:second_careers/services/common/document_loader.dart';

class _FakeLoader implements DocumentLoader {
  _FakeLoader(this._results);

  final List<Object> _results;
  final List<String> requested = [];

  @override
  Future<Uint8List> load(String url) async {
    requested.add(url);
    final next = _results.length > 1 ? _results.removeAt(0) : _results.first;
    if (next is Exception) throw next;
    return next as Uint8List;
  }
}

Widget _host(String url, DocumentLoader loader) => MaterialApp(
  home: DocumentViewerScreen(
    title: 'Resume',
    url: url,
    loader: loader,
    pdfBuilder: (_, bytes, _) => Text('pdf ${bytes.length} bytes'),
  ),
);

void main() {
  testWidgets('shows a skeleton, then the PDF', (tester) async {
    final loader = _FakeLoader([Uint8List(7)]);
    await tester.pumpWidget(_host('https://cdn.example.org/professional/resume/cv.pdf', loader));
    expect(find.byType(DocumentViewerSkeleton), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('pdf 7 bytes'), findsOneWidget);
    expect(loader.requested, ['https://cdn.example.org/professional/resume/cv.pdf']);
  });

  testWidgets('a failed download offers Open in browser and a working retry', (tester) async {
    final loader = _FakeLoader([Exception('offline'), Uint8List(3)]);
    await tester.pumpWidget(_host('https://cdn.example.org/cv.pdf', loader));
    await tester.pumpAndSettle();
    expect(find.text('Open in browser'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('pdf 3 bytes'), findsOneWidget);
    expect(loader.requested.length, 2);
  });

  testWidgets('a file that cannot be previewed is not downloaded', (tester) async {
    final loader = _FakeLoader([Uint8List(1)]);
    await tester.pumpWidget(_host('https://cdn.example.org/letter.docx', loader));
    await tester.pumpAndSettle();
    expect(find.text('Open in browser'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(loader.requested, isEmpty);
  });

  testWidgets('the close button leaves the viewer', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DocumentViewerScreen(title: 'Resume', url: 'https://x.org/a.docx'))), child: const Text('go'))),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('go'), findsOneWidget);
  });
}
