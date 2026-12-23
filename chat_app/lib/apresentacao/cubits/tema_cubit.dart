import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TemaCubit extends Cubit<ThemeMode> {
  TemaCubit() : super(ThemeMode.light);

  bool get modoEscuro => state == ThemeMode.dark;

  void alterneModoEscuro(bool ativo) {
    emit(ativo ? ThemeMode.dark : ThemeMode.light);
  }
}
