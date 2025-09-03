import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/ad_manager.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/connection_event.dart';
import '../../../invite/presentation/pages/invite_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
// ignore: unused_import
import '../../../videos/presentation/bloc/videos_bloc.dart'; // Necesario para filtrado por categorías
import '../../../videos/presentation/pages/tiktok_video_feed_page.dart';
import '../../data/services/router_location_service.dart';
import '../bloc/connection_bloc.dart';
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
  late List<Widget> _pages;

  // Variables para el manejo de anuncios
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  
  // Contador para limitar los reintentos
  int _connectionCheckRetries = 0;
  static const int _maxRetries = 5;

  final List<String> _titles = ['Free U', 'Home', 'Invite', 'Profile'];

  @override
  void initState() {
    super.initState();
    AppLogger.navInfo('HomePage initialized');
    
    // Inicializar controladores
    _pageController = PageController(initialPage: _currentIndex);
    
    // Inicializar las páginas
    _pages = [
      // ✅ Nueva página de videos ultra optimizada y modular
      const TikTokVideoFeedPage(),
      const HomeContent(),
      const InvitePage(),
      const ProfilePage(),
    ];
    
    // Cargar el anuncio banner
    _loadBannerAd();
    
    // Programar la verificación de conexión para después de que el widget esté completamente construido
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppLogger.navInfo('HomePage - Widget construido, verificando disponibilidad de blocs');
      _checkRouterConnection();
    });
  }




  
  /// Verifica si el usuario está conectado a su gateway y actualiza la ubicación
  Future<void> _checkRouterConnection() async {
    try {
      AppLogger.navInfo('_checkRouterConnection - Iniciando verificación de conexión del router');
      AppLogger.navInfo('_checkRouterConnection - Contexto actual: ${context.toString()}');
      AppLogger.navInfo('_checkRouterConnection - Ruta actual: ${ModalRoute.of(context)?.settings.name ?? "desconocida"}');
      
      // Verificar si el ConnectionBloc está disponible en el contexto
      if (!_isConnectionBlocAvailable()) {
        // Programar una verificación posterior cuando el bloc esté disponible
        AppLogger.navInfo('ConnectionBloc no disponible aún, programando verificación posterior');
        _scheduleConnectionCheck();
        return;
      }
      
      AppLogger.navInfo('_checkRouterConnection - ConnectionBloc encontrado correctamente');
      
      // Obtener el estado actual del bloc de conexión
      final connectionState = context.read<ConnectionBloc>().state;
      
      // Solo proceder si tenemos información del gateway
      if (connectionState is ConnectionLoaded) {
        // Obtener el ID del producto de inventario (necesario para la actualización)
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          // Obtener el customerId del usuario autenticado
          final customerId = authState.user.customerId;
          
          if (customerId != null) {
            // Obtener el ConnectionBloc para acceder al método getCustomerBundle
            final connectionBloc = context.read<ConnectionBloc>();
            
            // Disparar un evento para obtener la información de conexión
            // Esto asegura que tengamos la información más reciente
            connectionBloc.add(GetConnectionInfoEvent(customerId));
            
            // Esperar un momento para que se procese el evento
            await Future.delayed(const Duration(milliseconds: 500));
            
            // Verificar el estado actualizado
            final updatedState = connectionBloc.state;
            
            if (updatedState is ConnectionLoaded && 
                connectionState.gatewayInfo.serialNumber != null) {
              
              // Crear el servicio de ubicación del router
              final routerLocationService = RouterLocationService(
                supabaseClient: Supabase.instance.client,
              );
              
              // Verificar y actualizar la ubicación si es necesario
              final updated = await routerLocationService.checkAndUpdateRouterLocation(
                gatewayInfo: updatedState.gatewayInfo,
                inventoryProductId: customerId, // Usamos customerId como inventoryProductId
              );
              
              if (updated) {
                AppLogger.navInfo('Ubicación del router actualizada correctamente');
              }
            }
          }
        }
      }
    } catch (e) {
      AppLogger.navError('Error al verificar la conexión del router: $e');
      // Programar una verificación posterior en caso de error
      _scheduleConnectionCheck();
    }
  }
  
  /// Verifica si el ConnectionBloc está disponible en el contexto
  bool _isConnectionBlocAvailable() {
    try {
      // Verificar si el contexto es válido
      if (!mounted) {
        AppLogger.navError('_isConnectionBlocAvailable - Widget no montado, no se puede acceder al contexto');
        return false;
      }
      
      // Verificar si hay ancestros en el árbol de widgets
      final ancestorWidgets = <String>[];
      try {
        context.visitAncestorElements((element) {
          ancestorWidgets.add(element.widget.toString());
          return true;
        });
        AppLogger.navInfo('_isConnectionBlocAvailable - Ancestros encontrados: ${ancestorWidgets.length}');
      } catch (e) {
        AppLogger.navError('_isConnectionBlocAvailable - Error al buscar ancestros: ${e.toString()}');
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
      AppLogger.navError('Número máximo de reintentos alcanzado ($_maxRetries). Abortando verificación de conexión del router.');
      return;
    }
    
    _connectionCheckRetries++;
    
    // Esperar a que la UI se estabilice y los providers estén disponibles
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        AppLogger.navInfo('Reintentando verificación de conexión del router (intento $_connectionCheckRetries/$_maxRetries)');
        AppLogger.navInfo('Estado actual del widget: ${mounted ? "montado" : "desmontado"}');
        
        // Verificar si estamos en el árbol de widgets correcto
        try {
          final providers = <String>[];
          context.visitAncestorElements((element) {
            if (element.widget is BlocProvider) {
              providers.add(element.widget.toString());
            }
            return true;
          });
          AppLogger.navInfo('Providers encontrados en el árbol: ${providers.join(", ")}');
        } catch (e) {
          AppLogger.navError('Error al buscar providers: ${e.toString()}');
        }
        
        _checkRouterConnection();
      } else {
        AppLogger.navError('Widget desmontado, no se puede reintentar la verificación');
      }
    });
  }

  // Método para cargar el anuncio banner adaptativo
  void _loadBannerAd() {
    // Primero cargamos un banner estándar para asegurar que haya un anuncio
    _bannerAd = AdManager.createBannerAd();
    _bannerAd!
        .load()
        .then((value) {
          if (mounted) {
            setState(() {
              _isAdLoaded = true;
            });
          }
        })
        .catchError((error) {
          AppLogger.navInfo('Error al cargar el anuncio: $error');
          _isAdLoaded = false;
        });

    // Luego, una vez que el widget esté completamente montado, intentamos cargar un banner adaptativo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final width = MediaQuery.of(context).size.width.truncate();
      AdManager.createAdaptiveBannerAd(width).then((adaptiveBanner) {
        if (adaptiveBanner != null && mounted) {
          // Disponer del banner anterior si existe
          _bannerAd?.dispose();

          // Asignar y cargar el nuevo banner adaptativo
          _bannerAd = adaptiveBanner;
          _bannerAd!
              .load()
              .then((_) {
                if (mounted) {
                  setState(() {
                    _isAdLoaded = true;
                  });
                }
              })
              .catchError((error) {
                AppLogger.navInfo(
                  'Error al cargar el anuncio adaptativo: $error',
                );
              });
        }
      });
    });
  }

  // Widget para mostrar un banner de prueba cuando no se puede cargar un anuncio real
  Widget _buildTestAdBanner() {
    return Container(
      height: 60,
      width: double.infinity,
      color: Colors.black87,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: Text(
              'Nice job!',
              style: TextStyle(
                color: Colors.blue.shade400,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Test mode',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: Row(
              children: [
                const Text(
                  'Test ad.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(width: 8),
                Image.asset('assets/admob.png', width: 24, height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    // Liberar recursos del anuncio
    _bannerAd?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              title: Text(_titles[_currentIndex]),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              elevation: 0,
              toolbarHeight: 50, // ✅ AppBar más pequeño
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  color: Colors.white70,
                  iconSize: 22, // ✅ Iconos más pequeños
                  onPressed: () {
                    // Acción para notificaciones
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  color: Colors.red,
                  iconSize: 22, // ✅ Agregar logout también en Videos
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                ),
              ],
            )
          : _currentIndex == 1
          ? AppBar(
              title: Text(_titles[_currentIndex]),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              toolbarHeight: 50, // ✅ AppBar para Home también
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  color: Colors.black87,
                  iconSize: 22, // ✅ Iconos más pequeños
                  onPressed: () {
                    // Acción para notificaciones
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  color: Colors.red,
                  iconSize: 22, // ✅ Agregar logout en Home
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                ),
              ],
            )
          : AppBar(
              title: Text(_titles[_currentIndex]),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 0,
              toolbarHeight: 50, // ✅ AppBar más pequeño
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  color: Colors.black87,
                  iconSize: 22, // ✅ Iconos más pequeños
                  onPressed: () {
                    // Acción para notificaciones
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  color: Colors.red,
                  iconSize: 22, // ✅ Iconos más pequeños
                  onPressed: () {
                    _showLogoutDialog(context);
                  },
                ),
              ],
            ),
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
            // Ajustar posición según la plataforma y si hay anuncios
            bottom: _isAdLoaded
                ? (Platform.isIOS
                      ? 50
                      : 100) // iOS: 5, Android: 110 cuando hay anuncios
                : (Platform.isIOS
                      ? 10
                      : 40), // iOS: 5, Android: 30 cuando no hay anuncios
            left: 0,
            right: 0,
            child: FloatingNavigationBar(
              currentIndex: _currentIndex,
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
            ),
          ),

          // Banner de anuncios en la parte inferior
          Positioned(
            bottom: Platform.isIOS ? 0 : 40, // iOS: 0, Android: 40
            left: 0,
            right: 0,
            child: Container(
              width: MediaQuery.of(context).size.width,
              color: Colors.white,
              child:
                  // _isAdLoaded && _bannerAd != null
                  // ? SizedBox(
                  //     width: MediaQuery.of(context).size.width,
                  //     height: _bannerAd!.size.height.toDouble(),
                  //     child: AdWidget(ad: _bannerAd!),
                  //   )
                  // :
                  _buildTestAdBanner(),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              AppLogger.authInfo('Logout button pressed by user');
              Navigator.pop(context);
              final authBloc = context.read<AuthBloc>();
              AppLogger.authInfo(
                'Using AuthBloc instance - ${authBloc.hashCode}',
              );
              AppLogger.authInfo('Sending LogoutRequested event...');
              authBloc.add(LogoutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
