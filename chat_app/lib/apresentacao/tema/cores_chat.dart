import 'package:flutter/material.dart';

class CoresChat extends ThemeExtension<CoresChat> {
  const CoresChat({
    required this.preenchimento,
    required this.primariaSuave,
    required this.superficie,
    required this.superficieSecundaria,
    required this.textoSuave,
    required this.textoFraco,
    required this.borda,
    required this.bolhaRecebida,
    required this.sucesso,
    required this.sombra,
  });

  static const CoresChat claras = CoresChat(
    preenchimento: Color(0xFF0F766E),
    primariaSuave: Color(0xFFDDF1EE),
    superficie: Color(0xFFFFFFFF),
    superficieSecundaria: Color(0xFFEDF2F2),
    textoSuave: Color(0xFF5B6B6E),
    textoFraco: Color(0xFF94A3A5),
    borda: Color(0xFFE0E7E7),
    bolhaRecebida: Color(0xFFFFFFFF),
    sucesso: Color(0xFF16A34A),
    sombra: Color(0x14132226),
  );

  static const CoresChat escuras = CoresChat(
    preenchimento: Color(0xFF0F766E),
    primariaSuave: Color(0xFF133532),
    superficie: Color(0xFF161C1F),
    superficieSecundaria: Color(0xFF1F272A),
    textoSuave: Color(0xFF98A8AB),
    textoFraco: Color(0xFF61706F),
    borda: Color(0xFF263033),
    bolhaRecebida: Color(0xFF1F272A),
    sucesso: Color(0xFF22C55E),
    sombra: Color(0x40000000),
  );

  final Color preenchimento;
  final Color primariaSuave;
  final Color superficie;
  final Color superficieSecundaria;
  final Color textoSuave;
  final Color textoFraco;
  final Color borda;
  final Color bolhaRecebida;
  final Color sucesso;
  final Color sombra;

  @override
  CoresChat copyWith({
    Color? preenchimento,
    Color? primariaSuave,
    Color? superficie,
    Color? superficieSecundaria,
    Color? textoSuave,
    Color? textoFraco,
    Color? borda,
    Color? bolhaRecebida,
    Color? sucesso,
    Color? sombra,
  }) {
    return CoresChat(
      preenchimento: preenchimento ?? this.preenchimento,
      primariaSuave: primariaSuave ?? this.primariaSuave,
      superficie: superficie ?? this.superficie,
      superficieSecundaria: superficieSecundaria ?? this.superficieSecundaria,
      textoSuave: textoSuave ?? this.textoSuave,
      textoFraco: textoFraco ?? this.textoFraco,
      borda: borda ?? this.borda,
      bolhaRecebida: bolhaRecebida ?? this.bolhaRecebida,
      sucesso: sucesso ?? this.sucesso,
      sombra: sombra ?? this.sombra,
    );
  }

  @override
  CoresChat lerp(CoresChat? outra, double t) {
    if (outra == null) {
      return this;
    }

    return CoresChat(
      preenchimento: Color.lerp(preenchimento, outra.preenchimento, t)!,
      primariaSuave: Color.lerp(primariaSuave, outra.primariaSuave, t)!,
      superficie: Color.lerp(superficie, outra.superficie, t)!,
      superficieSecundaria: Color.lerp(
        superficieSecundaria,
        outra.superficieSecundaria,
        t,
      )!,
      textoSuave: Color.lerp(textoSuave, outra.textoSuave, t)!,
      textoFraco: Color.lerp(textoFraco, outra.textoFraco, t)!,
      borda: Color.lerp(borda, outra.borda, t)!,
      bolhaRecebida: Color.lerp(bolhaRecebida, outra.bolhaRecebida, t)!,
      sucesso: Color.lerp(sucesso, outra.sucesso, t)!,
      sombra: Color.lerp(sombra, outra.sombra, t)!,
    );
  }
}

extension ContextoCores on BuildContext {
  CoresChat get cores => Theme.of(this).extension<CoresChat>()!;

  ColorScheme get esquema => Theme.of(this).colorScheme;
}
