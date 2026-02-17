import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';

import '../../../../../core/presentation/widgets/loading_view.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../../injection_container.dart' as di;
import '../../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../auth/presentation/bloc/auth_state.dart';
import '../../../../customer/presentation/bloc/customer_details_bloc.dart'
    as customer_bloc;
import '../../../../support/domain/entities/support_ticket.dart';
import '../../../../support/presentation/bloc/support_ticket_bloc.dart';
import '../../../../support/presentation/bloc/support_ticket_event.dart';
import '../../../../support/presentation/bloc/support_ticket_state.dart';
import '../../../../support/presentation/bloc/ticket_category_bloc.dart';
import '../../../../support/presentation/bloc/ticket_category_event.dart';
import '../../../../support/presentation/bloc/ticket_category_state.dart';

// Usamos alias para los tipos del CustomerDetailsBloc
typedef CustomerDetailsBloc = customer_bloc.CustomerDetailsBloc;
typedef CustomerDetailsState = customer_bloc.CustomerDetailsState;
typedef CustomerDetailsLoaded = customer_bloc.CustomerDetailsLoaded;
typedef CustomerDetailsLoading = customer_bloc.CustomerDetailsLoading;
typedef CustomerDetailsInitial = customer_bloc.CustomerDetailsInitial;
typedef CustomerDetailsError = customer_bloc.CustomerDetailsError;
typedef FetchCustomerDetails = customer_bloc.FetchCustomerDetails;

class SubmitTicketPage extends StatefulWidget {
  const SubmitTicketPage({super.key});

  @override
  State<SubmitTicketPage> createState() => _SubmitTicketPageState();
}

// Widget para proporcionar el BLoC
class SubmitTicketPageProvider extends StatelessWidget {
  const SubmitTicketPageProvider({super.key});

  @override
  Widget build(BuildContext context) {
    // Intentamos obtener el AuthBloc del contexto actual primero
    // Si no está disponible, usamos la instancia del contenedor de inyección
    final AuthBloc authBloc = BlocProvider.of<AuthBloc>(context);

    AppLogger.navInfo(
      'SubmitTicketPageProvider: Estado de AuthBloc: ${authBloc.state.runtimeType}',
    );

    return MultiBlocProvider(
      providers: [
        // Usamos el AuthBloc del contexto actual para mantener el estado de autenticación
        BlocProvider.value(value: authBloc),
        // Añadimos el CustomerDetailsBloc para obtener información detallada del cliente
        BlocProvider(create: (_) => di.getIt<CustomerDetailsBloc>()),
        BlocProvider(
          create: (_) =>
              di.getIt<TicketCategoryBloc>()
                ..add(const LoadTicketCategoriesEvent()),
        ),
        BlocProvider(create: (_) => di.getIt<SupportTicketBloc>()),
      ],
      child: const SubmitTicketPage(),
    );
  }
}

