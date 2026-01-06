import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart' as app_auth;
import '../../../invite/presentation/pages/invite_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
// ignore: unused_import
import '../../../videos/presentation/bloc/videos_bloc.dart'; // Necesario para filtrado por categorías
import '../../../videos/presentation/pages/tiktok_video_feed_page.dart';
import '../../data/services/router_location_service.dart';
import '../bloc/connection_bloc.dart';
import '../bloc/connection_event.dart';
import '../bloc/connection_state.dart';
import '../widgets/home_content.dart';
import '../widgets/navigation/floating_nav_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 1; // ✅ Start with Home selected instead of Videos
  late PageController _pageController;
  List<Widget> _pages =
      []; // Inicializar vacío, se llenará en didChangeDependencies

  // Contador para limitar los reintentos
  int _connectionCheckRetries = 0;
  static const int _maxRetries = 5;

  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('HomePage initialized');

    // Inicializar controladores
    _pageController = PageController(initialPage: _currentIndex);

    // Programar la verificación de conexión para después de que el widget esté completamente construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppLogger.navInfo(
        'HomePage - Widget construido, verificando disponibilidad de blocs',
      );
      _checkRouterConnection();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Inicializar las páginas según el rol del usuario
    if (_pages.isEmpty) {
      final authState = context.read<AuthBloc>().state;
      final user = authState is app_auth.AuthAuthenticated
          ? authState.user
          : null;

      _pages = [
        // ✅ Nueva página de videos ultra optimizada y modular
        const TikTokVideoFeedPage(),
        HomeContent(
          onNavigateToVideos: () {
            // Navegar a la página de videos (índice 0)
            setState(() {
              _currentIndex = 0;
            });
            _pageController.animateToPage(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
        ),
        // Solo agregar InvitePage si NO es afiliado
        if (user == null || !user.isAffiliate) const InvitePage(),
        const ProfilePage(),
      ];

      AppLogger.navInfo(
        'HomePage - Páginas inicializadas. Total: ${_pages.length}, Usuario afiliado: ${user?.isAffiliate}',
      );
    }
  }

  /// Verifica si el usuario está conectado a su gateway y actualiza la ubicación
  Future<void> _checkRouterConnection() async {
    try {
      AppLogger.navInfo(
        '_checkRouterConnection - Iniciando verificación de conexión del router',
      );
      AppLogger.navInfo(
        '_checkRouterConnection - Contexto actual: ${context.toString()}',
      );
      AppLogger.navInfo(
        '_checkRouterConnection - Ruta actual: ${ModalRoute.of(context)?.settings.name ?? "desconocida"}',
      );

      // Verificar si el ConnectionBloc está disponible en el contexto
      if (!_isConnectionBlocAvailable()) {
        // Programar una verificación posterior cuando el bloc esté disponible
        AppLogger.navInfo(
          'ConnectionBloc no disponible aún, programando verificación posterior',
        );
        _scheduleConnectionCheck();
        return;
      }

      AppLogger.navInfo(
        '_checkRouterConnection - ConnectionBloc encontrado correctamente',
      );

      // Obtener el estado actual del bloc de conexión
      final connectionBloc = context.read<ConnectionBloc>();
      final connectionState = connectionBloc.state;
      AppLogger.navInfo(
        '_checkRouterConnection - Estado actual del ConnectionBloc: ${connectionState.runtimeType}',
      );

      // Obtener el AuthBloc para acceder al customerId
      final authState = context.read<AuthBloc>().state;
      if (authState is! app_auth.AuthAuthenticated) {
        AppLogger.navError('_checkRouterConnection - Usuario no autenticado');
        return;
      }

      // Obtener el customerId del usuario autenticado
      final customerId = authState.user.customerId;
      if (customerId == null) {
        AppLogger.navError('_checkRouterConnection - CustomerId es nulo');
        return;
      }

      // Si el estado no es ConnectionLoaded, forzar la carga de datos
      if (connectionState is! ConnectionLoaded) {
        AppLogger.navInfo(
          '_checkRouterConnection - Estado no es ConnectionLoaded, disparando GetConnectionInfoEvent',
        );
        connectionBloc.add(GetConnectionInfoEvent(customerId));

        // Esperar un momento para que se procese el evento
        AppLogger.navInfo(
          '_checkRouterConnection - Esperando 1000ms para que se procese el evento',
        );
        await Future.delayed(const Duration(milliseconds: 1000));

        // Verificar el estado actualizado
        final updatedState = connectionBloc.state;
        AppLogger.navInfo(
          '_checkRouterConnection - Estado actualizado: ${updatedState.runtimeType}',
        );

        // Si todavía no es ConnectionLoaded, programar otra verificación
        if (updatedState is! ConnectionLoaded) {
          AppLogger.navInfo(
            '_checkRouterConnection - Estado sigue sin ser ConnectionLoaded, programando verificación posterior',
          );
          _scheduleConnectionCheck();
          return;
        }

        // Continuar con el estado actualizado
        if (updatedState.gatewayInfo.serialNumber != null) {
          _updateRouterLocation(
            updatedState.gatewayInfo.serialNumber!,
            customerId,
          );
        } else {
          AppLogger.navError(
            '_checkRouterConnection - Serial number es nulo en el estado actualizado',
          );
        }
      } else {
        // Ya tenemos un estado ConnectionLoaded, proceder directamente
        if (connectionState.gatewayInfo.serialNumber != null) {
          _updateRouterLocation(
            connectionState.gatewayInfo.serialNumber!,
            customerId,
          );
        } else {
          AppLogger.navError(
            '_checkRouterConnection - Serial number es nulo en el estado actual',
          );
        }
      }
    } catch (e) {
      AppLogger.navError('_checkRouterConnection - Error: ${e.toString()}');
      _scheduleConnectionCheck();
    }
  }

  /// Actualiza la ubicación del router usando el servicio RouterLocationService
  Future<void> _updateRouterLocation(
    String serialNumber,
    int customerId,
  ) async {
    try {
      AppLogger.navInfo(
        '_updateRouterLocation - Serial number válido: $serialNumber, creando RouterLocationService',
      );

      // Crear el servicio de ubicación del router con el contexto para mostrar diálogos
      final routerLocationService = RouterLocationService(
        supabaseClient: Supabase.instance.client,
        context: context, // Pasar el contexto para mostrar diálogos de permisos
      );

      // Obtener el ConnectionBloc para acceder a la información del gateway
      final connectionBloc = context.read<ConnectionBloc>();
      final connectionState = connectionBloc.state;

      if (connectionState is! ConnectionLoaded) {
        AppLogger.navError(
          '_updateRouterLocation - Estado no es ConnectionLoaded: ${connectionState.runtimeType}',
        );
        return;
      }

      // Ya verificamos que connectionState es ConnectionLoaded
      final gatewayInfo = connectionState.gatewayInfo;

      AppLogger.navInfo(
        '_updateRouterLocation - Llamando a checkAndUpdateRouterLocation con serialNumber: $serialNumber',
      );

      // Usar el serialNumber y gatewayInfo para la actualización
      await routerLocationService.checkAndUpdateRouterLocation(
        serialNumber: serialNumber,
        gatewayInfo: gatewayInfo,
      );

      AppLogger.navInfo(
        '_updateRouterLocation - Actualización de ubicación completada exitosamente',
      );
    } catch (e) {
      AppLogger.navError('_updateRouterLocation - Error: ${e.toString()}');
    }
  }

  /// Verifica si el ConnectionBloc está disponible en el contexto
  bool _isConnectionBlocAvailable() {
    try {
      // Verificar si el contexto es válido
      if (!mounted) {
        AppLogger.navError(
          '_isConnectionBlocAvailable - Widget no montado, no se puede acceder al contexto',
        );
        return false;
      }

      // Verificar si hay ancestros en el árbol de widgets
      final ancestorWidgets = <String>[];
      try {
        context.visitAncestorElements((element) {
          ancestorWidgets.add(element.widget.toString());
          return true;
        });
        AppLogger.navInfo(
          '_isConnectionBlocAvailable - Ancestros encontrados: ${ancestorWidgets.length}',
        );
      } catch (e) {
        AppLogger.navError(
          '_isConnectionBlocAvailable - Error al buscar ancestros: ${e.toString()}',
        );
      }

      // Intentar acceder al ConnectionBloc
      final bloc = context.read<ConnectionBloc>();
      AppLogger.navInfo('ConnectionBloc encontrado con ID: ${bloc.hashCode}');
      return true;
    } catch (e) {
      // Si hay una excepción, el bloc no está disponible
      AppLogger.navError('ConnectionBloc no disponible: ${e.toString()}');
      return false;
    }
  }

  /// Programa una verificación posterior de la conexión
  void _scheduleConnectionCheck() {
    // Limitar el número de reintentos para evitar ciclos infinitos
    if (_connectionCheckRetries >= _maxRetries) {
      AppLogger.navError(
        'Número máximo de reintentos alcanzado ($_maxRetries). Abortando verificación de conexión del router.',
      );
      return;
    }

    _connectionCheckRetries++;

    // Esperar a que la UI se estabilice y los providers estén disponibles
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        AppLogger.navInfo(
          'Reintentando verificación de conexión del router (intento $_connectionCheckRetries/$_maxRetries)',
        );
        AppLogger.navInfo(
          'Estado actual del widget: ${mounted ? "montado" : "desmontado"}',
        );

        // Verificar si estamos en el árbol de widgets correcto
        try {
          final providers = <String>[];
          context.visitAncestorElements((element) {
            if (element.widget is BlocProvider) {
              providers.add(element.widget.toString());
            }
            return true;
          });
          AppLogger.navInfo(
            'Providers encontrados en el árbol: ${providers.join(", ")}',
          );
        } catch (e) {
          AppLogger.navError('Error al buscar providers: ${e.toString()}');
        }

        _checkRouterConnection();
      } else {
        AppLogger.navError(
          'Widget desmontado, no se puede reintentar la verificación',
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Contenido principal
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            children: _pages,
          ),

          // Barra de navegación flotante
          Positioned(
            // Ajustar posición según la plataforma
            bottom: Platform.isIOS ? 50 : 100,
            left: 0,
            right: 0,
            child: BlocBuilder<AuthBloc, app_auth.AuthState>(
              builder: (context, authState) {
                final user = authState is app_auth.AuthAuthenticated
                    ? authState.user
                    : null;

                return FloatingNavigationBar(
                  currentIndex: _currentIndex,
                  user: user, // Pasar el usuario para verificar permisos
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                );
              },
            ),
          ),

          // Banner de anuncios en la parte inferior
          Positioned(
            bottom: Platform.isIOS ? 0 : 48, // iOS: 0, Android: 48
            left: 0,
            right: 0,
            child: Container(
              width: MediaQuery.of(context).size.width,
              color: AppTheme.getCardColor(context),
              child: const AdBannerWidget(),
            ),
          ),
        ],
      ),
    );
  }
}
