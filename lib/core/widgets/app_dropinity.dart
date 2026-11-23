import 'dart:async';
import 'package:dropinity/custom_drop_down/dropinity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'buttons/app_control_theme.dart';
import 'package:pagify/helpers/data_and_pagination_data.dart';
import 'package:pagify/helpers/errors.dart';
import 'package:pagify/pagify.dart';
import '../../config/language/locale_keys.g.dart';
import '../../config/res/config_imports.dart';
import '../extensions/padding_extension.dart';
import '../local_db/objectbox_cache_service.dart';
import '../error/exceptions.dart';
import '../error/failure.dart';
import 'read_error_notice.dart';
import 'pull_refresher.dart';
import 'toast_messages/toast_message.dart';
import 'app_text.dart';
import 'custom_loading.dart';
part 'dropinity_content.dart';
part 'dropinity_cache_flow.dart';
part 'app_dropinity_state.dart';

typedef AppDropinityLocal<Model> = AppDropinity<void, Model>;

enum DropinityType { local, api }

class AppDropinity<FullResponse, Model> extends StatefulWidget {
  final DropinityController? controller;
  final String? Function(Model?)? validator;
  final double? listHeight;
  final DropinityType type;
  final String hint;
  final String title;
  final Model? initialValue;
  final List<Model>? values;
  final FutureOr<void> Function(Model value) onChanged;
  final Future<FullResponse> Function(BuildContext context, int page)?
  asyncCall;
  final Future<FullResponse> Function(
    BuildContext context,
    int page,
    String search,
  )?
  asyncSearchCall;
  final String Function(Model element) getLabel;

  const AppDropinity({
    super.key,
    this.listHeight,
    this.controller,
    this.validator,
    this.initialValue,
    required this.hint,
    required this.title,
    required this.values,
    required this.getLabel,
    required this.onChanged,
  }) : asyncCall = null,
       asyncSearchCall = null,
       type = DropinityType.local,
       cacheEmptyList = true,
       cacheKey = null,

       cacheToJson = null,
       cacheFromJson = null;

  final String? cacheKey;
  final bool cacheEmptyList;

  final Map<String, dynamic> Function(Model item)? cacheToJson;
  final Model Function(Map<String, dynamic> json)? cacheFromJson;

  const AppDropinity.withApiRequest({
    super.key,
    this.listHeight,
    this.controller,
    this.validator,
    this.initialValue,
    required this.hint,
    required this.title,
    required this.asyncCall,
    required this.getLabel,
    required this.onChanged,
    this.cacheKey,
    this.cacheEmptyList = true,

    this.cacheToJson,
    this.cacheFromJson,
  }) : values = null,
       asyncSearchCall = null,
       type = DropinityType.api;

  const AppDropinity.withApiSearchRequest({
    super.key,
    this.listHeight,
    this.controller,
    this.validator,
    this.initialValue,
    required this.hint,
    required this.title,
    required this.asyncSearchCall,
    required this.getLabel,
    required this.onChanged,
  }) : values = null,
       asyncCall = null,
       type = DropinityType.api,
       cacheEmptyList = true,
       cacheKey = null,

       cacheToJson = null,
       cacheFromJson = null;

  @override
  State<AppDropinity<FullResponse, Model>> createState() =>
      _AppDropinityState<FullResponse, Model>();
}
