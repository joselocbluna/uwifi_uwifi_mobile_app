import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/widgets/loading_view.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_localizations.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/responsive_font_sizes_screen.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile/presentation/widgets/settings/submit_ticket_page.dart';
import '../../domain/entities/support_ticket.dart';
import '../bloc/tickets_list_bloc.dart';
import '../bloc/tickets_list_event.dart';
import '../bloc/tickets_list_state.dart';
import 'ticket_detail_page.dart';

class TicketsListPage extends StatefulWidget {
  const TicketsListPage({super.key});

  @override
  State<TicketsListPage> createState() => _TicketsListPageState();
}

class _TicketsListPageState extends State<TicketsListPage> {
  // Variable para controlar el orden de los tickets
  bool _newestFirst = true;
  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  void _loadTickets() {
    final authBloc = context.read<AuthBloc>();
    final authState = authBloc.state;

    if (authState is AuthAuthenticated && authState.user.customerId != null) {
      final customerId = authState.user.customerId!;
      context.read<TicketsListBloc>().add(LoadTicketsEvent(customerId));
    } else {
      AppLogger.navError('Usuario no autenticado o sin customerId');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppLocalizations.of(
            context,
          ).translate('helpCenter.contact.tickets.title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsiveFontSizesScreen.headingMedium(context),
            color: AppTheme.getPrimaryTextColor(context),
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.getBackgroundColor(context),
        foregroundColor: AppTheme.getPrimaryTextColor(context),
        elevation: 0,
        actions: [
          // Toggle switch animado para ordenar tickets
          Container(
            width: 150,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppTheme.getCardColor(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.getBorderColor(context)),
            ),
            child: AnimatedToggleSwitch<bool>.dual(
              current: _newestFirst,
              first: false,
              second: true,
              spacing: 10.0,
              height: 38,
              borderWidth: 1.0,
              style: ToggleStyle(
                borderColor: AppTheme.getBorderColor(context),
                backgroundColor: AppTheme.getSecondaryBackgroundColor(context),
                borderRadius: BorderRadius.circular(
                  10.0,
                ), // Bordes más redondeados
                indicatorBorderRadius: BorderRadius.circular(8.0),
                indicatorColor: AppTheme.getCardColor(context),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    spreadRadius: 0.5,
                    blurRadius: 1.5,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              iconBuilder: (value) => Transform(
                transform: value
                    ? Matrix4.rotationX(3.14159) // Invertir para Newest
                    : Matrix4.identity(), // Normal para Oldest
                alignment: Alignment.center,
                child: Icon(
                  Icons.sort,
                  size: 20,
                  color: AppTheme.getSecondaryTextColor(context),
                ),
              ),
              textBuilder: (value) => value
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        AppLocalizations.of(
                          context,
                        ).translate('helpCenter.contact.tickets.newestFirst'),
                        style: TextStyle(
                          fontSize: responsiveFontSizesScreen.bodyMedium(
                            context,
                          ),
                          fontWeight: FontWeight.w500,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        AppLocalizations.of(
                          context,
                        ).translate('helpCenter.contact.tickets.oldestFirst'),
                        style: TextStyle(
                          fontSize: responsiveFontSizesScreen.bodyMedium(
                            context,
                          ),
                          fontWeight: FontWeight.w500,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                    ),
              onChanged: (value) {
                setState(() {
                  _newestFirst = value;
                });
              },
            ),
          ),
        ],
      ),
      body: BlocBuilder<TicketsListBloc, TicketsListState>(
        builder: (context, state) {
          if (state is TicketsListLoading) {
            return const Center(child: LoadingView());
          } else if (state is TicketsListLoaded) {
            if (state.tickets.isEmpty) {
              return _buildEmptyState();
            }
            return _buildTicketsList(state.tickets);
          } else if (state is TicketsListError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 60,
                    color: AppTheme.getErrorColor(context),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${AppLocalizations.of(context).translate('helpCenter.contact.tickets.error.title')}: ${state.message}',
                    style: TextStyle(
                      fontSize: responsiveFontSizesScreen.bodyLarge(context),
                      color: AppTheme.getPrimaryTextColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadTickets,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.getBackgroundPrimaryColor(
                        context,
                      ),
                      elevation: 5,
                    ),
                    child: Text(
                      AppLocalizations.of(context).translate(
                        'helpCenter.contact.tickets.error.retryButton',
                      ),
                      style: TextStyle(
                        fontSize: responsiveFontSizesScreen.buttonMedium(
                          context,
                        ),
                        fontWeight: FontWeight.w600,
                        color: AppTheme.getPrimaryTextButtonColor(context),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return _buildEmptyState();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Verificamos si podemos obtener el AuthBloc del contexto actual
          try {
            final authBloc = BlocProvider.of<AuthBloc>(context);
            AppLogger.navInfo(
              'TicketsListPage: Estado de AuthBloc: ${authBloc.state.runtimeType}',
            );

            Navigator.of(context)
                .push(
              MaterialPageRoute(
                builder: (context) => BlocProvider.value(
                  value: authBloc,
                  child: const SubmitTicketPageProvider(),
                ),
              ),
            )
                .then((_) {
              // Recargar la lista de tickets cuando regresemos
              _loadTickets();
            });
          } catch (e) {
            AppLogger.navError(
              'Error al obtener AuthBloc en TicketsListPage: $e',
            );
            // Si no podemos obtener el AuthBloc, mostramos un mensaje de error
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(
                    context,
                  ).translate('helpCenter.contact.tickets.error.authError'),
                  style: TextStyle(color: AppTheme.getInfoColor(context)),
                ),
                backgroundColor: AppTheme.getErrorColor(context),
              ),
            );
          }
        },
        backgroundColor: AppTheme.getPrimaryColor(context),
        child: Icon(Icons.add, color: AppTheme.getInfoColor(context)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.support_agent,
            size: 80,
            color: AppTheme.getSecondaryTextColor(context),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(
              context,
            ).translate('helpCenter.contact.tickets.emptyState.title'),
            style: TextStyle(
              fontSize: responsiveFontSizesScreen.headingSmall(context),
              fontWeight: FontWeight.bold,
              color: AppTheme.getPrimaryTextColor(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(
              context,
            ).translate('helpCenter.contact.tickets.emptyState.description'),
            style: TextStyle(
              fontSize: responsiveFontSizesScreen.bodyLarge(context),
              color: AppTheme.getSecondaryTextColor(context),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              try {
                final authBloc = BlocProvider.of<AuthBloc>(context);
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: authBloc,
                          child: const SubmitTicketPageProvider(),
                        ),
                      ),
                    )
                    .then((_) => _loadTickets());
              } catch (e) {
                AppLogger.navError('Error al navegar: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).translate(
                        'helpCenter.contact.tickets.error.createError',
                      ),
                      style: TextStyle(
                        color: AppTheme.getSecondaryTextColor(context),
                      ),
                    ),
                    backgroundColor: AppTheme.getErrorColor(context),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.getBackgroundPrimaryColor(context),
              elevation: 5,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              side: BorderSide(
                color: AppTheme.getPrimaryColor(context),
                width: 2,
              ),
            ),
            child: Text(
              AppLocalizations.of(
                context,
              ).translate('helpCenter.contact.tickets.emptyState.createButton'),
              style: TextStyle(
                fontSize: responsiveFontSizesScreen.buttonMedium(context),
                fontWeight: FontWeight.w600,
                color: AppTheme.getPrimaryTextButtonColor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketsList(List<SupportTicket> tickets) {
    // Ordenar los tickets según la selección del usuario
    final sortedTickets = List<SupportTicket>.from(tickets);
    sortedTickets.sort((a, b) {
      // Convertir las fechas de string a DateTime para comparar
      final dateA =
          a.createdAt != null ? DateTime.parse(a.createdAt!) : DateTime(1970);
      final dateB =
          b.createdAt != null ? DateTime.parse(b.createdAt!) : DateTime(1970);

      // Si _newestFirst es true, ordenar de más reciente a más antiguo (b comparado con a)
      // Si _newestFirst es false, ordenar de más antiguo a más reciente (a comparado con b)
      return _newestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedTickets.length,
      itemBuilder: (context, index) {
        final ticket = sortedTickets[index];
        return _TicketCard(ticket: ticket);
      },
    );
  }
}

class _TicketCard extends StatelessWidget {
  final SupportTicket ticket;

  const _TicketCard({required this.ticket});

  // Formatea la fecha para mostrarla en formato legible
  String _formatDate(BuildContext context, String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return AppLocalizations.of(
        context,
      ).translate('helpCenter.contact.tickets.ticket.noDate');
    }

    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determinar el color y texto del estado
    Color statusColor;
    String statusText;
    Color badgeColor;

    switch (ticket.status?.toLowerCase() ?? 'created') {
      case 'active':
        statusColor = AppTheme.getInfoColor(context);
        statusText = AppLocalizations.of(
          context,
        ).translate('helpCenter.contact.tickets.ticket.status.active');
        badgeColor = AppTheme.getInfoColor(context).withValues(alpha: 0.1);
        break;
      case 'in progress':
        statusColor = AppTheme.getWarningColor(context);
        statusText = AppLocalizations.of(
          context,
        ).translate('helpCenter.contact.tickets.ticket.status.inProgress');
        badgeColor = AppTheme.getWarningColor(context).withValues(alpha: 0.1);
        break;
      default:
        statusColor = AppTheme.getSuccessColor(context);
        statusText = AppLocalizations.of(
          context,
        ).translate('helpCenter.contact.tickets.ticket.status.resolved');
        badgeColor = AppTheme.getSuccessColor(context).withValues(alpha: 0.1);
    }

    // Formatear la fecha para mostrarla
    String formattedDate = _formatDate(context, ticket.createdAt);

    return GestureDetector(
      onTap: () {
        // Navegar a la página de detalles al hacer tap
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => TicketDetailPage(ticket: ticket),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 0,
        color: AppTheme.getCardColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppTheme.getBorderColor(context)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Barra lateral de color según estado
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ),
              // Contenido principal
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ID y estado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '#${ticket.id ?? '000'}',
                            style: TextStyle(
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                              color: AppTheme.getSecondaryTextColor(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Título
                      Text(
                        ticket.type,
                        style: TextStyle(
                          fontSize: responsiveFontSizesScreen.bodyLarge(
                            context,
                          ),
                          fontWeight: FontWeight.bold,
                          color: AppTheme.getPrimaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Información adicional
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 16,
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            ticket.assignedTo != null &&
                                    ticket.assignedTo!.isNotEmpty
                                ? AppLocalizations.of(context)
                                    .translate(
                                      'helpCenter.contact.tickets.ticket.assignment.assigned',
                                    )
                                    .replaceAll('{name}', ticket.assignedTo!)
                                : AppLocalizations.of(context).translate(
                                    'helpCenter.contact.tickets.ticket.assignment.waiting',
                                  ),
                            style: TextStyle(
                              color: AppTheme.getSecondaryTextColor(context),
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Fecha
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: AppTheme.getSecondaryTextColor(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formattedDate,
                            style: TextStyle(
                              color: AppTheme.getSecondaryTextColor(context),
                              fontSize: responsiveFontSizesScreen.bodyMedium(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
