import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../modelos/iglesia_explorar_model.dart';
import '../providers/ajustes_provider.dart';
import '../providers/explorar_provider.dart';
import '../servicios/map_style_service.dart';
import '../widgets/atrio_connectivity_alert.dart';

const Color azulFondo = Color(0xFF072B4F);
const Color amarilloOro = Color(0xFFE5A023);
const Color blancoFondo = Color(0xFFFAF7F0);
const Color grisBorde = Color(0xFFE5E5E5);

const List<String> _filtrosKeys = [
  'todos',
  'catolica',
  'evangelica',
  'pentecostal',
  'bautista',
  'adventista',
];

String _getFiltroLabel(int index, AppLocalizations? l10n) {
  switch (index) {
    case 0:
      return l10n?.todos ?? 'Todas';
    case 1:
      return l10n?.catolica ?? 'Católica';
    case 2:
      return l10n?.evangelica ?? 'Evangélica';
    case 3:
      return l10n?.pentecostal ?? 'Pentecostal';
    case 4:
      return l10n?.bautista ?? 'Bautista';
    case 5:
      return l10n?.adventista ?? 'Adventista';
    default:
      return '';
  }
}

/// Pantalla IglesiasEnMapaScreen: Visualización geográfica interactiva con
/// persistencia en ambos modos (Radio 10/25/50 km vs. Nacional por país actual),
/// paginación estricta de 15 en 15 (Lazy Loading en mapa), debounce de 500 ms y
/// restricción estricta de fronteras sin cruzar hacia otros países.
class IglesiasEnMapaScreen extends StatefulWidget {
  static const routeName = 'iglesias_en_mapa_screen';
  const IglesiasEnMapaScreen({super.key});

  @override
  State<IglesiasEnMapaScreen> createState() => _IglesiasEnMapaScreenState();
}

