import '../base_crud/code/data/models/base_model.dart';
import 'network_request.dart';

abstract interface class NetworkService {
  void setToken(String token);
  void removeToken();
  void changeLocale({String? locale});

  Future<BaseModel<T>> callApi<T>(
    NetworkRequest request, {
    T Function(dynamic json)? mapper,
  });
}
