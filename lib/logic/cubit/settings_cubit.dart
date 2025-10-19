import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsCubit extends Cubit<Map<String, dynamic>> {
  SettingsCubit() : super({'language': 'en'});

  void updateLanguage(String language) {
    emit({...state, 'language': language});
  }
}