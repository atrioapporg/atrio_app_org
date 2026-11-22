import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/atrio_database_helper.dart';
import '../modelos/iglesia_model.dart';
import '../modelos/user_model.dart';
import '../widgets/church_qr_dialog.dart';

/// Provider reactivo para el detalle de la congregación activa.
/// Sincronizado con [UserProvider] como fuente única de verdad cuando hay sesión activa.
class IglesiaProvider extends ChangeNotifier {
  bool _tieneIglesiaGuardada = false;
  bool get tieneIglesiaGuardada => _tieneIglesiaGuardada;

  /// Indica si el usuario cuenta con una iglesia seleccionada y disponible en memoria/local.
  bool get tieneIglesiaAsignada => _tieneIglesiaGuardada && _iglesiaActual != null;

  IglesiaModel? _iglesiaActual;
  bool _isLoading = false;
  String? _errorMessage;

  int? _syncedUserId;
  int? _syncedChurchId;
  String? _syncedChurchName;

  IglesiaModel? get iglesiaActual => _iglesiaActual;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Map<String, dynamic> _iglesiaToJsonMap(IglesiaModel model) {
    return {
      'id': model.id,
      'nombre': model.nombre,
      'denominacion': model.denominacion,
      'calificacion': model.calificacion,
      'total_resenas': model.totalResenas,
      'distancia': model.distancia,
      'es_verificada': model.esVerificada,
      'kyc_status': model.kycStatus.toOdooString(),
      'direccion': model.direccion,
      'plus_code': model.plusCode,
      'telefono': model.telefono,
      'sitio_web': model.sitioWeb,
      'proximo_culto': {
        'titulo': model.proximoCulto.titulo,
        'dia_hora': model.proximoCulto.diaHora,
        'estado': model.proximoCulto.estado,
      },
      'horarios': model.horarios
          .map(
            (h) => {
              'dia': h.dia,
              'detalle': h.detalle,
              'tipo': h.tipo,
            },
          )
          .toList(),
      'aviso_actual': {
        'titulo': model.avisoActual.titulo,
        'descripcion': model.avisoActual.descripcion,
      },
    };
  }

  IglesiaModel _buildMinimalIglesia({
    required int id,
    required String nombre,
    required bool esVerificada,
    required ChurchKycStatus kycStatus,
  }) {
    return IglesiaModel(
      id: id,
      nombre: nombre,
      denominacion: '',
      calificacion: 0.0,
      totalResenas: 0,
      distancia: '',
      esVerificada: esVerificada,
      kycStatus: kycStatus,
      direccion: '',
      plusCode: '',
      telefono: '',
      sitioWeb: '',
      proximoCulto: ProximoCulto(titulo: '', diaHora: '', estado: ''),
      horarios: const [],
      avisoActual: AvisoIglesia(titulo: '', descripcion: ''),
    );
  }

  /// Sincroniza la congregación en memoria y almacenamiento local con el usuario autenticado
  /// provisto por [UserProvider], invalidando cualquier caché previa o residual.
  Future<void> syncWithUser(
    UserModel? user, {
    required bool isAuthenticated,
  }) async {
    if (!isAuthenticated || user == null) {
      if (_syncedUserId != null || _iglesiaActual != null || _tieneIglesiaGuardada) {
        _syncedUserId = null;
        _syncedChurchId = null;
        _syncedChurchName = null;
        await Future<void>.microtask(() {});
        _iglesiaActual = null;
        _tieneIglesiaGuardada = false;
        _errorMessage = null;
        ChurchQrManager.clearCache();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('iglesia_guardada');
        } catch (_) {}
        notifyListeners();
      }
      return;
    }

    int? targetId;
    String? targetName;

    if (user.hasChurchAssigned) {
      targetId = user.iglesiaId;
      targetName = user.iglesiaActual.trim();
    } else if (user.requestedChurchId != null && user.requestedChurchId! > 0) {
      final rawReqName = user.requestedChurchData?['name'] as String?;
      if (rawReqName != null &&
          rawReqName.trim().isNotEmpty &&
          !UserModel.isDefaultOrDemoChurchName(rawReqName)) {
        targetId = user.requestedChurchId;
        targetName = rawReqName.trim();
      }
    }

    if (_syncedUserId == user.id &&
        _syncedChurchId == targetId &&
        _syncedChurchName == targetName &&
        (_iglesiaActual?.id == targetId ||
            (targetId == null && _iglesiaActual == null))) {
      return;
    }

    _syncedUserId = user.id;
    _syncedChurchId = targetId;
    _syncedChurchName = targetName;

    await Future<void>.microtask(() {});

