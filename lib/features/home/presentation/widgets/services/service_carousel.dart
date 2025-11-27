import 'package:flutter/material.dart';
import 'package:uwifiapp/core/theme/app_theme.dart';

import 'free_service_card.dart';
import 'referral_service_card.dart';

class ServiceCarousel extends StatefulWidget {
  final VoidCallback? onNavigateToVideos;
  
  const ServiceCarousel({super.key, this.onNavigateToVideos});

  @override
  State<ServiceCarousel> createState() => _ServiceCarouselState();
}

class _ServiceCarouselState extends State<ServiceCarousel> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Carrusel de tarjetas
        LayoutBuilder(
          builder: (context, constraints) {
            return AspectRatio(
              aspectRatio:
                  2.2, // Puedes ajustar este valor según tus necesidades
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  FreeServiceCard(onNavigateToVideos: widget.onNavigateToVideos),
                  const ReferralServiceCard(),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // Indicadores de página dinámicos
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Indicador para la primera página (Free Service)
            Container(
              width: _currentPage == 0 ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentPage == 0
                    ? AppTheme.getPrimaryColor(context)
                    : AppTheme.getDetailsGreyColor(context),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            // Indicador para la segunda página (Referral)
            Container(
              width: _currentPage == 1 ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentPage == 1
                    ? AppTheme.getPrimaryColor(context)
                    : AppTheme.getDetailsGreyColor(context),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
