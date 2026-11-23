import 'dart:async';
import 'package:flutter/material.dart';
import '../../config/res/config_imports.dart';
import '../extensions/padding_extension.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../config/language/locale_keys.g.dart';
import 'buttons/app_loading_button.dart';

part 'radio_selection_item.dart';

enum OptionsRanking { vertical, horizontal }

// T is the dataType
class RadioSelectionWidget<T> extends StatefulWidget {
  final OptionsRanking ranking;
  final List<T> values;
  final List<Widget> titles;
  final String title;
  final TextStyle? titleTextStyle;
  final Alignment titleAlignment;
  final FutureOr<void> Function(BuildContext context, T val) onSubmit;
  final Color? btnColor;
  final String? btnTitle;
  final double? btnHeight;
  final T? initialValue;
  final bool showSubmitButton;
  final Color selectedBackgroundColor;
  final Color unSelectedBackgroundColor;

  const RadioSelectionWidget({
    super.key,
    required this.title,
    required this.onSubmit,
    required this.values,
    required this.titles,
    this.titleTextStyle,
    this.selectedBackgroundColor = AppColors.primary,
    this.unSelectedBackgroundColor = Colors.white,
    this.titleAlignment = Alignment.center,
    this.showSubmitButton = false,
    this.ranking = OptionsRanking.vertical,
    this.btnColor,
    this.btnTitle,
    this.btnHeight,
    this.initialValue,
  }) : assert(values.length == titles.length);

  @override
  State<RadioSelectionWidget<T>> createState() =>
      _RadioSelectionWidgetState<T>();
}

class _RadioSelectionWidgetState<T> extends State<RadioSelectionWidget<T>> {
  T? groupValue;
  int _currentIndex = -1;

  void _changeValue({required int index}) {
    setState(() {
      _currentIndex = index;
      groupValue = widget.values[index];
    });

    if (!widget.showSubmitButton) {
      widget.onSubmit.call(context, widget.values[index]);
    }
  }

  @override
  void initState() {
    groupValue = widget.initialValue;
    _currentIndex = widget.values.indexWhere((value) => value == groupValue);
    super.initState();
  }

  List<Widget> get _children => List.generate(
    widget.values.length,
    (index) => index != widget.values.length - 1
        ? _RadioItem<T>(
            title: widget.titles[index],
            value: widget.values[index],
            isSelected: _currentIndex == index,
            selectedBackgroundColor: widget.selectedBackgroundColor,
            unSelectedBackgroundColor: widget.unSelectedBackgroundColor,
            onChanged: (newVal) => _changeValue(index: index),
          )
        : Column(
            spacing: 10.h,
            children: [
              _RadioItem<T>(
                isSelected: _currentIndex == index,
                selectedBackgroundColor: widget.selectedBackgroundColor,
                unSelectedBackgroundColor: widget.unSelectedBackgroundColor,
                title: widget.titles[index],
                value: widget.values[index],
                onChanged: (newVal) => _changeValue(index: index),
              ),
              if (widget.showSubmitButton)
                AppLoadingButton(
                  title: widget.btnTitle ?? LocaleKeys.confirm,
                  asyncCall: (context) async => groupValue == null
                      ? null
                      : await widget.onSubmit(context, groupValue as T),
                  height: widget.btnHeight ?? 40.h,
                  buttonColor: groupValue == null
                      ? Colors.grey[300]
                      : widget.btnColor ??
                            context.appColor(AppColors.primary, surface: true),
                ),
            ],
          ),
  );

  @override
  Widget build(BuildContext context) {
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: (value) {
        final index = widget.values.indexWhere(
          (candidate) => candidate == value,
        );
        if (index >= 0) _changeValue(index: index);
      },
      child: IntrinsicHeight(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
          ),
          child: Column(
            spacing: 16.h,
            children: [
              Align(
                alignment: widget.titleAlignment,
                child: Text(widget.title, style: widget.titleTextStyle),
              ),
              if (widget.ranking == OptionsRanking.vertical)
                Column(spacing: 10.h, children: _children)
              else
                Wrap(spacing: 10.w, runSpacing: 10.h, children: _children),
            ],
          ).paddingAll(12.r),
        ),
      ),
    );
  }
}
