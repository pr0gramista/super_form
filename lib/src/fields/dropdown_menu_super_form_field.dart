import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../super_form.dart';

/// Material 3 [DropdownMenu] that extends [SuperFormField]
///
/// This widget's state automatically registers field
/// for [name] so there is no need for manual registration.
///
/// Specify [rules] to add validation for this field. Errors will be displayed
/// automatically as [DropdownMenu.errorText]. Overriding this property will
/// hide errors from validation.
///
/// If [enabled] is set to false, the field will be displayed as disabled.
/// If null, the [SuperForm]'s enabled state is used.
///
/// Most fields are kept the same as in [DropdownMenu] so see there for documentation
/// of specific properties.
///
/// ```dart
/// DropdownMenuSuperFormField<String>(
///   name: "employment_status",
///   label: const Text("Employment status"),
///   dropdownMenuEntries: const [
///     DropdownMenuEntry(value: "employed", label: "Employed"),
///     DropdownMenuEntry(value: "self-employed", label: "Self-employed"),
///     DropdownMenuEntry(value: "student", label: "Student"),
///     DropdownMenuEntry(value: "unemployed", label: "Unemployed"),
///     DropdownMenuEntry(value: "retired", label: "Retired"),
///   ],
///   rules: [RequiredRule("Cannot be empty")],
/// )
/// ```
///
/// See also:
///
///  * [DropdownMenu], which is non-connected version of this widget
///  * [DropdownSuperFormField], which uses [DropdownButton] instead
class DropdownMenuSuperFormField<T> extends SuperFormField {
  DropdownMenuSuperFormField({
    super.key,
    required super.name,
    List<SuperFormFieldRule>? rules,
    required List<DropdownMenuEntry<T>> dropdownMenuEntries,
    double? width,
    double? menuHeight,
    Widget? leadingIcon,
    Widget? trailingIcon,
    bool showTrailingIcon = true,
    FocusNode? trailingIconFocusNode,
    Widget? label,
    String? hintText,
    String? helperText,
    String? errorText,
    Widget? selectedTrailingIcon,
    bool enableFilter = false,
    bool enableSearch = true,
    TextInputType? keyboardType,
    TextStyle? textStyle,
    TextAlign textAlign = TextAlign.start,
    Object? inputDecorationTheme,
    DropdownMenuDecorationBuilder? decorationBuilder,
    MenuStyle? menuStyle,
    TextEditingController? controller,
    super.focusNode,
    bool? requestFocusOnTap,
    bool selectOnly = false,
    EdgeInsetsGeometry? expandedInsets,
    FilterCallback<T>? filterCallback,
    SearchCallback<T>? searchCallback,
    Offset? alignmentOffset,
    List<TextInputFormatter>? inputFormatters,
    DropdownMenuCloseBehavior closeBehavior = DropdownMenuCloseBehavior.all,
    int? maxLines = 1,
    TextInputAction? textInputAction,
    double? cursorHeight,
    MenuController? menuController,
    EdgeInsets scrollPadding = const EdgeInsets.all(20.0),
    ValueChanged<T?>? onChanged,
    bool? enabled,
  }) : super(
         rules: rules ?? const [],
         builder: (context, fieldState, formState) {
           final fieldData = formState.data[name];

           String? effectiveErrorText = errorText;
           if (effectiveErrorText == null &&
               fieldData != null &&
               fieldData.errors.isNotEmpty) {
             effectiveErrorText = fieldData.errors.first.message;
           }

           final effectiveEnabled = enabled ?? formState.enabled;

           return DropdownMenu<T>(
             enabled: effectiveEnabled,
             width: width,
             menuHeight: menuHeight,
             leadingIcon: leadingIcon,
             trailingIcon: trailingIcon,
             showTrailingIcon: showTrailingIcon,
             trailingIconFocusNode: trailingIconFocusNode,
             label: label,
             hintText: hintText,
             helperText: helperText,
             errorText: effectiveErrorText,
             selectedTrailingIcon: selectedTrailingIcon,
             enableFilter: enableFilter,
             enableSearch: enableSearch,
             keyboardType: keyboardType,
             textStyle: textStyle,
             textAlign: textAlign,
             inputDecorationTheme: inputDecorationTheme,
             decorationBuilder: decorationBuilder,
             menuStyle: menuStyle,
             controller: controller,
             initialSelection: fieldData?.value as T?,
             onSelected: (newValue) {
               if (fieldData == null) return;

               SuperFormFieldData newData = fieldData.copyWithValue(
                 value: newValue,
                 touched: true,
               );

               if (formState.validationMode == ValidationMode.onChange ||
                   newData.submitted) {
                 newData = newData.validate(rules ?? []);
               }

               formState.updateFieldData(newData);

               if (onChanged != null) onChanged(newValue);
             },
             focusNode: fieldState.focusNode,
             requestFocusOnTap: requestFocusOnTap,
             selectOnly: selectOnly,
             expandedInsets: expandedInsets,
             filterCallback: filterCallback,
             searchCallback: searchCallback,
             alignmentOffset: alignmentOffset,
             dropdownMenuEntries: dropdownMenuEntries,
             inputFormatters: inputFormatters,
             closeBehavior: closeBehavior,
             maxLines: maxLines,
             textInputAction: textInputAction,
             cursorHeight: cursorHeight,
             menuController: menuController,
             scrollPadding: scrollPadding,
           );
         },
       );
}
