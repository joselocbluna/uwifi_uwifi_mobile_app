import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uwifiapp/core/utils/app_logger.dart';

import 'core/network/network_info.dart';
import 'core/providers/biometric_provider.dart';
import 'core/services/biometric_preferences_service.dart';
import 'core/services/secure_storage_service.dart';
import 'features/auth/data/datasources/auth_local_data_source.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/services/biometric_auth_service.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/login_user.dart';
import 'features/auth/domain/usecases/logout_user.dart';
import 'features/auth/domain/usecases/reset_password.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/reset_password_bloc.dart';
import 'features/customer/data/datasources/customer_local_data_source.dart';
// Customer Referrals imports
import 'features/customer/data/datasources/customer_referral_remote_data_source.dart';
// Customer Details imports
import 'features/customer/data/datasources/customer_remote_data_source.dart';
import 'features/customer/data/repositories/customer_referral_repository_impl.dart';
import 'features/customer/data/repositories/customer_repository_impl.dart';
import 'features/customer/domain/entities/customer_details.dart';
import 'features/customer/domain/repositories/customer_referral_repository.dart';
import 'features/customer/domain/repositories/customer_repository.dart';
import 'features/customer/domain/usecases/get_customer_details.dart';
import 'features/customer/domain/usecases/get_referral_log.dart';
import 'features/customer/domain/usecases/get_referral_summary.dart';
import 'features/customer/presentation/bloc/customer_details_bloc.dart';
import 'features/customer/presentation/bloc/customer_referral_bloc.dart';
// Billing feature imports
import 'features/home/data/datasources/billing_remote_data_source.dart';
import 'features/home/data/datasources/billing_remote_data_source_impl.dart';
// Connection feature imports
import 'features/home/data/datasources/customer_bundle_remote_data_source.dart';
import 'features/home/data/datasources/customer_bundle_remote_data_source_impl.dart';
import 'features/home/data/datasources/device_variable_remote_data_source.dart';
import 'features/home/data/datasources/gateway_info_remote_data_source.dart';
import 'features/home/data/datasources/gateway_info_remote_data_source_impl.dart';
import 'features/home/data/datasources/gateway_operations_remote_data_source.dart';
// Data Usage imports
import 'features/home/data/datasources/gateway_remote_data_source.dart';
// Service
import 'features/home/data/datasources/service_remote_data_source.dart';
import 'features/home/data/datasources/service_remote_data_source_impl.dart';
import 'features/home/data/datasources/traffic_remote_data_source.dart';
import 'features/home/data/datasources/traffic_remote_data_source_impl.dart';
// Transaction imports
import 'features/home/data/datasources/transaction_remote_data_source.dart';
import 'features/home/data/datasources/transaction_remote_data_source_impl.dart';
import 'features/home/data/repositories/billing_repository_impl.dart';
import 'features/home/data/repositories/customer_bundle_repository_impl.dart';
import 'features/home/data/repositories/device_variable_repository_impl.dart';
import 'features/home/data/repositories/gateway_info_repository_impl.dart';
import 'features/home/data/repositories/gateway_operations_repository_impl.dart';
import 'features/home/data/repositories/gateway_repository_impl.dart';
import 'features/home/data/repositories/service_repository_impl.dart';
import 'features/home/data/repositories/traffic_repository_impl.dart';
import 'features/home/data/repositories/transaction_repository_impl.dart';
import 'features/home/domain/repositories/billing_repository.dart';
import 'features/home/domain/repositories/customer_bundle_repository.dart';
import 'features/home/domain/repositories/device_variable_repository.dart';
import 'features/home/domain/repositories/gateway_info_repository.dart';
import 'features/home/domain/repositories/gateway_operations_repository.dart';
import 'features/home/domain/repositories/gateway_repository.dart';
import 'features/home/domain/repositories/service_repository.dart';
import 'features/home/domain/repositories/traffic_repository.dart';
import 'features/home/domain/repositories/transaction_repository.dart';
import 'features/home/domain/usecases/create_manual_billing.dart';
import 'features/home/domain/usecases/get_current_billing_period.dart';
import 'features/home/domain/usecases/get_customer_active_services.dart';
import 'features/home/domain/usecases/get_customer_balance.dart';
import 'features/home/domain/usecases/get_customer_bundle.dart';
import 'features/home/domain/usecases/get_data_usage.dart';
import 'features/home/domain/usecases/get_data_usage_with_fallback.dart';
import 'features/home/domain/usecases/get_gateway_info.dart';
import 'features/home/domain/usecases/get_traffic_information.dart';
import 'features/home/domain/usecases/get_traffic_information_with_fallback.dart';
import 'features/home/domain/usecases/get_transaction_history.dart';
import 'features/home/domain/usecases/reactivate_expired_customer.dart';
import 'features/home/domain/usecases/reboot_gateway.dart';
import 'features/home/domain/usecases/restart_gateway.dart';
import 'features/home/domain/usecases/update_automatic_charge.dart';
import 'features/home/domain/usecases/update_wifi_network_name.dart';
import 'features/home/domain/usecases/update_wifi_password.dart';
import 'features/home/presentation/bloc/billing_bloc.dart';
import 'features/home/presentation/bloc/connection_bloc.dart';
import 'features/home/presentation/bloc/data_usage_bloc.dart';
import 'features/home/presentation/bloc/service_bloc.dart';
import 'features/home/presentation/bloc/traffic_bloc.dart';
import 'features/home/presentation/bloc/transaction_bloc.dart';
// Invite feature imports
import 'features/invite/data/datasources/invite_local_data_source.dart';
import 'features/invite/data/datasources/invite_local_data_source_impl.dart';
import 'features/invite/data/datasources/invite_remote_data_source.dart';
import 'features/invite/data/datasources/invite_remote_data_source_impl.dart';
import 'features/invite/data/repositories/invite_repository_impl.dart';
import 'features/invite/domain/repositories/invite_repository.dart';
import 'features/invite/domain/usecases/generate_qr_code.dart';
import 'features/invite/domain/usecases/get_user_referral.dart';
import 'features/invite/domain/usecases/share_referral_link.dart';
import 'features/invite/presentation/bloc/invite_bloc.dart';
// Notifications feature imports
import 'features/notifications/data/datasources/notification_remote_data_source.dart';
import 'features/notifications/data/datasources/notification_remote_data_source_impl.dart';
import 'features/notifications/data/repositories/notification_repository_impl.dart';
import 'features/notifications/domain/repositories/notification_repository.dart';
import 'features/notifications/domain/usecases/delete_notification.dart';
import 'features/notifications/domain/usecases/get_notifications.dart';
import 'features/notifications/domain/usecases/get_unread_count.dart';
import 'features/notifications/domain/usecases/mark_all_as_read.dart';
import 'features/notifications/domain/usecases/mark_notification_as_read.dart';
import 'features/notifications/domain/usecases/subscribe_to_notifications.dart';
import 'features/notifications/presentation/bloc/notification_bloc.dart';
// Affiliate feature imports
import 'features/profile/data/datasources/affiliate_remote_data_source.dart';
import 'features/profile/data/datasources/affiliate_remote_data_source_impl.dart';
// Wallet feature imports
import 'features/profile/data/datasources/payment_remote_data_source.dart';
import 'features/profile/data/datasources/payment_remote_data_source_impl.dart';
import 'features/profile/data/datasources/wallet_remote_data_source.dart';
import 'features/profile/data/datasources/wallet_remote_data_source_impl.dart';
import 'features/profile/data/repositories/affiliate_repository_impl.dart';
import 'features/profile/data/repositories/payment_repository_impl.dart';
import 'features/profile/data/repositories/wallet_repository_impl.dart';
// Chatbot feature imports
import 'features/profile/di/chatbot_injection.dart';
import 'features/profile/domain/repositories/affiliate_repository.dart';
import 'features/profile/domain/repositories/payment_repository.dart';
import 'features/profile/domain/repositories/wallet_repository.dart';
import 'features/profile/domain/usecases/delete_credit_card.dart';
import 'features/profile/domain/usecases/get_affiliated_users.dart';
import 'features/profile/domain/usecases/get_credit_cards.dart';
import 'features/profile/domain/usecases/get_customer_points.dart';
import 'features/profile/domain/usecases/register_new_credit_card.dart';
import 'features/profile/domain/usecases/send_affiliate_invitation.dart';
import 'features/profile/domain/usecases/set_default_card.dart';
import 'features/profile/presentation/bloc/affiliate_bloc.dart';
import 'features/profile/presentation/bloc/payment_bloc.dart';
import 'features/profile/presentation/bloc/wallet_bloc.dart';
import 'features/support/data/datasources/support_remote_data_source.dart';
import 'features/support/data/datasources/support_ticket_remote_data_source.dart';
import 'features/support/data/datasources/support_ticket_remote_data_source_impl.dart';
// Support feature imports
import 'features/support/data/datasources/ticket_category_remote_data_source.dart';
import 'features/support/data/repositories/support_repository_impl.dart';
import 'features/support/data/repositories/support_ticket_repository_impl.dart';
import 'features/support/data/repositories/ticket_category_repository_impl.dart';
import 'features/support/domain/repositories/support_repository.dart';
import 'features/support/domain/repositories/support_ticket_repository.dart';
import 'features/support/domain/repositories/ticket_category_repository.dart';
import 'features/support/domain/usecases/create_support_ticket.dart';
import 'features/support/domain/usecases/get_customer_tickets.dart';
import 'features/support/domain/usecases/get_ticket_categories.dart';
import 'features/support/domain/usecases/upload_ticket_files.dart';
import 'features/support/presentation/bloc/support_ticket_bloc.dart';
import 'features/support/presentation/bloc/ticket_category_bloc.dart';
import 'features/support/presentation/bloc/tickets_list_bloc.dart';
import 'features/videos/data/datasources/genres_remote_data_source.dart';
import 'features/videos/data/datasources/genres_remote_data_source_impl.dart';
import 'features/videos/data/datasources/video_likes_remote_data_source.dart';
import 'features/videos/data/datasources/video_likes_remote_data_source_impl.dart';
import 'features/videos/data/datasources/videos_local_data_source.dart';
import 'features/videos/data/datasources/videos_local_data_source_impl.dart';
import 'features/videos/data/datasources/videos_remote_data_source.dart';
import 'features/videos/data/datasources/videos_remote_data_source_impl.dart';
import 'features/videos/data/repositories/genres_repository_impl.dart';
import 'features/videos/data/repositories/video_likes_repository_impl.dart';
import 'features/videos/data/repositories/videos_repository_impl.dart';
import 'features/videos/di/media_visualization_injection.dart';
import 'features/videos/domain/repositories/genres_repository.dart';
import 'features/videos/domain/repositories/video_likes_repository.dart';
import 'features/videos/domain/repositories/videos_repository.dart';
import 'features/videos/domain/usecases/get_ads.dart';
import 'features/videos/domain/usecases/get_ads_with_params.dart';
import 'features/videos/domain/usecases/get_genres.dart';
import 'features/videos/domain/usecases/get_genres_with_videos.dart';
import 'features/videos/domain/usecases/get_random_videos.dart';
import 'features/videos/domain/usecases/get_video.dart';
import 'features/videos/domain/usecases/get_videos.dart';
import 'features/videos/domain/usecases/get_videos_by_genre.dart';
import 'features/videos/domain/usecases/get_videos_paginated.dart';
import 'features/videos/domain/usecases/has_user_liked_video.dart';
import 'features/videos/domain/usecases/like_video.dart';
import 'features/videos/domain/usecases/like_video_with_customer.dart';
import 'features/videos/domain/usecases/mark_video_as_viewed.dart';
import 'features/videos/domain/usecases/unlike_video.dart';
import 'features/videos/domain/usecases/unlike_video_with_customer.dart';
import 'features/videos/presentation/bloc/genres_bloc.dart';
import 'features/videos/presentation/bloc/video_explorer_bloc.dart';
import 'features/videos/presentation/bloc/video_likes_bloc.dart';
import 'features/videos/presentation/bloc/videos_bloc.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  //! Features - Videos
  // Video Explorer Bloc
  getIt.registerFactory(
    () => VideoExplorerBloc(
      getAdsUseCase: getIt(),
      getAdsWithParamsUseCase: getIt(),
      getGenresWithVideosUseCase: getIt(),
      videoSearchService: getIt(),
    ),
  );

  // Videos Bloc
  getIt.registerFactory(
    () => VideosBloc(
      getVideos: getIt(),
      getVideosPaginated: getIt(),
      getRandomVideos: getIt(),
      getVideosByGenre: getIt(),
      getVideo: getIt(),
      markVideoAsViewed: getIt(),
      likeVideo: getIt(),
      unlikeVideo: getIt(),
    ),
  );

  // Video Likes Bloc
  getIt.registerFactory(
    () => VideoLikesBloc(
      likeVideo: getIt(),
      unlikeVideo: getIt(),
      hasUserLikedVideo: getIt(),
    ),
  );

  //! Features - Support
  // Bloc
  getIt.registerFactory(() => TicketCategoryBloc(getTicketCategories: getIt()));
  getIt.registerFactory(() => TicketsListBloc(getCustomerTickets: getIt()));
  getIt.registerLazySingleton(() => GetTicketCategories(getIt()));
  getIt.registerLazySingleton(() => GetCustomerTickets(getIt()));
  getIt.registerLazySingleton<TicketCategoryRepository>(
    () => TicketCategoryRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton<TicketCategoryRemoteDataSource>(
    () => TicketCategoryRemoteDataSourceImpl(supabaseClient: getIt()),
  );
  getIt.registerFactory(
    () => SupportTicketBloc(
      uploadTicketFiles: getIt(),
      createSupportTicket: getIt(),
    ),
  );
  getIt.registerLazySingleton(() => UploadTicketFiles(getIt()));
  getIt.registerLazySingleton(() => CreateSupportTicket(getIt()));
  getIt.registerLazySingleton<SupportTicketRepository>(
    () => SupportTicketRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton<SupportRepository>(
    () =>
        SupportRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );
  getIt.registerLazySingleton<SupportTicketRemoteDataSource>(
    () => SupportTicketRemoteDataSourceImpl(supabaseClient: getIt()),
  );
  getIt.registerLazySingleton<SupportRemoteDataSource>(
    () => SupportRemoteDataSourceImpl(
      client: getIt(),
      supabaseClient: getIt<SupabaseClient>(),
    ),
  );
  getIt.registerLazySingleton(() => GenresBloc(getGenres: getIt()));

  // VideoExplorerBloc ya está registrado al inicio del método init()

  // Use cases
  getIt.registerLazySingleton(() => GetVideos(getIt()));
  getIt.registerLazySingleton(() => GetVideosByGenre(getIt()));
  getIt.registerLazySingleton(() => GetVideo(getIt()));
  getIt.registerLazySingleton(() => GetVideosPaginated(getIt()));
  getIt.registerLazySingleton(() => GetRandomVideos(getIt()));
  getIt.registerLazySingleton(() => MarkVideoAsViewed(getIt()));
  getIt.registerLazySingleton(() => LikeVideo(getIt()));
  getIt.registerLazySingleton(() => UnlikeVideo(getIt()));

  // Video Likes Use Cases (nueva implementación con customerId)
  getIt.registerLazySingleton(() => LikeVideoWithCustomer(getIt()));
  getIt.registerLazySingleton(() => UnlikeVideoWithCustomer(getIt()));
  getIt.registerLazySingleton(() => HasUserLikedVideo(getIt()));
  getIt.registerLazySingleton(() => GetGenres(getIt()));

  // ✅ NEW: Use cases for the refactored exploration system
  getIt.registerLazySingleton(() => GetAds(getIt()));
  getIt.registerLazySingleton(() => GetAdsWithParams(getIt()));
  getIt.registerLazySingleton(() => GetGenresWithVideos(getIt()));

  // Repository
  getIt.registerLazySingleton<VideosRepository>(
    () => VideosRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Video Likes Repository
  getIt.registerLazySingleton<VideoLikesRepository>(
    () => VideoLikesRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  getIt.registerLazySingleton<GenresRepository>(
    () => GenresRepositoryImpl(
      remoteDataSource: getIt(),
      videosRemoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<VideosRemoteDataSource>(
    () => VideosRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<VideosLocalDataSource>(
    () => VideosLocalDataSourceImpl(sharedPreferences: getIt()),
  );

  // Video Likes Data Sources
  getIt.registerLazySingleton<VideoLikesRemoteDataSource>(
    () => VideoLikesRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<GenresRemoteDataSource>(
    () => GenresRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  //! Features - Auth
  // Services
  getIt.registerLazySingleton<BiometricAuthService>(
    () => BiometricAuthService(
      localAuth: getIt<LocalAuthentication>(),
      preferencesService: getIt<BiometricPreferencesService>(),
      biometricProvider: getIt<BiometricProvider>(),
    ),
  );

  // Auth BLoCs
  getIt.registerFactory(
    () => AuthBloc(
      loginUser: getIt(),
      logoutUser: getIt(),
      getCurrentUser: getIt(),
      biometricAuthService: getIt(),
      authRepository: getIt(),
    ),
  );

  getIt.registerFactory(() => ResetPasswordBloc(resetPassword: getIt()));

  //! Features - Invite
  // Bloc
  getIt.registerLazySingleton(
    () => InviteBloc(
      getUserReferral: getIt(),
      shareReferralLink: getIt(),
      generateQRCode: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetUserReferral(getIt()));
  getIt.registerLazySingleton(() => ShareReferralLink(getIt()));
  getIt.registerLazySingleton(() => GenerateQRCode(getIt()));

  // Repository
  getIt.registerLazySingleton<InviteRepository>(
    () => InviteRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerFactory<InviteRemoteDataSource>(() {
    // Intentar obtener el estado actual del CustomerDetailsBloc
    CustomerDetails? customerDetails;
    try {
      final customerDetailsBloc = getIt<CustomerDetailsBloc>();
      final state = customerDetailsBloc.state;
      if (state is CustomerDetailsLoaded) {
        customerDetails = state.customerDetails;
      }
    } catch (e) {
      // Si el bloc no está disponible o hay algún error, continuamos sin customerDetails
      AppLogger.navError('Error al obtener customerDetails: $e');
    }

    return InviteRemoteDataSourceImpl(
      supabaseClient: getIt(),
      customerDetails: customerDetails,
    );
  });

  getIt.registerLazySingleton<InviteLocalDataSource>(
    () => InviteLocalDataSourceImpl(),
  );

  //! Features - Billing
  // Bloc
  getIt.registerFactory(
    () => BillingBloc(
      getCurrentBillingPeriod: getIt(),
      getCustomerBalance: getIt(),
      updateAutomaticCharge: getIt(),
      // processPaymentNewCard: getIt(), // Solo onboarding web
      chargeExistingCard: getIt(),
      reactivateExpiredCustomer: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetCurrentBillingPeriod(getIt()));
  getIt.registerLazySingleton(() => GetCustomerBalance(getIt()));
  getIt.registerLazySingleton(() => UpdateAutomaticCharge(getIt()));
  // getIt.registerLazySingleton(() => ProcessPaymentNewCard(getIt())); // Solo onboarding web
  getIt.registerLazySingleton(() => ChargeExistingCard(getIt()));
  getIt.registerLazySingleton(() => ReactivateExpiredCustomer(getIt()));

  // Repository
  getIt.registerLazySingleton<BillingRepository>(
    () =>
        BillingRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<BillingRemoteDataSource>(
    () => BillingRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  //! Features - Wallet
  // Wallet
  getIt.registerFactory(
    () => WalletBloc(getAffiliatedUsers: getIt(), getCustomerPoints: getIt()),
  );

  // Payment
  getIt.registerFactory(
    () => PaymentBloc(
      getCreditCards: getIt(),
      setDefaultCard: getIt(),
      deleteCreditCard: getIt(),
      registerNewCreditCard: getIt(),
    ),
  );

  // Transaction
  getIt.registerFactory(() => TransactionBloc(getTransactionHistory: getIt()));

  // Use cases
  getIt.registerLazySingleton(() => GetAffiliatedUsers(getIt()));
  getIt.registerLazySingleton(() => GetCreditCards(getIt()));
  getIt.registerLazySingleton(() => SetDefaultCard(getIt()));
  getIt.registerLazySingleton(() => DeleteCreditCard(getIt()));
  getIt.registerLazySingleton(() => RegisterNewCreditCard(getIt()));
  getIt.registerLazySingleton(() => GetTransactionHistory(getIt()));
  getIt.registerLazySingleton(() => GetCustomerPoints(getIt()));

  // Repository
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  getIt.registerLazySingleton<PaymentRepository>(
    () =>
        PaymentRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  getIt.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<WalletRemoteDataSource>(
    () => WalletRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<TransactionRemoteDataSource>(
    () => TransactionRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(supabaseClient: getIt(), client: getIt()),
  );

  //! Features - Data Usage
  // Blocs
  getIt.registerFactory(
    () =>
        DataUsageBloc(getDataUsage: getIt(), getDataUsageWithFallback: getIt()),
  );

  getIt.registerFactory(
    () => TrafficBloc(
      getTrafficInformation: getIt(),
      getTrafficInformationWithFallback: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetDataUsage(getIt()));
  getIt.registerLazySingleton(() => GetDataUsageWithFallback(getIt()));
  getIt.registerLazySingleton(() => GetTrafficInformation(getIt()));
  getIt.registerLazySingleton(() => GetTrafficInformationWithFallback(getIt()));

  // Repositories
  getIt.registerLazySingleton<GatewayRepository>(
    () =>
        GatewayRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  getIt.registerLazySingleton<TrafficRepository>(
    () =>
        TrafficRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<GatewayRemoteDataSource>(
    () => GatewayRemoteDataSourceImpl(
      client: getIt(),
      supabaseClient:
          getIt<SupabaseClient>(), // Cliente principal (public schema)
    ),
  );

  getIt.registerLazySingleton<TrafficRemoteDataSource>(
    () => TrafficRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  //! Features - Service
  // Bloc
  getIt.registerFactory(() => ServiceBloc(getCustomerActiveServices: getIt()));

  // Use cases
  getIt.registerLazySingleton(() => GetCustomerActiveServices(getIt()));

  //! Features - Customer Details
  // Bloc
  getIt.registerFactory(() => CustomerDetailsBloc(getCustomerDetails: getIt()));

  // Use cases
  getIt.registerLazySingleton(() => GetCustomerDetails(getIt()));

  // Repository
  getIt.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<CustomerRemoteDataSource>(
    () => CustomerRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<CustomerLocalDataSource>(
    () => CustomerLocalDataSourceImpl(sharedPreferences: getIt()),
  );

  //! Features - Customer Referrals
  // Bloc
  getIt.registerFactory(
    () => CustomerReferralBloc(
      getReferralSummary: getIt(),
      getReferralLog: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetReferralSummary(getIt()));
  getIt.registerLazySingleton(() => GetReferralLog(getIt()));

  // Repository
  getIt.registerLazySingleton<CustomerReferralRepository>(
    () => CustomerReferralRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<CustomerReferralRemoteDataSource>(
    () => CustomerReferralRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  //! Features - Connection
  // Bloc
  getIt.registerFactory(
    () => ConnectionBloc(
      getCustomerBundle: getIt(),
      getGatewayInfo: getIt(),
      updateWifiNetworkName: getIt(),
      updateWifiPassword: getIt(),
      rebootGateway: getIt(),
      restartGateway: getIt(),
      secureStorage: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetCustomerBundle(getIt()));
  getIt.registerLazySingleton(() => GetGatewayInfo(getIt()));
  getIt.registerLazySingleton(() => UpdateWifiNetworkName(getIt()));
  getIt.registerLazySingleton(() => UpdateWifiPassword(getIt(), getIt()));
  getIt.registerLazySingleton(() => RebootGateway(getIt()));
  getIt.registerLazySingleton(() => RestartGateway(getIt()));

  // Repository
  getIt.registerLazySingleton<CustomerBundleRepository>(
    () => CustomerBundleRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  getIt.registerLazySingleton<GatewayInfoRepository>(
    () => GatewayInfoRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<CustomerBundleRemoteDataSource>(
    () => CustomerBundleRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<GatewayInfoRemoteDataSource>(
    () => GatewayInfoRemoteDataSourceImpl(client: getIt()),
  );

  getIt.registerLazySingleton<DeviceVariableRemoteDataSource>(
    () => DeviceVariableRemoteDataSourceImpl(client: getIt()),
  );

  getIt.registerLazySingleton<DeviceVariableRepository>(
    () => DeviceVariableRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  getIt.registerLazySingleton<GatewayOperationsRepository>(
    () => GatewayOperationsRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  getIt.registerLazySingleton<GatewayOperationsRemoteDataSource>(
    () => GatewayOperationsRemoteDataSourceImpl(client: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<ServiceRepository>(
    () =>
        ServiceRepositoryImpl(remoteDataSource: getIt(), networkInfo: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<ServiceRemoteDataSource>(
    () => ServiceRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  // Auth Use Cases
  getIt.registerLazySingleton(() => LoginUser(getIt()));
  getIt.registerLazySingleton(() => LogoutUser(getIt()));
  getIt.registerLazySingleton(() => GetCurrentUser(getIt()));
  getIt.registerLazySingleton(() => ResetPassword(getIt()));

  // El servicio de autenticación biométrica ya está registrado arriba

  // Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sharedPreferences: getIt()),
  );

  //! Features - Affiliate
  // Bloc
  getIt.registerFactory(() => AffiliateBloc(sendAffiliateInvitation: getIt()));

  // Use cases
  getIt.registerLazySingleton(() => SendAffiliateInvitation(getIt()));

  // Repository
  getIt.registerLazySingleton<AffiliateRepository>(
    () => AffiliateRepositoryImpl(
      remoteDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );

  // Data sources
  getIt.registerLazySingleton<AffiliateRemoteDataSource>(
    () => AffiliateRemoteDataSourceImpl(client: getIt()),
  );

  //! Core
  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectionChecker: getIt()),
  );
  getIt.registerLazySingleton(() => SecureStorageService());

  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton(() => sharedPreferences);

  getIt.registerLazySingleton(() => InternetConnectionChecker.createInstance());

  getIt.registerLazySingleton(() => LocalAuthentication());

  // Registrar servicios de biometría
  getIt.registerLazySingleton(
    () => BiometricPreferencesService(preferences: getIt<SharedPreferences>()),
  );
  getIt.registerFactory(
    () => BiometricProvider(preferences: getIt<SharedPreferences>()),
  );

  // Register http.Client for HTTP calls
  getIt.registerLazySingleton(() => http.Client());

  // Registrar dependencias de visualización de medios
  registerMediaVisualizationDependencies(getIt);

  // Registrar dependencias del chatbot
  registerChatbotDependencies(getIt);

  //! Features - Notifications
  // Bloc
  getIt.registerFactory(
    () => NotificationBloc(
      getNotifications: getIt(),
      getUnreadCount: getIt(),
      markNotificationAsRead: getIt(),
      markAllAsRead: getIt(),
      deleteNotification: getIt(),
      subscribeToNotifications: getIt(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton(() => GetNotifications(getIt()));
  getIt.registerLazySingleton(() => GetUnreadCount(getIt()));
  getIt.registerLazySingleton(() => MarkNotificationAsRead(getIt()));
  getIt.registerLazySingleton(() => MarkAllAsRead(getIt()));
  getIt.registerLazySingleton(() => DeleteNotification(getIt()));
  getIt.registerLazySingleton(() => SubscribeToNotifications(getIt()));

  // Repository
  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDataSource: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  // Supabase client will be registered after initialization
}

void registerSupabaseClient(SupabaseClient client) {
  getIt.registerLazySingleton(() => client);
}

void registerMediaLibraryClient(SupabaseClient client) {
  getIt.registerLazySingleton(() => client, instanceName: 'mediaLibraryClient');
}

void registerTransactionsClient(SupabaseClient client) {
  getIt.registerLazySingleton(() => client, instanceName: 'transactionsClient');
}
