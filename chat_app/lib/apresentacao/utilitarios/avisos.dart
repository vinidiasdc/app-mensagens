import 'package:flutter/material.dart';

void mostreAviso(BuildContext contexto, String mensagem, {bool erro = true}) {
  final ScaffoldMessengerState mensageiro = ScaffoldMessenger.of(contexto);
  final ColorScheme esquema = Theme.of(contexto).colorScheme;

  mensageiro
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? esquema.error : null,
      ),
    );
}

Future<bool> confirme(
  BuildContext contexto, {
  required String titulo,
  required String texto,
  required String confirmar,
}) async {
  final bool? resposta = await showDialog<bool>(
    context: contexto,
    builder: (BuildContext contextoDialogo) => AlertDialog(
      title: Text(titulo),
      content: Text(texto),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(contextoDialogo).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(contextoDialogo).colorScheme.error,
          ),
          onPressed: () => Navigator.of(contextoDialogo).pop(true),
          child: Text(confirmar),
        ),
      ],
    ),
  );

  return resposta ?? false;
}
