import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:async';
import 'package:path_provider/path_provider.dart';

class PDFViewerPage extends StatefulWidget {
  final String filePath;

  PDFViewerPage({required this.filePath});

  @override
  _PDFViewerPageState createState() => _PDFViewerPageState();
}

class _PDFViewerPageState extends State<PDFViewerPage> {
  late PDFViewController pdfViewController;
  bool isReady = false;
  int pages = 0;
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("PDF Viewer"),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Stack(
        children: <Widget>[
          PDFView(
            filePath: widget.filePath,
            enableSwipe: true,
            swipeHorizontal: true,
            autoSpacing: true,
            pageFling: true,
            onRender: (_pages) {
              setState(() {
                pages = _pages!;
                isReady = true;
              });
            },
            onError: (error) {
              print(error.toString());
            },
            onPageError: (page, error) {
              print('$page: ${error.toString()}');
            },
            onViewCreated: (PDFViewController controller) {
              pdfViewController = controller;
            },
            onPageChanged: (int? page, int? total) {
              setState(() {
                currentPage = page!;
              });
            },
          ),
          !isReady
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : Offstage(),
        ],
      ),
      floatingActionButton: isReady
          ? Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                currentPage > 0
                    ? FloatingActionButton.extended(
                        label: Text("Previous"),
                        onPressed: () {
                          setState(() {
                            currentPage--;
                          });
                          pdfViewController.setPage(currentPage);
                        },
                      )
                    : Container(),
                currentPage < pages - 1
                    ? FloatingActionButton.extended(
                        label: Text("Next"),
                        onPressed: () {
                          setState(() {
                            currentPage++;
                          });
                          pdfViewController.setPage(currentPage);
                        },
                      )
                    : Container(),
              ],
            )
          : Offstage(),
    );
  }
}

class PdfViewerPage extends StatefulWidget {
  final String url;

  PdfViewerPage({required this.url});

  @override
  _PdfViewerPageState createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  String? localFilePath;

  @override
  void initState() {
    super.initState();
    _downloadFile(widget.url);
  }

  Future<void> _downloadFile(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      final bytes = response.bodyBytes;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp.pdf');

      await file.writeAsBytes(bytes, flush: true);
      setState(() {
        localFilePath = file.path;
      });
    } catch (e) {
      print('Error downloading file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('PDF Viewer'),
      ),
      body: localFilePath != null
          ? PDFView(
              filePath: localFilePath!,
            )
          : Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}
