import '../models/customer_clicked_model.dart';

/// Fuente de datos remota para manejar los clicks de usuarios
abstract class CustomerClickedRemoteDataSource {
  Future<bool> registerCustomerClicked(CustomerClickedModel clicked);
}
