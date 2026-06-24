/// Barrel export for the entire Fuoco data layer.
///
/// Import this single file to access all models, services, and network
/// utilities in one shot:
/// ```dart
/// import 'package:fuoco/data/data.dart';
/// ```

export 'local_storage/local_storage.dart';
export 'network/api_endpoints.dart';
export 'network/api_exception.dart';
export 'network/network_service.dart';
export 'network/auth_interceptor.dart';
export 'network/error_interceptor.dart';
export 'network/logging_interceptor.dart';

// Models
export 'models/user_model.dart';
export 'models/branch_model.dart';
export 'models/food_item_model.dart';
export 'models/address_model.dart';
export 'models/order_model.dart';

// Services
export 'services/auth_service.dart';
export 'services/food_service.dart';
export 'services/address_service.dart';
export 'services/order_service.dart';
