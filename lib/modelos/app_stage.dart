import '../data/app_config.dart';
import 'user_model.dart';

/// Define los estados de navegación principales de la aplicación ATRIO
/// basados en la respuesta del endpoint GET /me o el login en Odoo 19.
enum AppStage {
  /// Sin sesión / Invitado: puede explorar iglesias, tienda y donar sin cuenta.
  welcome,

  /// Usuario autenticado (role == 'user') que no pertenece a ninguna congregación ni tiene solicitud pendiente.
  /// Muestra la pantalla "Elegir": "Unirme a una iglesia" o "Registrar mi iglesia".
  chooseChurch,

  /// Usuario que envió una solicitud para unirse a una iglesia (membership_status == 'membership_pending').
  /// Pantalla de espera hasta que el administrador de la iglesia la apruebe.
  waitingApproval,

  /// Administrador cuya iglesia recién creada aún no ha sido activada por el equipo de ATRIO
  /// (role == 'church_admin' y church.has_active_subscription == false).
  churchPendingActivation,

  /// Miembro regular de una iglesia activa (role == 'member' y church.has_active_subscription == true).
  /// Si membership_status == 'change_pending', muestra el inicio normal con aviso de cambio pendiente.
  memberHome,

  /// Administrador de una iglesia activa (role == 'church_admin' y church.has_active_subscription == true).
  adminHome,

  /// Superadministrador global de la plataforma (role == 'platform_admin') en modo solo lectura.
  platformAdmin,
}

/// Resuelve de forma pura e inmutable la pantalla / estado que corresponde mostrar
/// a partir del payload devuelto por el servidor Odoo 19 (GET /me, login, etc.).
AppStage resolveStage(Map<String, dynamic>? me) {
  if (me == null || me.isEmpty) return AppStage.welcome;

  final role = me['role'] as String?;
  final status =
      (me['membership_status'] ??
              me['church_status'] ??
              me['member']?['status'] ??
              me['member']?['state'] ??
              me['user']?['membership_status'])
          as String?;
  final church = me['church'] as Map<String, dynamic>?;
  final bool activeSubscription = church?['has_active_subscription'] == true;

  // Extracción robusta de identificadores de iglesia asignada o vinculada
  // Nota: `requested_church_id` representa una solicitud en curso, no una iglesia asignada.
  final dynamic rawChurchId =
      church?['id'] ??
      me['church_id'] ??
      me['iglesia_id'] ??
      me['user']?['church_id'] ??
      me['member']?['church_id'];

  int? parsedChurchId;
  if (rawChurchId is int) {
    parsedChurchId = rawChurchId;
  } else if (rawChurchId is List &&
      rawChurchId.isNotEmpty &&
      rawChurchId[0] is int) {
    parsedChurchId = rawChurchId[0] as int;
  } else if (rawChurchId is String) {
    parsedChurchId = int.tryParse(rawChurchId);
  }

  final churchName =
      (church?['name'] ??
              church?['display_name'] ??
              me['church_name'] ??
              me['iglesia_actual'] ??
              me['iglesia_nombre'])
          as String?;

  final bool isDemoChurch = UserModel.isDefaultOrDemoChurchName(churchName);
  final bool isDefaultPlatformId =
      parsedChurchId == AppConfig.defaultPlatformChurchId &&
      (role == 'user' || role == null) &&
      (status == null || status == 'none' || status == 'draft');

  final bool hasGenuineChurchData =
      !isDemoChurch &&
      !isDefaultPlatformId &&
      ((parsedChurchId != null && parsedChurchId > 0) ||
          (church != null &&
              church.isNotEmpty &&
              (church['id'] != null || church['name'] != null)));

  final bool isPendingMembershipStatus =
      status == 'membership_pending' ||
      status == 'pending' ||
      status == 'waiting' ||
      status == 'in_review';

  if (role == 'platform_admin') return AppStage.platformAdmin;
  if (isPendingMembershipStatus &&
      role != 'member' &&
      role != 'church_admin' &&
      role != 'platform_admin') {
    return AppStage.waitingApproval;
  }
  if (role == 'church_admin') {
    return activeSubscription
        ? AppStage.adminHome
        : AppStage.churchPendingActivation;
  }
  if ((role == 'member' || status == 'approved') && activeSubscription) {
    return AppStage.memberHome;
  }
  if (status == 'change_pending') {
    return AppStage.memberHome;
  }

  // Si el usuario ya tiene congregación legítima vinculada en su perfil
  if (hasGenuineChurchData) {
    return AppStage.memberHome;
  }

  // Únicamente si el usuario no tiene ninguna iglesia seleccionada
  return AppStage.chooseChurch;
}
