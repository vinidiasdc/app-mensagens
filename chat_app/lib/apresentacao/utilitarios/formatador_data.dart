const List<String> _diasSemana = <String>[
  'Seg',
  'Ter',
  'Qua',
  'Qui',
  'Sex',
  'Sáb',
  'Dom',
];
const List<String> _diasSemanaCompletos = <String>[
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];

String formateHora(DateTime data) {
  final DateTime local = data.toLocal();

  return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
}

String formateDataConversa(DateTime data, {DateTime? agora}) {
  final DateTime local = data.toLocal();
  final int dias = _diferencaEmDias(local, agora ?? DateTime.now());

  if (dias == 0) {
    return formateHora(data);
  }

  if (dias == 1) {
    return 'Ontem';
  }

  if (dias < 7) {
    return _diasSemana[local.weekday - 1];
  }

  return '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}';
}

String formateDia(DateTime data, {DateTime? agora}) {
  final DateTime local = data.toLocal();
  final int dias = _diferencaEmDias(local, agora ?? DateTime.now());

  if (dias == 0) {
    return 'Hoje';
  }

  if (dias == 1) {
    return 'Ontem';
  }

  if (dias < 7) {
    return _diasSemanaCompletos[local.weekday - 1];
  }

  return '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}/${local.year}';
}

bool ehMesmoDia(DateTime a, DateTime b) {
  final DateTime localA = a.toLocal();
  final DateTime localB = b.toLocal();

  return localA.year == localB.year &&
      localA.month == localB.month &&
      localA.day == localB.day;
}

int _diferencaEmDias(DateTime data, DateTime agora) {
  final DateTime diaData = DateTime(data.year, data.month, data.day);
  final DateTime diaAgora = DateTime(agora.year, agora.month, agora.day);

  return diaAgora.difference(diaData).inDays;
}

String _doisDigitos(int valor) => valor.toString().padLeft(2, '0');
