import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../error/failure.dart';
import '../../../extensions/error_handler_extension.dart';
import '../../../local_db/cached_read.dart';
import '../../../network/network_request.dart';
import '../../../network/network_service.dart';
import 'models/model_imports.dart';
import 'models/base_model.dart';

import 'repositories/base_read_repository.dart';
import 'repositories/base_write_repository.dart';
export 'repositories/base_read_repository.dart';
export 'repositories/base_write_repository.dart';
part 'datasources/base_remote_data_source.dart';
part 'repositories/base_read_repository_impl.dart';
part 'repositories/base_write_repository_impl.dart';
