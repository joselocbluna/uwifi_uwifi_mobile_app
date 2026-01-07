import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';

class InvoicePdfViewerPage extends StatefulWidget {
  final String invoiceUrl;
  final String invoiceNumber;

  const InvoicePdfViewerPage({
    required this.invoiceUrl,
    required this.invoiceNumber,
    super.key,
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
  bool isDownloading = false;
  bool isSharing = false;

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

  /// Compartir el PDF usando Share Plus
  Future<void> _sharePdf() async {
    if (localPath == null) return;

    try {
      setState(() {
        isSharing = true;
      });

      AppLogger.info('Compartiendo PDF: $localPath');

      // Compartir el archivo PDF
      final result = await Share.shareXFiles(
        [XFile(localPath!)],
        text: 'Invoice ${widget.invoiceNumber}',
        subject: 'U-Wifi Invoice ${widget.invoiceNumber}',
      );

      AppLogger.info('Resultado de compartir: ${result.status}');

      if (mounted) {
        setState(() {
          isSharing = false;
        });

        // Mostrar mensaje de éxito
        if (result.status == ShareResultStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).translate('invoice.shareSuccess'),
              ),
              backgroundColor: AppTheme.getSuccessColor(context),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.error('Error al compartir PDF: $e');
      if (mounted) {
        setState(() {
          isSharing = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .translate('invoice.shareError')
                  .replaceAll('{error}', e.toString()),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
          ),
        );
      }
    }
  }

  /// Descargar el PDF usando el diálogo de compartir del sistema
  /// Esto es más confiable en Android moderno y permite al usuario elegir dónde guardar
  Future<void> _downloadPdf() async {
    if (localPath == null) return;

    try {
      setState(() {
        isDownloading = true;
      });

      AppLogger.info('Abriendo diálogo de descarga/guardado de PDF');

      // Usar Share con el nombre de archivo apropiado
      // Esto abre el diálogo del sistema donde el usuario puede elegir "Guardar en archivos"
      final fileName = 'Invoice_${widget.invoiceNumber}.pdf';

      final result = await Share.shareXFiles(
        [XFile(localPath!, name: fileName)],
        text: 'Invoice ${widget.invoiceNumber}',
        subject: 'U-Wifi Invoice ${widget.invoiceNumber}',
        // En Android, esto abrirá el diálogo de compartir donde aparece "Guardar en archivos"
      );

      AppLogger.info('Resultado de descarga: ${result.status}');

      if (mounted) {
        setState(() {
          isDownloading = false;
        });

        // Mostrar mensaje informativo
        if (result.status == ShareResultStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                ).translate('invoice.downloadSuccessShare'),
              ),
              backgroundColor: AppTheme.getSuccessColor(context),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      AppLogger.error('Error al abrir diálogo de descarga: $e');
      if (mounted) {
        setState(() {
          isDownloading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .translate('invoice.downloadError')
                  .replaceAll('{error}', e.toString()),
            ),
            backgroundColor: AppTheme.getErrorColor(context),
          ),
        );
      }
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
        actions: [
          // Botón de compartir
          IconButton(
            icon: isSharing
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  )
                : Icon(
                    Icons.share,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
            onPressed: isSharing || localPath == null ? null : _sharePdf,
            tooltip: AppLocalizations.of(context).translate('invoice.share'),
          ),
          // Botón de descargar
          IconButton(
            icon: isDownloading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                  )
                : Icon(
                    Icons.download,
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
            onPressed: isDownloading || localPath == null ? null : _downloadPdf,
            tooltip: AppLocalizations.of(context).translate('invoice.download'),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.getPrimaryColor(context)),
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
          style: TextStyle(color: AppTheme.getSecondaryTextColor(context)),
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
            defaultPage: currentPage,
            fitPolicy: FitPolicy.BOTH,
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
