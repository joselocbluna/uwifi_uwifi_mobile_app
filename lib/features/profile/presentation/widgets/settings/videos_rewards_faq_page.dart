import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/app_localizations.dart';
import '../../../../../core/utils/responsive_font_sizes_screen.dart';

class VideosRewardsFaqPage extends StatelessWidget {
  const VideosRewardsFaqPage({super.key});

  @override
  Widget build(BuildContext context) {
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
        'answer': AppLocalizations.of(
          context,
        ).translate('videosRewardsFaq.faqs.answer2'),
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
        'answer': AppLocalizations.of(
          context,
        ).translate('videosRewardsFaq.faqs.answer4'),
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
            Row(
              children: [
                Icon(
                  Icons.ondemand_video,
                  size: 36,
                  color: AppTheme.getPrimaryTextColor(context),
                ),
                const SizedBox(width: 12),
                Text(
                  AppLocalizations.of(
                    context,
                  ).translate('videosRewardsFaq.title'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: responsiveFontSizesScreen.headingMedium(context),
                    color: AppTheme.getPrimaryTextColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView.separated(
                itemCount: faqs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final faq = faqs[index];
                  return _FaqAccordion(
                    question: faq['question'] as String,
                    answer: faq['answer'] as String,
                  );
                },
              ),
            ),
          ],
        ),
      ),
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
