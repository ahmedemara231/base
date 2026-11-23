// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../base_crud/code/data/base_data_imports.dart' as _i241;
import '../../network/dio_service.dart' as _i37;
import '../../network/network_service.dart' as _i632;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i632.NetworkService>(() => _i37.DioService());
    gh.lazySingleton<_i241.BaseRemoteDataSource>(() =>
        _i241.BaseRemoteDataSourceImpl(dioService: gh<_i632.NetworkService>()));
    gh.lazySingleton<_i241.BaseWriteRepository>(() =>
        _i241.BaseWriteRepositoryImpl(
            baseRemoteDataSource: gh<_i241.BaseRemoteDataSource>()));
    gh.lazySingleton<_i241.BaseReadRepository>(() =>
        _i241.BaseReadRepositoryImpl(
            baseRemoteDataSource: gh<_i241.BaseRemoteDataSource>()));
    return this;
  }
}
