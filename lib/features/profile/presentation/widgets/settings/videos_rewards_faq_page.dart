import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uwifiapp/core/presentation/widgets/ad_banner_widget.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/app_logger.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../../home/presentation/bloc/service_bloc.dart';
import '../../../../home/presentation/bloc/service_state.dart';

class VideosRewardsFaqPage extends StatefulWidget {
  const VideosRewardsFaqPage({super.key});

  @override
  State<VideosRewardsFaqPage> createState() => _VideosRewardsFaqPageState();
}

class _VideosRewardsFaqPageState extends State<VideosRewardsFaqPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _titleFadeAnimation;
  late Animation<Offset> _titleSlideAnimation;
  late List<Animation<double>> _faqFadeAnimations;
  late List<Animation<Offset>> _faqSlideAnimations;
  final int _faqCount = 7;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _titleSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOutCubic),
      ),
    );

    _faqFadeAnimations = List.generate(_faqCount, (index) {
      final start = 0.2 + (index * 0.07);
      final end = start + 0.3;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });

    _faqSlideAnimations = List.generate(_faqCount, (index) {
      final start = 0.2 + (index * 0.07);
      final end = start + 0.3;
      return Tween<Offset>(
        begin: const Offset(0, 0.3),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServiceBloc, ServiceState>(
      builder: (context, serviceState) {
        // Obtener el precio del servicio base (U-Wifi Internet, serviceId = 1)
        double basePrice = 55.0; // Valor por defecto

        if (serviceState is ServiceLoaded && serviceState.services.isNotEmpty) {
          // Buscar el servicio con serviceId = 1 (U-Wifi Internet)
          try {
            final baseService = serviceState.services.firstWhere(
              (service) => service.serviceId == 1,
            );
            basePrice = baseService.value;
          } catch (e) {
            // Si no se encuentra el servicio con ID 1, usar el valor por defecto
            AppLogger.navInfo(
              'Servicio base no encontrado en FAQs, usando valor por defecto: \$basePrice',
            );
          }
        }

        // Parámetro para reemplazar {basePrice} en las traducciones
        final priceParam = {'basePrice': '\$${basePrice.toStringAsFixed(0)}'};

        final List<Map<String, String>> faqs = [
          {
            'question': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.question1'),
            'answer': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.answer1'),
          },
          {
            'question': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.question2'),
            'answer': AppLocalizations.of(context).translateWithNamedParams(
              'videosRewardsFaq.faqs.answer2',
              priceParam,
            ),
          },
          {
            'question': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.question3'),
            'answer': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.answer3'),
          },
          {
            'question': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.question4'),
            'answer': AppLocalizations.of(context).translateWithNamedParams(
              'videosRewardsFaq.faqs.answer4',
              priceParam,
            ),
          },
          {
            'question': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.question5'),
            'answer': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.answer5'),
          },
          {
            'question': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.question6'),
            'answer': AppLocalizations.of(
              context,
            ).translate('videosRewardsFaq.faqs.answer6'),
          },
        ];
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              AppLocalizations.of(context).translate('helpCenter.title'),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsiveFontSizesScreen.headingMedium(context),
                color: AppTheme.getPrimaryTextColor(context),
              ),
            ),
            centerTitle: true,
            backgroundColor: AppTheme.getBackgroundColor(context),
            elevation: 0,
          ),
          backgroundColor: AppTheme.getBackgroundColor(context),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeTransition(
                  opacity: _titleFadeAnimation,
                  child: SlideTransition(
                    position: _titleSlideAnimation,
                    child: Row(
                      children: [
                        Icon(
                          Icons.ondemand_video,
                          size: 36,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).translate('videosRewardsFaq.title'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsiveFontSizesScreen.headingMedium(
                                context,
                              ),
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView.separated(
                    itemCount: faqs.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final faq = faqs[index];
                      return FadeTransition(
                        opacity: _faqFadeAnimations[index],
                        child: SlideTransition(
                          position: _faqSlideAnimations[index],
                          child: _FaqAccordion(
                            question: faq['question'] as String,
                            answer: faq['answer'] as String,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
        );
      },
    );
  }
}

class _FaqAccordion extends StatefulWidget {
  final String question;
  final String answer;
  const _FaqAccordion({required this.question, required this.answer});

  @override
  State<_FaqAccordion> createState() => _FaqAccordionState();
}

class _FaqAccordionState extends State<_FaqAccordion> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        boxShadow: [
          BoxShadow(
            color: AppTheme.getBoxShadowColor(context).withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: AppTheme.getTrasnparentColor(context),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => expanded = !expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: responsiveFontSizesScreen.bodyLarge(
                            context,
                          ),
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                    ),
                    Icon(
                      expanded ? Icons.expand_less : Icons.expand_more,
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                  ],
                ),
                if (expanded && widget.answer.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.answer,
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyMedium(context),
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