class _IglesiasEnMapaScreenState extends State<IglesiasEnMapaScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  GoogleMapController? _mapController;
  IglesiaExplorarModel? _iglesiaSeleccionada;
  bool _permisoUbicacionConcedido = false;
  bool _isInit = true;
  String? _mapDarkStyle;

  static const LatLng _coordSantoDomingo = LatLng(18.4812, -69.9158);
  static const LatLng _coordTegucigalpa = LatLng(14.0818, -87.2068);

  static LatLng _obtenerCoordenadasIniciales(BuildContext context) {
    try {
      final ajustes = context.read<AjustesProvider>();
      if (ajustes.paisRegion.toUpperCase() == 'HN') return _coordTegucigalpa;
      if (ajustes.paisRegion.toUpperCase() == 'DO') return _coordSantoDomingo;
    } catch (_) {}
    if (PlatformDispatcher.instance.locale.countryCode?.toUpperCase() == 'HN') {
      return _coordTegucigalpa;
    }
    return _coordSantoDomingo;
  }

  @override
  void initState() {
    super.initState();
    MapStyleService.getDarkStyle().then((style) {
      if (mounted) setState(() => _mapDarkStyle = style);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _verificarYPedirPermisosUbicacion();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final provider = context.read<ExplorarProvider>();
      final ajustes = context.read<AjustesProvider>();

      // Sincronizar país de residencia actual desde ajustes (no llama notifyListeners)
      provider.sincronizarPais(ajustes.paisRegion);

      // Si se pasa tradición como argumento de ruta, cambiar denominación tras el primer frame
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map) {
        final rawId = (args['tradicionId'] ?? '').toString().toLowerCase();
        int? nuevaDenominacion;
        if (rawId.contains('catolica')) {
          nuevaDenominacion = 1;
        } else if (rawId.contains('evangelica')) {
          nuevaDenominacion = 2;
        } else if (rawId.contains('pentecostal')) {
          nuevaDenominacion = 3;
        } else if (rawId.contains('bautista')) {
          nuevaDenominacion = 4;
        } else if (rawId.contains('adventista')) {
          nuevaDenominacion = 5;
        }

        if (nuevaDenominacion != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.read<ExplorarProvider>().cambiarDenominacion(
                nuevaDenominacion!,
              );
            }
          });
        }
      }

      // Asegurar que la barra de búsqueda siempre inicie vacía sin heredar filtros anteriores
      _searchController.clear();
      if (provider.textoBusqueda.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<ExplorarProvider>().limpiarTextoBusqueda(
              recargar: true,
            );
          }
        });
      }

      _isInit = false;
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _verificarYPedirPermisosUbicacion() async {
    final provider = context.read<ExplorarProvider>();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        provider.buscar(ignorarDebounce: true);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          provider.buscar(ignorarDebounce: true);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        provider.buscar(ignorarDebounce: true);
        return;
      }

      setState(() {
        _permisoUbicacionConcedido = true;
      });

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      provider.setUbicacion(pos);

      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(pos.latitude, pos.longitude), 12.5),
        );
      }

      // Si no hay resultados previos en memoria, realizar la búsqueda inicial
      if (provider.iglesiasMostradas.isEmpty) {
        await provider.buscar(ignorarDebounce: true);
      }

      _ajustarCamaraSegunResultados(
        provider.iglesiasMostradas,
        provider.modo,
        provider.radioKm,
        pos,
      );
    } catch (e) {
      debugPrint('Error al verificar permisos de ubicación en mapa: $e');
      if (provider.iglesiasMostradas.isEmpty) {
        provider.buscar(ignorarDebounce: true);
      }
    }
  }

  /// Ajusta suavemente la cámara del mapa según el modo y las iglesias paginadas
  void _ajustarCamaraSegunResultados(
    List<IglesiaExplorarModel> iglesias,
    ModoExploracion modo,
    double radioKm,
    Position? pos,
  ) {
    if (_mapController == null) return;

    if (modo == ModoExploracion.radio && pos != null) {
      double zoom = 12.2;
      if (radioKm >= 50.0) {
        zoom = 9.4;
      } else if (radioKm >= 25.0) {
        zoom = 10.6;
      }
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(pos.latitude, pos.longitude), zoom),
      );
    } else {
      // Modo Nacional: Encuadrar los límites (LatLngBounds) de las iglesias
      final coords = iglesias
          .where((i) => i.latLng != null)
          .map((i) => i.latLng!)
          .toList();

      if (coords.isEmpty) return;

      if (coords.length == 1) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(coords.first, 14.0),
        );
        return;
      }

      double minLat = coords.first.latitude;
      double maxLat = coords.first.latitude;
      double minLng = coords.first.longitude;
      double maxLng = coords.first.longitude;

      for (final c in coords) {
        if (c.latitude < minLat) minLat = c.latitude;
        if (c.latitude > maxLat) maxLat = c.latitude;
        if (c.longitude < minLng) minLng = c.longitude;
        if (c.longitude > maxLng) maxLng = c.longitude;
      }

      final bounds = LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );

      _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50.0));
    }
  }

  Future<void> _abrirNavegacion(LatLng? latLng, String nombre) async {
    if (latLng == null) return;

    final hasInternet = await AtrioConnectivityAlert.checkAndNotify(context);
    if (!hasInternet || !mounted) return;

    final double lat = latLng.latitude;
    final double lng = latLng.longitude;

    final Uri uriNativa = Uri.parse(
      'geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(nombre)})',
    );
    final Uri uriWeb = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );

    try {
      if (await canLaunchUrl(uriNativa)) {
        await launchUrl(uriNativa, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(uriWeb)) {
        await launchUrl(uriWeb, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.noSePudoAbrirNavegacion ??
                  'No se pudo abrir la navegación.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error abriendo mapa: $e');
    }
  }

  Set<Marker> _crearMarkers(
    List<IglesiaExplorarModel> iglesias,
    String locale,
  ) {
    return <Marker>{
      for (final iglesia in iglesias)
        if (iglesia.latLng != null)
          Marker(
            markerId: MarkerId(
              iglesia.id.isNotEmpty ? iglesia.id : iglesia.nombre,
            ),
            position: iglesia.latLng!,
            infoWindow: InfoWindow(
              title: iglesia.nombre,
              snippet:
                  '${iglesia.denominacion} · ${iglesia.distanciaKm > 0 ? '${NumberFormat('0.0', locale).format(iglesia.distanciaKm)} km' : ''}',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _iglesiaSeleccionada?.id == iglesia.id
                  ? BitmapDescriptor.hueOrange
                  : BitmapDescriptor.hueAzure,
            ),
            onTap: () {
              setState(() {
                _iglesiaSeleccionada = iglesia;
              });
              _mapController?.animateCamera(
                CameraUpdate.newLatLngZoom(iglesia.latLng!, 15.5),
              );
            },
          ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final screenWidth = size.width;
    final usableHeight = size.height - padding.top - padding.bottom;

    final provider = context.watch<ExplorarProvider>();

    return Scaffold(
      backgroundColor: azulFondo,
      body: SafeArea(
        bottom: false,
        child: SizedBox(
          width: screenWidth,
          height: usableHeight + padding.bottom,
          child: Column(
            children: [
              // 1. Encabezado Superior con controles de búsqueda y modo
              Container(
                width: screenWidth,
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: screenWidth * 0.045,
                  vertical: usableHeight * 0.012,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Fila 1: Botón Volver + Título + Insignia de país actual
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: EdgeInsets.all(screenWidth * 0.02),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: Colors.white,
                              size: screenWidth * 0.07,
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n?.iglesiasEnMapa ?? 'Iglesias en mapa',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.052,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                provider.modo == ModoExploracion.radio
                                    ? (l10n?.radioKmEnPais(
                                            NumberFormat.decimalPattern(
                                              locale,
                                            ).format(provider.radioKm.toInt()),
                                            provider.paisNombre,
                                          ) ??
                                          'Radio < ${NumberFormat.decimalPattern(locale).format(provider.radioKm.toInt())} km en ${provider.paisNombre}')
                                    : (l10n?.todoElPaisConBandera(
                                            provider.paisNombre,
                                            provider.paisBandera,
                                          ) ??
                                          'Todo ${provider.paisNombre} ${provider.paisBandera}'),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: screenWidth * 0.03,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Insignia fija del país actual
                        Tooltip(
                          message:
                              l10n?.busquedaExclusivaEn(provider.paisNombre) ??
                              'Búsqueda exclusiva en ${provider.paisNombre}',
                          child: Container(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: screenWidth * 0.025,
                              vertical: usableHeight * 0.006,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.04,
                              ),
                              border: Border.all(
                                color: amarilloOro.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  provider.paisBandera,
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.038,
                                  ),
                                ),
                                SizedBox(width: screenWidth * 0.01),
                                Text(
                                  provider.paisCodigo,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: screenWidth * 0.03,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: usableHeight * 0.012),

                    // Fila 2: Selector de Modo (Radio vs. Nacional)
                    _MapModeSelector(
                      provider: provider,
                      l10n: l10n,
                      screenWidth: screenWidth,
                      usableHeight: usableHeight,
                      onModeChanged: (modo) {
                        provider.cambiarModo(modo);
                        _ajustarCamaraSegunResultados(
                          provider.iglesiasMostradas,
                          modo,
                          provider.radioKm,
                          provider.currentPosition,
                        );
                      },
                      onRadioChanged: (km) {
                        provider.cambiarRadio(km);
                        _ajustarCamaraSegunResultados(
                          provider.bufferResultados,
                          ModoExploracion.radio,
                          km,
                          provider.currentPosition,
                        );
                      },
                    ),
                    SizedBox(height: usableHeight * 0.01),

                    // Fila 3: Buscador con Debounce de 500 ms
                    _MapSearchBar(
                      provider: provider,
                      l10n: l10n,
                      screenWidth: screenWidth,
                      usableHeight: usableHeight,
                      searchController: _searchController,
                      searchFocusNode: _searchFocusNode,
                      onSubmitted: (val) {
                        _searchFocusNode.unfocus();
                        provider.ejecutarBusquedaInmediata(val);
                      },
                    ),
                    SizedBox(height: usableHeight * 0.01),

                    // Fila 4: Filtros de Denominación
                    _MapDenominacionChips(
                      provider: provider,
                      l10n: l10n,
                      screenWidth: screenWidth,
                      usableHeight: usableHeight,
                      onDenominacionChanged: (index) {
                        provider.cambiarDenominacion(index);
                      },
                    ),
                  ],
                ),
              ),

              // 2. Contenedor de Google Maps con capas de control y paginación
              Expanded(
                child: Container(
                  width: screenWidth,
                  decoration: BoxDecoration(
                    color: blancoFondo,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(screenWidth * 0.075),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(screenWidth * 0.075),
                    ),
                    child: Stack(
                      children: [
                        // Mapa de Google Maps
                        GoogleMap(
                          style: MapStyleService.esDeNoche(context)
                              ? _mapDarkStyle
                              : null,
                          initialCameraPosition: CameraPosition(
                            target: _obtenerCoordenadasIniciales(context),
                            zoom: 12.5,
                          ),
                          myLocationEnabled: _permisoUbicacionConcedido,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          mapToolbarEnabled: false,
                          markers: _crearMarkers(
                            provider.modo == ModoExploracion.radio
                                ? provider.bufferResultados
                                : provider.iglesiasMostradas,
                            locale,
                          ),
                          onMapCreated: (GoogleMapController controller) {
                            _mapController = controller;
                            final iglesias =
                                provider.modo == ModoExploracion.radio
                                ? provider.bufferResultados
                                : provider.iglesiasMostradas;
                            if (iglesias.isNotEmpty) {
                              _ajustarCamaraSegunResultados(
                                iglesias,
                                provider.modo,
                                provider.radioKm,
                                provider.currentPosition,
                              );
                            }
                          },
                          onTap: (_) {
                            setState(() => _iglesiaSeleccionada = null);
                            _searchFocusNode.unfocus();
                          },
                        ),

                        // Botón flotante para recientes/centrar ubicación
                        PositionedDirectional(
                          end: screenWidth * 0.045,
                          top: usableHeight * 0.02,
                          child: Material(
                            color: Colors.white,
                            shape: const CircleBorder(),
                            elevation: 4,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                if (provider.currentPosition != null &&
                                    _mapController != null) {
                                  _mapController!.animateCamera(
                                    CameraUpdate.newLatLngZoom(
                                      LatLng(
                                        provider.currentPosition!.latitude,
                                        provider.currentPosition!.longitude,
                                      ),
                                      14.0,
                                    ),
                                  );
                                } else {
                                  _verificarYPedirPermisosUbicacion();
                                }
                              },
                              child: Padding(
                                padding: EdgeInsets.all(screenWidth * 0.03),
                                child: Icon(
                                  Icons.my_location_rounded,
                                  color: azulFondo,
                                  size: screenWidth * 0.06,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Barra Flotante Superior: Contador e Indicador de Carga de 15 en 15
                        PositionedDirectional(
                          start: screenWidth * 0.045,
                          top: usableHeight * 0.02,
                          child: _MapFloatingPaginationChip(
                            provider: provider,
                            screenWidth: screenWidth,
                            usableHeight: usableHeight,
                            l10n: l10n,
                            onTap: provider.hasMoreData
                                ? () async {
                                    final hasInternet =
                                        await AtrioConnectivityAlert.checkAndNotify(
                                          context,
                                        );
                                    if (!hasInternet) return;
                                    await provider.cargarSiguientePagina();
                                    _ajustarCamaraSegunResultados(
                                      provider.iglesiasMostradas,
                                      provider.modo,
                                      provider.radioKm,
                                      provider.currentPosition,
                                    );
                                  }
                                : null,
                          ),
                        ),

                        // Tarjeta Inferior de Información de Iglesia Seleccionada
                        if (_iglesiaSeleccionada != null)
                          PositionedDirectional(
                            start: screenWidth * 0.045,
                            end: screenWidth * 0.045,
                            bottom: usableHeight * 0.03 + padding.bottom,
                            child: _MapChurchInfoCard(
                              iglesia: _iglesiaSeleccionada!,
                              screenWidth: screenWidth,
                              usableHeight: usableHeight,
                              l10n: l10n,
                              onClose: () =>
                                  setState(() => _iglesiaSeleccionada = null),
                              onNavigate: () => _abrirNavegacion(
                                _iglesiaSeleccionada!.latLng,
                                _iglesiaSeleccionada!.nombre,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapModeSelector extends StatelessWidget {
  final ExplorarProvider provider;
  final AppLocalizations? l10n;
  final double screenWidth;
  final double usableHeight;
  final ValueChanged<ModoExploracion> onModeChanged;
  final ValueChanged<double> onRadioChanged;

  const _MapModeSelector({
    required this.provider,
    required this.l10n,
    required this.screenWidth,
    required this.usableHeight,
    required this.onModeChanged,
    required this.onRadioChanged,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final esRadio = provider.modo == ModoExploracion.radio;

    return Row(
      children: [
        // Botón modo radio
        GestureDetector(
          onTap: () => onModeChanged(ModoExploracion.radio),
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: usableHeight * 0.007,
            ),
            decoration: BoxDecoration(
              color: esRadio
                  ? amarilloOro
                  : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.radar_rounded,
                  color: esRadio ? azulFondo : Colors.white,
                  size: screenWidth * 0.038,
                ),
                SizedBox(width: screenWidth * 0.01),
                Text(
                  l10n?.busquedaPorRadio ?? 'Radio',
                  style: TextStyle(
                    color: esRadio ? azulFondo : Colors.white,
                    fontSize: screenWidth * 0.03,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.02),

        // Botón modo nacional
        GestureDetector(
          onTap: () => onModeChanged(ModoExploracion.nacional),
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: usableHeight * 0.007,
            ),
            decoration: BoxDecoration(
              color: !esRadio
                  ? amarilloOro
                  : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.paisBandera,
                  style: TextStyle(fontSize: screenWidth * 0.035),
                ),
                SizedBox(width: screenWidth * 0.01),
                Text(
                  l10n?.busquedaNacional ?? 'Nacional',
                  style: TextStyle(
                    color: !esRadio ? azulFondo : Colors.white,
                    fontSize: screenWidth * 0.03,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: screenWidth * 0.02),

        // Selector de Kilometraje cuando está en Modo Radio
        if (esRadio)
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [10.0, 25.0, 50.0].map((km) {
                final isSelected = provider.radioKm == km;
                final kmFormatted = NumberFormat.decimalPattern(locale)
                    .format(km.toInt());

                return Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: screenWidth * 0.015,
                  ),
                  child: GestureDetector(
                    onTap: () => onRadioChanged(km),
                    child: Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: screenWidth * 0.025,
                        vertical: usableHeight * 0.005,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(screenWidth * 0.02),
                      ),
                      child: Text(
                        '${kmFormatted}k',
                        style: TextStyle(
                          color: isSelected ? azulFondo : Colors.white,
                          fontSize: screenWidth * 0.028,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          )
        else
          Expanded(
            child: Text(
              l10n?.enTodoPais(provider.paisNombre) ??
                  'En todo ${provider.paisNombre}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: screenWidth * 0.028,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

class _MapSearchBar extends StatelessWidget {
  final ExplorarProvider provider;
  final AppLocalizations? l10n;
  final double screenWidth;
  final double usableHeight;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSubmitted;

  const _MapSearchBar({
    required this.provider,
    required this.l10n,
    required this.screenWidth,
    required this.usableHeight,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final hint = provider.modo == ModoExploracion.nacional
        ? (l10n?.buscarEnPaisPlaceholder(provider.paisNombre) ??
              'Buscar en ${provider.paisNombre} (ej. Altagracia...)')
        : (l10n?.buscarEnRadioPlaceholder ??
              'Buscar templo o denominación en radio...');

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      alignment: AlignmentDirectional.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.035),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        focusNode: searchFocusNode,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        onChanged: (val) {
          provider.onTextoBusquedaCambiado(val);
        },
        onSubmitted: onSubmitted,
        style: TextStyle(
          color: azulFondo,
          fontSize: screenWidth * 0.036,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontSize: screenWidth * 0.032,
          ),
          isDense: true,
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),
          prefixIcon: provider.isLoading
              ? Padding(
                  padding: EdgeInsets.all(screenWidth * 0.025),
                  child: const CircularProgressIndicator(
                    color: azulFondo,
                    strokeWidth: 2.0,
                  ),
                )
              : Icon(
                  Icons.search_rounded,
                  color: azulFondo,
                  size: screenWidth * 0.052,
                ),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.cancel_rounded,
                    color: Colors.grey.shade400,
                    size: screenWidth * 0.045,
                  ),
                  onPressed: () {
                    searchController.clear();
                    provider.ejecutarBusquedaInmediata('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}

class _MapDenominacionChips extends StatelessWidget {
  final ExplorarProvider provider;
  final AppLocalizations? l10n;
  final double screenWidth;
  final double usableHeight;
  final ValueChanged<int> onDenominacionChanged;

  const _MapDenominacionChips({
    required this.provider,
    required this.l10n,
    required this.screenWidth,
    required this.usableHeight,
    required this.onDenominacionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: usableHeight * 0.04,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _filtrosKeys.length,
        separatorBuilder: (context, index) =>
            SizedBox(width: screenWidth * 0.02),
        itemBuilder: (context, index) {
          final isSelected = provider.filtroDenominacionIndex == index;
          final label = _getFiltroLabel(index, l10n);

          return GestureDetector(
            onTap: () => onDenominacionChanged(index),
            child: Container(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: screenWidth * 0.035,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? amarilloOro
                    : Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(screenWidth * 0.04),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? azulFondo : Colors.white,
                    fontSize: screenWidth * 0.03,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MapFloatingPaginationChip extends StatelessWidget {
  final ExplorarProvider provider;
  final double screenWidth;
  final double usableHeight;
  final AppLocalizations? l10n;
  final VoidCallback? onTap;

  const _MapFloatingPaginationChip({
    required this.provider,
    required this.screenWidth,
    required this.usableHeight,
    required this.l10n,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final totalMostradas = provider.iglesiasMostradas.length;
    final totalCargadas = provider.totalResultadosCargados;

    final mostradasFormatted = NumberFormat.decimalPattern(locale)
        .format(totalMostradas);
    final cargadasFormatted = NumberFormat.decimalPattern(locale)
        .format(totalCargadas);
    final bufferLengthFormatted = NumberFormat.decimalPattern(locale)
        .format(provider.bufferResultados.length);

    return Container(
      decoration: BoxDecoration(
        color: azulFondo,
        borderRadius: BorderRadius.circular(screenWidth * 0.05),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(screenWidth * 0.05),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: screenWidth * 0.035,
              vertical: usableHeight * 0.008,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (provider.isLoadingMore)
                  SizedBox(
                    width: screenWidth * 0.038,
                    height: screenWidth * 0.038,
                    child: const CircularProgressIndicator(
                      color: amarilloOro,
                      strokeWidth: 2.0,
                    ),
                  )
                else
                  Icon(
                    provider.hasMoreData
                        ? Icons.add_location_alt_rounded
                        : Icons.check_circle_outline_rounded,
                    color: amarilloOro,
                    size: screenWidth * 0.042,
                  ),
                SizedBox(width: screenWidth * 0.015),
                Text(
                  provider.modo == ModoExploracion.radio
                      ? '$bufferLengthFormatted ${l10n?.iglesiasEnMapa ?? "iglesias en mapa"}'
                      : (provider.hasMoreData
                            ? (l10n?.verMasPaginacion(
                                    mostradasFormatted,
                                    cargadasFormatted,
                                  ) ??
                                  'Ver 15 más ($mostradasFormatted de $cargadasFormatted)')
                            : (l10n?.totalIglesiasEnMapa(mostradasFormatted) ??
                                  '$mostradasFormatted iglesias en mapa')),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.029,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapChurchInfoCard extends StatelessWidget {
  final IglesiaExplorarModel iglesia;
  final double screenWidth;
  final double usableHeight;
  final AppLocalizations? l10n;
  final VoidCallback onClose;
  final VoidCallback onNavigate;

  const _MapChurchInfoCard({
    required this.iglesia,
    required this.screenWidth,
    required this.usableHeight,
    required this.l10n,
    required this.onClose,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final ratingFormatted = NumberFormat('0.0', locale).format(iglesia.rating);
    final distanciaFormatted = NumberFormat(
      '0.0',
      locale,
    ).format(iglesia.distanciaKm);

    final distanciaStr = iglesia.distanciaKm > 0
        ? (l10n?.aDistanciaKm(distanciaFormatted) ?? 'A $distanciaFormatted km')
        : '';

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.045),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: grisBorde),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  iglesia.denominacion.isNotEmpty
                      ? iglesia.denominacion
                      : (l10n?.comunidadCristiana ?? 'Comunidad cristiana'),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: screenWidth * 0.032,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: amarilloOro,
                    size: screenWidth * 0.04,
                  ),
                  SizedBox(width: screenWidth * 0.008),
                  Text(
                    ratingFormatted,
                    style: TextStyle(
                      color: azulFondo,
                      fontSize: screenWidth * 0.032,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (iglesia.totalResenas > 0)
                    Text(
                      ' (${NumberFormat.decimalPattern(locale).format(iglesia.totalResenas)})',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: screenWidth * 0.028,
                      ),
                    ),
                  SizedBox(width: screenWidth * 0.02),
                  GestureDetector(
                    onTap: onClose,
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.grey.shade400,
                      size: screenWidth * 0.05,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: usableHeight * 0.006),
          Text(
            iglesia.nombre.isNotEmpty
                ? iglesia.nombre
                : (l10n?.sinNombre ?? 'Sin nombre'),
            style: TextStyle(
              color: azulFondo,
              fontSize: screenWidth * 0.045,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (iglesia.direccion.isNotEmpty) ...[
            SizedBox(height: usableHeight * 0.004),
            Text(
              iglesia.direccion,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: screenWidth * 0.03,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          SizedBox(height: usableHeight * 0.01),
          Row(
            children: [
              if (distanciaStr.isNotEmpty) ...[
                Icon(
                  Icons.near_me_outlined,
                  color: Colors.grey.shade600,
                  size: screenWidth * 0.034,
                ),
                SizedBox(width: screenWidth * 0.008),
                Text(
                  distanciaStr,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: screenWidth * 0.03,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: amarilloOro,
                  foregroundColor: azulFondo,
                  elevation: 0,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: screenWidth * 0.045,
                    vertical: usableHeight * 0.01,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.025),
                  ),
                ),
                onPressed: onNavigate,
                icon: Icon(Icons.directions_rounded, size: screenWidth * 0.042),
                label: Text(
                  l10n?.comoLlegar ?? 'Cómo llegar',
                  style: TextStyle(
                    fontSize: screenWidth * 0.032,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
