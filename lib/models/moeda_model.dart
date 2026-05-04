class MoedaModel {
  final String de;
  final String para;
  final double valor;
  final double resultado;
  final String resultadoFormatado;

  MoedaModel({
    required this.de,
    required this.para,
    required this.valor,
    required this.resultado,
    required this.resultadoFormatado,
  });

  factory MoedaModel.fromJson(Map<String, dynamic> json, String de, String para, double valor) {
    // A API retorna o valor convertido no campo com o nome da moeda destino
    // Exemplo: {"BRL": 5.42} quando convertendo para BRL
    final resultado = (json[para] as num?)?.toDouble() ?? 0.0;
    return MoedaModel(
      de: de,
      para: para,
      valor: valor,
      resultado: resultado,
      resultadoFormatado: resultado.toStringAsFixed(2),
    );
  }
}
