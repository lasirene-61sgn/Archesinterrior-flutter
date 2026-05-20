import 'package:flutter/material.dart';
import 'package:Archies_user/common/models/language_model.dart';
import 'package:Archies_user/utill/app_constants.dart';

class LanguageRepo {
  List<LanguageModel> getAllLanguages({BuildContext? context}) {
    return AppConstants.languages;
  }
}
