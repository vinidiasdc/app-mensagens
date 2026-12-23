import 'package:chat_app/dependencias.dart';
import 'package:chat_app/raiz_aplicativo.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RaizAplicativo(dependencias: Dependencias.crie()));
}
