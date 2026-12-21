
class Pais {
  final String nombre;
  final String nombreOficial;
  final String capital;
  final String banderaUrl;
  final String codigo;
  final String region;
  final int poblacion;

  Pais({
    required this.nombre,
    required this.nombreOficial,
    required this.capital,
    required this.banderaUrl,
    required this.codigo,
    required this.region,
    required this.poblacion,
  });

  factory Pais.fromJson(Map<String, dynamic> json) {
    final List<dynamic> capitales =
        json['capitals'] is List ? json['capitals'] : [];

    final Map<String, dynamic> nombres =
        json['names'] is Map
            ? Map<String, dynamic>.from(json['names'])
            : {};

    final Map<String, dynamic> codigos =
        json['codes'] is Map
            ? Map<String, dynamic>.from(json['codes'])
            : {};

    final Map<String, dynamic> bandera =
        json['flag'] is Map
            ? Map<String, dynamic>.from(json['flag'])
            : {};

    String capital = 'Sin capital';

    if (capitales.isNotEmpty && capitales.first is Map) {
      capital = capitales.first['name']?.toString() ?? 'Sin capital';
    }

    return Pais(
      nombre: nombres['common']?.toString() ?? 'Sin nombre',

      nombreOficial:
          nombres['official']?.toString() ?? 'Sin nombre oficial',

      capital: capital,

      banderaUrl: bandera['url_png']?.toString() ?? '',

      codigo: codigos['alpha_2']?.toString() ?? '',

      region: json['region']?.toString() ?? 'Sin región',

      poblacion: (json['population'] as num?)?.toInt() ?? 0,
    );
  }
}
