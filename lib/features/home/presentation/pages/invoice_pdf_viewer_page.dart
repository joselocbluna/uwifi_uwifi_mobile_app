import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_logger.dart';

class InvoicePdfViewerPage extends StatefulWidget {
  final String invoiceUrl;
  final String invoiceNumber;

  const InvoicePdfViewerPage({
    super.key,
    required this.invoiceUrl,
    required this.invoiceNumber,
  });

  @override
  State<InvoicePdfViewerPage> createState() => _InvoicePdfViewerPageState();
}

class _InvoicePdfViewerPageState extends State<InvoicePdfViewerPage> {
  String? localPath;
  bool isLoading = true;
  String? errorMessage;
  int currentPage = 0;
  int totalPages = 0;

  @override
  void initState() {
    super.initState();
    _downloadAndSavePdf();
  }

  Future<void> _downloadAndSavePdf() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      AppLogger.info('Descargando PDF desde: ${widget.invoiceUrl}');

      // Descargar el PDF
      final response = await http.get(Uri.parse(widget.invoiceUrl));

      if (response.statusCode == 200) {
        // Obtener el directorio temporal
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/${widget.invoiceNumber}.pdf');

        // Guardar el archivo
        await file.writeAsBytes(response.bodyBytes);

        AppLogger.info('PDF guardado en: ${file.path}');

        setState(() {
          localPath = file.path;
          isLoading = false;
        });
      } else {
        throw Exception('Error al descargar el PDF: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error al cargar el PDF: $e');
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.getBackgroundColor(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.getPrimaryTextColor(context),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.invoiceNumber,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppTheme.getPrimaryColor(context),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading invoice...',
              style: TextStyle(
                color: AppTheme.getSecondaryTextColor(context),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: AppTheme.getErrorColor(context),
              ),
              const SizedBox(height: 16),
              Text(
                'Error loading invoice',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.getPrimaryTextColor(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _downloadAndSavePdf,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.getPrimaryColor(context),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (localPath == null) {
      return Center(
        child: Text(
          'No PDF available',
          style: TextStyle(
            color: AppTheme.getSecondaryTextColor(context),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Indicador de página
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          color: AppTheme.getSecondaryBackgroundColor(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.picture_as_pdf,
                size: 20,
                color: AppTheme.getPrimaryColor(context),
              ),
              const SizedBox(width: 8),
              Text(
                totalPages > 0
                    ? 'Page ${currentPage + 1} of $totalPages'
                    : 'Loading...',
                style: TextStyle(
                  color: AppTheme.getPrimaryTextColor(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        // Visor de PDF
        Expanded(
          child: PDFView(
            filePath: localPath!,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: true,
            pageFling: true,
            pageSnap: true,
            defaultPage: currentPage,
            fitPolicy: FitPolicy.BOTH,
            preventLinkNavigation: false,
            onRender: (pages) {
              setState(() {
                totalPages = pages ?? 0;
              });
              AppLogger.info('PDF renderizado con $totalPages páginas');
            },
            onError: (error) {
              AppLogger.error('Error al renderizar PDF: $error');
              setState(() {
                errorMessage = error.toString();
              });
            },
            onPageError: (page, error) {
              AppLogger.error('Error en página $page: $error');
            },
            onViewCreated: (PDFViewController pdfViewController) {
              AppLogger.info('Vista de PDF creada');
            },
            onPageChanged: (int? page, int? total) {
              setState(() {
                currentPage = page ?? 0;
                totalPages = total ?? 0;
              });
            },
          ),
        ),
      ],
    );
  }
}
