class InitialsUtil {
  InitialsUtil._();

  static String fromName(String? fullName, {String fallback = 'U'}) {
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) return fallback;

    final parts =
        trimmed.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return fallback;

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
