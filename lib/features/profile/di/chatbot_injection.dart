import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../data/datasources/chatbot_remote_data_source.dart';
import '../data/datasources/chatbot_remote_data_source_impl.dart';
import '../data/repositories/chatbot_repository_impl.dart';
import '../domain/repositories/chatbot_repository.dart';
import '../presentation/bloc/chatbot_bloc.dart';

/// Registra las dependencias del chatbot en el contenedor de inyección de dependencias
void registerChatbotDependencies(GetIt getIt) {
  // Bloc
  getIt.registerFactory(
    () => ChatbotBloc(repository: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<ChatbotRepository>(
    () => ChatbotRepositoryImpl(remoteDataSource: getIt()),
  );

  // Data sources
  getIt.registerLazySingleton<ChatbotRemoteDataSource>(
    () => ChatbotRemoteDataSourceImpl(dio: getIt<Dio>()),
  );

  // Si Dio no está registrado, registrarlo
  if (!getIt.isRegistered<Dio>()) {
    getIt.registerLazySingleton(() => Dio());
  }
}