    if (targetId != null &&
        targetId > 0 &&
        targetName != null &&
        !UserModel.isDefaultOrDemoChurchName(targetName)) {
      final currentMatches =
          _iglesiaActual != null &&
          _iglesiaActual!.id == targetId &&
          _iglesiaActual!.nombre.trim().toLowerCase() ==
              targetName.toLowerCase();

      if (currentMatches) {
        _tieneIglesiaGuardada = true;
        _errorMessage = null;
        notifyListeners();
        return;
      }

      ChurchQrManager.clearCache();
      final model = _buildMinimalIglesia(
        id: targetId,
        nombre: targetName,
        esVerificada: user.isChurchApproved,
        kycStatus: user.churchKycStatus,
      );
      _iglesiaActual = model;
      _tieneIglesiaGuardada = true;
      _errorMessage = null;

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'iglesia_guardada',
          jsonEncode(_iglesiaToJsonMap(model)),
        );
        await AtrioDatabaseHelper.instance.guardarIglesiaNombre(targetName);
      } catch (e) {
        debugPrint('Error sincronizando iglesia local en IglesiaProvider: $e');
      }

      notifyListeners();
      return;
    }

    ChurchQrManager.clearCache();
    _iglesiaActual = null;
    _tieneIglesiaGuardada = false;
    _errorMessage = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('iglesia_guardada');
    } catch (_) {}
    notifyListeners();
  }

  /// Persiste la iglesia seleccionada en almacenamiento local (`SharedPreferences` y SQLite).
  Future<void> guardarIglesiaLocal(String jsonString) async {
    try {
      final Map<String, dynamic> jsonMap =
          jsonDecode(jsonString) as Map<String, dynamic>;
      final parsed = IglesiaModel.fromJson(jsonMap);
      if (UserModel.isDefaultOrDemoChurchName(parsed.nombre)) {
        return;
      }

      if (_iglesiaActual?.id != parsed.id ||
          _iglesiaActual?.nombre.trim().toLowerCase() !=
              parsed.nombre.trim().toLowerCase()) {
        ChurchQrManager.clearCache();
      }

      _tieneIglesiaGuardada = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('iglesia_guardada', jsonString);
      _iglesiaActual = parsed;
      _syncedChurchId = parsed.id;
      _syncedChurchName = parsed.nombre.trim();

      final String nombre = parsed.nombre.trim();
      if (nombre.isNotEmpty) {
        await AtrioDatabaseHelper.instance.guardarIglesiaNombre(nombre);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error al guardar la iglesia: $e');
    }
  }

  /// Carga la iglesia guardada localmente sin inyectar datos demo/estáticos por defecto.
  Future<void> cargarIglesiaSeleccionada() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonGuardado = prefs.getString('iglesia_guardada');

      if (jsonGuardado != null && jsonGuardado.trim().isNotEmpty) {
        try {
          final dynamic decoded = jsonDecode(jsonGuardado);
          if (decoded is Map<String, dynamic>) {
            final parsed = IglesiaModel.fromJson(decoded);
            if (!UserModel.isDefaultOrDemoChurchName(parsed.nombre)) {
              _tieneIglesiaGuardada = true;
              _iglesiaActual = parsed;

              if (parsed.nombre.trim().isNotEmpty) {
                await AtrioDatabaseHelper.instance.guardarIglesiaNombre(
                  parsed.nombre.trim(),
                );
              }
            } else {
              await prefs.remove('iglesia_guardada');
              _tieneIglesiaGuardada = false;
              _iglesiaActual = null;
            }
          } else {
            await prefs.remove('iglesia_guardada');
            _tieneIglesiaGuardada = false;
            _iglesiaActual = null;
          }
        } catch (parseErr) {
          debugPrint(
            '⚠️ [IglesiaProvider] Formato corrupto en iglesia_guardada; limpiando: $parseErr',
          );
          await prefs.remove('iglesia_guardada');
          _tieneIglesiaGuardada = false;
          _iglesiaActual = null;
          _errorMessage = null;
        }
      } else {
        _tieneIglesiaGuardada = false;
        _iglesiaActual = null;
      }
    } catch (error) {
      _errorMessage = 'Error al cargar la información de la iglesia: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Verifica si existe una iglesia válida almacenada en `SharedPreferences`.
  Future<bool> verificarIglesiaGuardada() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonGuardado = prefs.getString('iglesia_guardada');
      if (jsonGuardado == null || jsonGuardado.trim().isEmpty) {
        _tieneIglesiaGuardada = false;
        notifyListeners();
        return false;
      }

      try {
        final decoded = jsonDecode(jsonGuardado);
        if (decoded is Map<String, dynamic>) {
          final parsed = IglesiaModel.fromJson(decoded);
          _tieneIglesiaGuardada =
              !UserModel.isDefaultOrDemoChurchName(parsed.nombre);
        } else {
          _tieneIglesiaGuardada = false;
        }
      } catch (_) {
        _tieneIglesiaGuardada = false;
      }
      notifyListeners();
      return _tieneIglesiaGuardada;
    } catch (e) {
      debugPrint('Error al verificar SharedPreferences: $e');
      return false;
    }
  }

  /// Limpia y restablece el estado de la iglesia en memoria (estado virgen).
  void limpiarIglesia() {
    _tieneIglesiaGuardada = false;
    _iglesiaActual = null;
    _isLoading = false;
    _errorMessage = null;
    _syncedUserId = null;
    _syncedChurchId = null;
    _syncedChurchName = null;
    ChurchQrManager.clearCache();
    notifyListeners();
  }
}
