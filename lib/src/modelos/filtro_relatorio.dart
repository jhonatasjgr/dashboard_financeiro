import 'package:flutter/material.dart';

enum Agrupamento { dia, semana, mes }

// modelo para representar filtros de relatórios (tentar adaptar para minha planilha)
class FiltroRelatorio {
  final DateTimeRange? intervaloData;
  final List<int>? categoriasIds;
  final Agrupamento agruparPor;

  FiltroRelatorio({
    this.intervaloData,
    this.categoriasIds,
    this.agruparPor = Agrupamento.dia,
  });

  // factory para criar um filtro padrão (mês atual)
  factory FiltroRelatorio.padrao() {
    final agora = DateTime.now();
    final inicioMes = DateTime(agora.year, agora.month, 1);
    // fim do mês: pegamos o dia 0 do próximo mês
    final fimMes = DateTime(agora.year, agora.month + 1, 0, 23, 59, 59);

    return FiltroRelatorio(
      intervaloData: DateTimeRange(start: inicioMes, end: fimMes),
    );
  }

  // método auxiliar para verificar se o filtro está ativo
  bool get temFiltroData => intervaloData != null;
  bool get temFiltroCategoria =>
      categoriasIds != null && categoriasIds!.isNotEmpty;
}
