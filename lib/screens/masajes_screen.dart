import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:mano_entonada/data/material_base.dart';

class MasajesScreen extends StatefulWidget {
  final List<dynamic> material;
  final int nivelUsuario;
  final VoidCallback onClose;

  const MasajesScreen({
    super.key,
    required this.material,
    required this.nivelUsuario,
    required this.onClose,
  });

  @override
  State<MasajesScreen> createState() => _MasajesScreenState();
}

class _MasajesScreenState extends State<MasajesScreen> {
  YoutubePlayerController? _controller;

  List<Map<String, dynamic>> get masajesFiltrados => masajesBase
      .where((m) => (m['categoria'] ?? 0) <= widget.nivelUsuario)
      .toList();

  void abrirMasaje(Map<String, dynamic> masaje) {
    if (masaje['tipo'] == 'pdf') {
      _abrirModalPDF(masaje);
    } else {
      _abrirVideo(masaje['video']);
    }
  }

  void _abrirVideo(String videoId) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        forceHD: true,
        useHybridComposition: false,
      ),
    );

    final controller = _controller!;
    String? ultimoEstado;

    controller.addListener(() {
      final valor = controller.value;

      final estado =
          'Listo: ${valor.isReady} | '
          'Estado: ${valor.playerState} | '
          'Error: ${valor.errorCode}';

      if (estado != ultimoEstado) {
        ultimoEstado = estado;
        debugPrint('YOUTUBE: $estado');
      }
    });
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Cerrar",
      barrierColor: Colors.black.withOpacity(0.85),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, anim1, anim2) {
        return SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: YoutubePlayer(
                      controller: _controller!,
                      showVideoProgressIndicator: true,
                      onReady: () {
                        debugPrint('YOUTUBE: Reproductor listo');
                      },
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 26,
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      _controller?.dispose();
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    });
  }

  void _abrirModalPDF(Map<String, dynamic> masaje) {
    int imagenIndex = 0;

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Cerrar",
      barrierColor: Colors.black,
      pageBuilder: (dialogContext, anim1, anim2) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              StatefulBuilder(
                builder: (context, setModalState) {
                  return Stack(
                    children: [
                      Center(
                        child: InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: Image.asset(
                            'assets/imgsuscriptores/${masaje['pdf'][imagenIndex]}',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      if ((masaje['pdf'] as List).length > 1) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            icon: const Icon(
                              Icons.chevron_left,
                              color: Colors.white54,
                              size: 50,
                            ),
                            onPressed: () => setModalState(
                              () => imagenIndex =
                                  (imagenIndex -
                                      1 +
                                      (masaje['pdf'] as List).length) %
                                  (masaje['pdf'] as List).length,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(
                              Icons.chevron_right,
                              color: Colors.white54,
                              size: 50,
                            ),
                            onPressed: () => setModalState(
                              () => imagenIndex =
                                  (imagenIndex + 1) %
                                  (masaje['pdf'] as List).length,
                            ),
                          ),
                        ),
                      ],

                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Text(
                            "${imagenIndex + 1} / ${(masaje['pdf'] as List).length}",
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              Positioned(
                top: 50,
                right: 20,
                child: SafeArea(
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 35,
                        ),
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: widget.onClose,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFB4A1C0),
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar masajes'),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: masajesFiltrados.length,
            itemBuilder: (context, index) {
              final masaje = masajesFiltrados[index];
              final bool esPDF = masaje['tipo'] == 'pdf';
              final String? videoId = !esPDF ? masaje['video'] : null;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 8,
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: GestureDetector(
                    onTap: () => abrirMasaje(masaje),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (masaje['portada'] != null)
                            Image.asset(
                              'assets/imgminis/${masaje['portada']}',
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  Container(color: Colors.grey[300]),
                            )
                          else if (videoId != null)
                            Image.network(
                              'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
                              fit: BoxFit.cover,
                            )
                          else
                            Container(color: Colors.grey[300]),

                          Container(color: Colors.black.withOpacity(0.35)),

                          Center(
                            child: Icon(
                              esPDF
                                  ? Icons.picture_as_pdf
                                  : Icons.play_circle_fill,
                              color: Colors.white,
                              size: 60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
