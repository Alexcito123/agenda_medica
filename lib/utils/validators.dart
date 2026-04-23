/// Clase para validar diferentes tipos de datos
class Validators {
  /// Valida que un campo no esté vacío
  static String? validarCampoRequerido(String? valor, String nombreCampo) {
    if (valor == null || valor.trim().isEmpty) {
      return '$nombreCampo es requerido';
    }
    return null;
  }

  /// Valida un email
  static String? validarEmail(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El email es requerido';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(valor)) {
      return 'Ingrese un email válido';
    }

    return null;
  }

  /// Valida un número de teléfono
  static String? validarTelefono(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'El teléfono es requerido';
    }

    // Eliminar espacios y guiones
    final telefonoLimpio = valor.replaceAll(RegExp(r'[\s-]'), '');

    if (telefonoLimpio.length < 7 || telefonoLimpio.length > 15) {
      return 'Ingrese un teléfono válido (7-15 dígitos)';
    }

    if (!RegExp(r'^[0-9+]+$').hasMatch(telefonoLimpio)) {
      return 'El teléfono solo puede contener números';
    }

    return null;
  }

  /// Valida una cédula (formato personalizable según país)
  static String? validarCedula(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'La cédula es requerida';
    }

    // Eliminar espacios y guiones
    final cedulaLimpia = valor.replaceAll(RegExp(r'[\s-]'), '');

    if (cedulaLimpia.length < 6 || cedulaLimpia.length > 15) {
      return 'Ingrese una cédula válida';
    }

    if (!RegExp(r'^[0-9A-Za-z]+$').hasMatch(cedulaLimpia)) {
      return 'La cédula contiene caracteres inválidos';
    }

    return null;
  }

  /// Valida que la fecha no sea futura (para fecha de nacimiento)
  static String? validarFechaNacimiento(DateTime? fecha) {
    if (fecha == null) {
      return 'La fecha de nacimiento es requerida';
    }

    if (fecha.isAfter(DateTime.now())) {
      return 'La fecha de nacimiento no puede ser futura';
    }

    // Validar que la persona tenga al menos 1 año
    final unAnoAtras = DateTime.now().subtract(const Duration(days: 365));
    if (fecha.isAfter(unAnoAtras)) {
      return 'Fecha de nacimiento inválida';
    }

    return null;
  }

  /// Valida que la fecha de la cita sea futura
  static String? validarFechaCita(DateTime? fecha) {
    if (fecha == null) {
      return 'La fecha de la cita es requerida';
    }

    final ahora = DateTime.now();
    final fechaSinHora = DateTime(fecha.year, fecha.month, fecha.day);
    final hoySinHora = DateTime(ahora.year, ahora.month, ahora.day);

    if (fechaSinHora.isBefore(hoySinHora)) {
      return 'La fecha de la cita no puede ser pasada';
    }

    return null;
  }

  /// Valida que la hora de la cita sea válida
  static String? validarHoraCita(DateTime? fechaHora) {
    if (fechaHora == null) {
      return 'La hora de la cita es requerida';
    }

    final hora = fechaHora.hour;

    // Validar horario laboral (8 AM - 6 PM)
    if (hora < 8 || hora >= 18) {
      return 'La cita debe ser entre 8:00 AM y 6:00 PM';
    }

    // Si es hoy, validar que la hora sea futura
    final ahora = DateTime.now();
    if (fechaHora.year == ahora.year &&
        fechaHora.month == ahora.month &&
        fechaHora.day == ahora.day) {
      if (fechaHora.isBefore(ahora)) {
        return 'La hora de la cita debe ser futura';
      }
    }

    return null;
  }
}
