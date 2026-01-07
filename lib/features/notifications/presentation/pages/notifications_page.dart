import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/ad_banner_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';

/// Página de notificaciones
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated &&
        authState.user.customerAfiliateId != null) {
      final customerId = authState.user.customerAfiliateId!;
      context.read<NotificationBloc>().add(LoadNotificationsEvent(customerId));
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
          AppLocalizations.of(context).translate('notifications.title'),
          style: TextStyle(
            color: AppTheme.getPrimaryTextColor(context),
            fontSize: responsiveFontSizesScreen.headingMedium(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Botón de filtros
          BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is! NotificationLoaded) return const SizedBox();

              return PopupMenuButton<String>(
                icon: Icon(
                  Icons.filter_list,
                  color: AppTheme.getPrimaryTextColor(context),
                ),
                onSelected: (filter) {
                  context.read<NotificationBloc>().add(
                    FilterNotificationsEvent(filter),
                  );
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'all',
                    child: Row(
                      children: [
                        Icon(
                          Icons.list,
                          color: state.currentFilter == 'all'
                              ? AppTheme.getPrimaryColor(context)
                              : AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('notifications.filters.all'),
                          style: TextStyle(
                            color: state.currentFilter == 'all'
                                ? AppTheme.getPrimaryColor(context)
                                : AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'unread',
                    child: Row(
                      children: [
                        Icon(
                          Icons.mark_email_unread,
                          color: state.currentFilter == 'unread'
                              ? AppTheme.getPrimaryColor(context)
                              : AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('notifications.filters.unread'),
                          style: TextStyle(
                            color: state.currentFilter == 'unread'
                                ? AppTheme.getPrimaryColor(context)
                                : AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'read',
                    child: Row(
                      children: [
                        Icon(
                          Icons.mark_email_read,
                          color: state.currentFilter == 'read'
                              ? AppTheme.getPrimaryColor(context)
                              : AppTheme.getSecondaryTextColor(context),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppLocalizations.of(
                            context,
                          ).translate('notifications.filters.read'),
                          style: TextStyle(
                            color: state.currentFilter == 'read'
                                ? AppTheme.getPrimaryColor(context)
                                : AppTheme.getPrimaryTextColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          // Botón de marcar todas como leídas
          BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is! NotificationLoaded || state.unreadCount == 0) {
                return const SizedBox();
              }

              return IconButton(
                icon: Icon(
                  Icons.done_all,
                  color: AppTheme.getPrimaryTextColor(context),
                ),
                tooltip: AppLocalizations.of(
                  context,
                ).translate('notifications.markAllAsRead'),
                onPressed: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated &&
                      authState.user.customerAfiliateId != null) {
                    context.read<NotificationBloc>().add(
                      MarkAllAsReadEvent(
                        customerId: authState.user.customerAfiliateId!,
                        userId: authState.user.id,
                      ),
                    );
                  }
                },
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NotificationError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 80,
                      color: AppTheme.getSecondaryTextColor(context),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      state.message,
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.bodyMedium(context),
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is NotificationLoaded || state is NewNotificationReceived) {
            final loadedState = state is NotificationLoaded
                ? state
                : NotificationLoaded(
                    notifications:
                        (state as NewNotificationReceived).allNotifications,
                    unreadCount: state.unreadCount,
                  );

            final notifications = loadedState.filteredNotifications;

            if (notifications.isEmpty) {
              return _buildEmptyState(context);
            }

            return RefreshIndicator(
              onRefresh: () async {
                _loadNotifications();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _buildNotificationCard(context, notification);
                },
              ),
            );
          }

          return _buildEmptyState(context);
        },
      ),
      bottomNavigationBar: const SafeArea(child: AdBannerWidget()),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_outlined,
              size: 80,
              color: AppTheme.getSecondaryTextColor(context),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(
                context,
              ).translate('notifications.noNotifications'),
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.headingSmall(context),
                fontWeight: FontWeight.w600,
                color: AppTheme.getPrimaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(
                context,
              ).translate('notifications.noNotificationsMessage'),
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.bodyMedium(context),
                color: AppTheme.getSecondaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, notification) {
    final isUnread = notification.isUnread;
    final dateFormat = DateFormat('MMM d, yyyy • h:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isUnread
          ? AppTheme.getCardColor(context)
          : AppTheme.getTertiaryBackgroundColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isUnread
              ? AppTheme.getPrimaryColor(context)
              : AppTheme.getTrasnparentColor(context),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () {
          if (isUnread) {
            final authState = context.read<AuthBloc>().state;
            if (authState is AuthAuthenticated) {
              context.read<NotificationBloc>().add(
                MarkAsReadEvent(
                  notificationId: notification.notificationId,
                  userId: authState.user.id,
                ),
              );
            }
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icono
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.getPrimaryColor(
                    context,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getIconForType(notification.notificationType),
                  color: AppTheme.getPrimaryColor(context),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              // Contenido
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.notificationType,
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                              fontWeight: FontWeight.bold,
                              color: AppTheme.getPrimaryTextColor(context),
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppTheme.getPrimaryColor(context),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.bodySmall(context),
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dateFormat.format(notification.createdAt),
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.bodySmall(context),
                        color: AppTheme.getSecondaryTextColor(
                          context,
                        ).withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'contact us form':
        return Icons.contact_support;
      case 'expired invoice':
        return Icons.receipt_long;
      default:
        return Icons.notifications;
    }
  }
}
