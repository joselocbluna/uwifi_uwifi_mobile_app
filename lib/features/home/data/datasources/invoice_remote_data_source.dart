import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/invoice_model.dart';

abstract class InvoiceRemoteDataSource {
  Future<Either<Failure, List<InvoiceModel>>> getInvoiceHistory(
    String customerId,
  );
}