class _SubmitTicketPageState extends State<SubmitTicketPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  int? _selectedCategoryId;
  late ImagePicker _imagePicker;
  XFile? _selectedImage;
  bool _isUploading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _imagePicker = ImagePicker();

    // Inicializar animaciones
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();

    // Cargar los detalles del cliente si el usuario está autenticado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authBloc = context.read<AuthBloc>();
      final authState = authBloc.state;

      if (authState is AuthAuthenticated && authState.user.customerId != null) {
        AppLogger.navInfo(
          'Solicitando detalles del cliente al iniciar la página',
        );
        final customerId = authState.user.customerId!;

        // Creamos una instancia directa del evento FetchCustomerDetails
        final fetchEvent = FetchCustomerDetails(customerId);
        context.read<CustomerDetailsBloc>().add(fetchEvent);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CustomerDetailsBloc, CustomerDetailsState>(
          listener: (context, state) {
            // No necesitamos hacer nada aquí, solo nos aseguramos de que
            // el CustomerDetailsBloc esté disponible para ser usado
          },
        ),
        BlocListener<SupportTicketBloc, SupportTicketState>(
          listener: (context, state) {
            if (state is FilesUploading) {
              setState(() {
                _isUploading = true;
              });
            } else if (state is FilesUploaded) {
              // Cuando los archivos se han subido correctamente, crear el ticket
              try {
                // 1. Obtener información del usuario autenticado
                final authBloc = context.read<AuthBloc>();
                if (authBloc.state is! AuthAuthenticated) {
                  throw Exception('Usuario no autenticado');
                }

                final user = (authBloc.state as AuthAuthenticated).user;
                final customerId = user.customerId ?? 0;

                if (customerId == 0) {
                  throw Exception(
                    'No se encontró ID de cliente en el usuario autenticado',
                  );
                }

                // Determinar el nombre a mostrar
                String customerName;
                final customerDetailsBloc = context.read<CustomerDetailsBloc>();
                final customerState = customerDetailsBloc.state;

                if (customerState is CustomerDetailsLoaded) {
                  customerName = customerState.customerDetails.fullName;
                  AppLogger.navInfo('Usando nombre del cliente: $customerName');
                } else {
                  customerName = user.name ?? user.email;
                  AppLogger.navInfo(
                    'Usando nombre del usuario autenticado: $customerName',
                  );

                  // Solicitar los detalles del cliente si no están cargados
                  if (customerState is! CustomerDetailsLoading) {
                    // Creamos una instancia directa del evento FetchCustomerDetails
                    final fetchEvent = FetchCustomerDetails(customerId);
                    customerDetailsBloc.add(fetchEvent);
                  }
                }

                // 2. Obtener el nombre de la categoría seleccionada
                String categoryName;
                final categoryState = context.read<TicketCategoryBloc>().state;
                if (categoryState is TicketCategoryLoaded) {
                  final categories = categoryState.categories;
                  final selectedCategory = categories.firstWhere(
                    (category) => category.id == _selectedCategoryId,
                    orElse: () => throw Exception('Category not found'),
                  );
                  categoryName = selectedCategory.issueName;
                } else {
                  throw Exception('Categories not loaded');
                }

                // 3. Crear el ticket con las URLs de los archivos subidos
                final ticket = SupportTicket(
                  customerName: customerName,
                  category: categoryName,
                  type: 'Support', // Tipo por defecto
                  description: _descController.text,
                  customerId: customerId,
                  files: state.fileUrls,
                );

                // 4. Enviar evento para crear el ticket
                context.read<SupportTicketBloc>().add(
                  CreateSupportTicketEvent(ticket),
                );
              } catch (e) {
                AppLogger.navError(
                  'Error creating ticket after file upload: $e',
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: ${e.toString()}')),
                );
                setState(() {
                  _isUploading = false;
                });
              }
            } else if (state is SupportTicketCreated) {
              setState(() {
                _isUploading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(
                      context,
                    ).translate('helpCenter.contact.tickets.submit.success'),
                  ),
                  backgroundColor: AppTheme.getSuccessColor(context),
                ),
              );

              // Limpiar el formulario
              _titleController.clear();
              _descController.clear();
              setState(() {
                _selectedCategoryId = null;
                _selectedImage = null;
              });

              // Volver a la pantalla anterior después de enviar el ticket
              Navigator.of(context).pop();
            } else if (state is SupportTicketError) {
              setState(() {
                _isUploading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.message}')),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            AppLocalizations.of(
              context,
            ).translate('helpCenter.contact.tickets.submit.title'),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: responsiveFontSizesScreen.headingSmall(context),
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          centerTitle: true,
          backgroundColor: AppTheme.getBackgroundColor(context),
          foregroundColor: AppTheme.getPrimaryTextColor(context),
          elevation: 0,
        ),
        backgroundColor: AppTheme.getBackgroundColor(context),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppLocalizations.of(
                        context,
                      ).translate('helpCenter.contact.tickets.submit.heading'),
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.headingMedium(
                          context,
                        ),
                        fontWeight: FontWeight.bold,
                        color: AppTheme.getPrimaryTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).translate(
                          'helpCenter.contact.tickets.submit.form.title.label',
                        ),
                        filled: true,
                        fillColor: AppTheme.getCardColor(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? AppLocalizations.of(context).translate(
                              'helpCenter.contact.tickets.submit.form.title.error',
                            )
                          : null,
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<TicketCategoryBloc, TicketCategoryState>(
                      builder: (context, state) {
                        if (state is TicketCategoryLoading) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(child: LoadingView()),
                          );
                        } else if (state is TicketCategoryError) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Error: ${state.message}',
                                  style: TextStyle(
                                    color: AppTheme.getErrorColor(context),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => context
                                      .read<TicketCategoryBloc>()
                                      .add(const LoadTicketCategoriesEvent()),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          );
                        } else if (state is TicketCategoryLoaded) {
                          final categories = state.categories.toList();

                          return DropdownButtonFormField<int>(
                            initialValue: _selectedCategoryId,
                            isExpanded: true,
                            items: categories
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category.id,
                                    child: Text(
                                      category.issueName,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _selectedCategoryId = val),
                            decoration: InputDecoration(
                              hintText: AppLocalizations.of(context).translate(
                                'helpCenter.contact.tickets.submit.form.category.label',
                              ),
                              filled: true,
                              fillColor: AppTheme.getCardColor(context),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            validator: (v) => v == null
                                ? AppLocalizations.of(context).translate(
                                    'helpCenter.contact.tickets.submit.form.category.error',
                                  )
                                : null,
                          );
                        } else {
                          // Estado inicial, mostrar un dropdown vacío
                          return DropdownButtonFormField<int>(
                            isExpanded: true,
                            items: const [],
                            onChanged: null,
                            decoration: InputDecoration(
                              hintText: 'Loading issue types...',
                              filled: true,
                              fillColor: AppTheme.getCardColor(context),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      minLines: 4,
                      maxLines: 6,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context).translate(
                          'helpCenter.contact.tickets.submit.form.description.label',
                        ),
                        filled: true,
                        fillColor: AppTheme.getCardColor(context),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? AppLocalizations.of(context).translate(
                              'helpCenter.contact.tickets.submit.form.description.error',
                            )
                          : null,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      AppLocalizations.of(context).translate(
                        'helpCenter.contact.tickets.submit.form.image.heading',
                      ),
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.bodyLarge(context),
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _selectedImage != null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_selectedImage!.path),
                                  height: 150,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: _removeImage,
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: AppTheme.getErrorColor(context),
                                    ),
                                    label: Text(
                                      AppLocalizations.of(context).translate(
                                        'helpCenter.contact.tickets.submit.form.image.remove',
                                      ),
                                      style: TextStyle(
                                        color: AppTheme.getErrorColor(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pickImage(ImageSource.gallery),
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                  ),
                                  label: Text(
                                    AppLocalizations.of(context).translate(
                                      'helpCenter.contact.tickets.submit.form.image.gallery',
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppTheme.getBorderColor(context),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 18,
                                    ),
                                    foregroundColor:
                                        AppTheme.getPrimaryTextColor(context),
                                    backgroundColor:
                                        AppTheme.getBackgroundColor(context),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _pickImage(ImageSource.camera),
                                  icon: const Icon(Icons.add_a_photo_outlined),
                                  label: Text(
                                    AppLocalizations.of(context).translate(
                                      'helpCenter.contact.tickets.submit.form.image.camera',
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppTheme.getBorderColor(context),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 18,
                                    ),
                                    foregroundColor:
                                        AppTheme.getPrimaryTextColor(context),
                                    backgroundColor:
                                        AppTheme.getBackgroundColor(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                    if (_isUploading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: LinearProgressIndicator(),
                      ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isUploading ? null : _submitTicket,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.getBackgroundPrimaryColor(
                          context,
                        ),
                        elevation: 5,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: BorderSide(
                          color: AppTheme.getPrimaryColor(context),
                          width: 2,
                        ),
                      ),
                      child: _isUploading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: LoadingView(),
                            )
                          : Text(
                              AppLocalizations.of(context).translate(
                                'helpCenter.contact.tickets.submit.form.submit',
                              ),
                              style: TextStyle(
                                fontSize: responsiveFontSizesScreen
                                    .buttonMedium(context),
                                fontWeight: FontWeight.w600,
                                color: AppTheme.getPrimaryTextButtonColor(
                                  context,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedImage != null) {
        setState(() {
          _selectedImage = pickedImage;
        });
        AppLogger.navInfo('Image selected: ${pickedImage.path}');
      }
    } catch (e) {
      if (!mounted) return;
      AppLogger.navError('Error picking image: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error selecting image: $e')));
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  Future<void> _submitTicket() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).translate('helpCenter.contact.tickets.submit.errors.category'),
          ),
          backgroundColor: AppTheme.getErrorColor(context),
        ),
      );
      return;
    }

    try {
      // 1. Obtener información del usuario autenticado
      AppLogger.navInfo('Verificando estado de autenticación');
      final authBloc = context.read<AuthBloc>();
      final authState = authBloc.state;

      // Registrar el estado actual para depuración
      AppLogger.navInfo('Estado actual de AuthBloc: ${authState.runtimeType}');

      if (authState is! AuthAuthenticated) {
        AppLogger.navError('Usuario no autenticado: ${authState.runtimeType}');
        throw Exception('Usuario no autenticado');
      }

      final user = (authBloc.state as AuthAuthenticated).user;
      final customerId = user.customerId ?? 0;

      if (customerId == 0) {
        throw Exception(
          'No se encontró ID de cliente en el usuario autenticado',
        );
      }

      // Solicitar los detalles del cliente si no están cargados
      final customerDetailsBloc = context.read<CustomerDetailsBloc>();
      if (customerDetailsBloc.state is! CustomerDetailsLoaded) {
        customerDetailsBloc.add(FetchCustomerDetails(customerId));
        // Continuamos con la información básica del usuario mientras se cargan los detalles
      }

      // Determinar el nombre a mostrar (igual que en profile_page.dart)
      String customerName;
      final customerState = customerDetailsBloc.state;
      if (customerState is CustomerDetailsLoaded) {
        customerName = customerState.customerDetails.fullName;
        AppLogger.navInfo('Usando nombre del cliente: $customerName');
      } else {
        customerName = user.name ?? user.email;
        AppLogger.navInfo(
          'Usando nombre del usuario autenticado: $customerName',
        );
      }

      // 2. Obtener el nombre de la categoría seleccionada
      String categoryName;
      final categoryState = context.read<TicketCategoryBloc>().state;
      if (categoryState is TicketCategoryLoaded) {
        final categories = categoryState.categories;
        final selectedCategory = categories.firstWhere(
          (category) => category.id == _selectedCategoryId,
          orElse: () => throw Exception('Category not found'),
        );
        categoryName = selectedCategory.issueName;
      } else {
        throw Exception('Categories not loaded');
      }

      setState(() {
        _isUploading = true;
      });

      // 3. Subir las imágenes si existen
      if (_selectedImage != null) {
        context.read<SupportTicketBloc>().add(
          UploadTicketFilesEvent([File(_selectedImage!.path)]),
        );
      } else {
        // 4. Si no hay imágenes, crear directamente el ticket
        final ticket = SupportTicket(
          customerName: customerName,
          category: categoryName,
          type: 'Support', // Tipo por defecto
          description: _descController.text,
          customerId: customerId,
          files: const [], // Sin archivos
        );

        context.read<SupportTicketBloc>().add(CreateSupportTicketEvent(ticket));
      }

      // El BlocListener se encargará de manejar los estados y mostrar los mensajes
    } catch (e) {
      AppLogger.navError('Error preparing ticket submission: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      setState(() {
        _isUploading = false;
      });
    }
  }
}
