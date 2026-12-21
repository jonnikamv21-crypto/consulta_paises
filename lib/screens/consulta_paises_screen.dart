
import 'package:flutter/material.dart';
import '../models/pais.dart';
import '../services/pais_service.dart';

class ConsultaPaisesScreen extends StatefulWidget {
  const ConsultaPaisesScreen({super.key});

  @override
  State<ConsultaPaisesScreen> createState() =>
      _ConsultaPaisesScreenState();
}

class _ConsultaPaisesScreenState
    extends State<ConsultaPaisesScreen> {
  final PaisService servicio = PaisService();

  final TextEditingController buscador =
      TextEditingController();

  List<Pais> paises = [];

  bool cargando = false;
  String? error;

  @override
  void initState() {
    super.initState();
    obtenerPaises();
  }

  // Consultar los países de la API.
  Future<void> obtenerPaises() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final resultado = await servicio.obtenerPaises();

      if (!mounted) return;

      setState(() {
        paises = resultado;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = 'No se pudieron cargar los países.\n$e';
        cargando = false;
      });
    }
  }

  // Buscar un país por nombre.
  Future<void> buscarPais() async {
    final nombre = buscador.text.trim();

    if (nombre.isEmpty) {
      obtenerPaises();
      return;
    }

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final resultado = await servicio.buscarPais(nombre);

      if (!mounted) return;

      setState(() {
        paises = resultado;
        cargando = false;

        if (resultado.isEmpty) {
          error = 'No se encontró el país "$nombre".';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = 'No se pudo realizar la búsqueda.\n$e';
        cargando = false;
      });
    }
  }

  // Limpiar la búsqueda y volver a consultar.
  void limpiarBusqueda() {
    buscador.clear();
    obtenerPaises();
  }

  // Mostrar los detalles de un país.
  void mostrarDetalles(Pais pais) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: pais.banderaUrl.isNotEmpty
                        ? Image.network(
                            pais.banderaUrl,
                            width: 180,
                            height: 110,
                            fit: BoxFit.contain,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.prefer,
                            errorBuilder:
                                (context, error, stackTrace) {
                              return const Icon(
                                Icons.flag,
                                size: 70,
                              );
                            },
                          )
                        : const Icon(
                            Icons.flag,
                            size: 70,
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: Text(
                    pais.nombre,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                detalle('Nombre oficial', pais.nombreOficial),
                detalle('Código del país', pais.codigo),
                detalle('Capital', pais.capital),
                detalle('Región / Continente', pais.region),
                detalle(
                  'Población',
                  pais.poblacion.toString(),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }

  // Construir cada detalle del país.
  Widget detalle(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$titulo:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(valor),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    buscador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),

      appBar: AppBar(
        title: const Text(
          'World Countries',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF7654C8),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualizar países',
            onPressed: cargando ? null : obtenerPaises,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: Column(
        children: [
          // Buscador.
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: buscador,
              onSubmitted: (_) => buscarPais(),
              decoration: InputDecoration(
                hintText: 'Buscar país...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: buscarPais,
                  icon: const Icon(Icons.arrow_forward),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Contenido principal.
          Expanded(
            child: cargando
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 55,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                error!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 15),
                              ElevatedButton.icon(
                                onPressed:
                                    buscador.text.trim().isEmpty
                                        ? obtenerPaises
                                        : buscarPais,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : paises.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay países disponibles.',
                            ),
                          )
                        : Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 5,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                  children: [
                                    Text(
                                      'Países encontrados: ${paises.length}',
                                      style: const TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: limpiarBusqueda,
                                      child: const Text('Ver todos'),
                                    ),
                                  ],
                                ),
                              ),

                              Expanded(
                                child: ListView.builder(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemCount: paises.length,
                                  itemBuilder: (context, index) {
                                    final pais = paises[index];

                                    return Card(
                                      color: Colors.white,
                                      margin: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                      child: ListTile(
                                        contentPadding:
                                            const EdgeInsets.all(12),

                                        // Bandera del país.
                                        leading: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child:
                                              pais.banderaUrl.isNotEmpty
                                                  ? Image.network(
                                                      pais.banderaUrl,
                                                      width: 80,
                                                      height: 60,
                                                      fit: BoxFit.contain,
                                                      webHtmlElementStrategy:
                                                          WebHtmlElementStrategy
                                                              .prefer,
                                                      errorBuilder:
                                                          (context,
                                                              error,
                                                              stackTrace) {
                                                        return const Icon(
                                                          Icons.flag,
                                                          size: 40,
                                                        );
                                                      },
                                                    )
                                                  : const Icon(
                                                      Icons.flag,
                                                      size: 40,
                                                    ),
                                        ),

                                        title: Text(
                                          pais.nombre,
                                          style: const TextStyle(
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),

                                        subtitle: Text(
                                          'Capital: ${pais.capital}\n'
                                          'Región: ${pais.region}\n'
                                          'Código: ${pais.codigo}',
                                        ),

                                        isThreeLine: true,

                                        trailing: const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                        ),

                                        onTap: () {
                                          mostrarDetalles(pais);
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}
