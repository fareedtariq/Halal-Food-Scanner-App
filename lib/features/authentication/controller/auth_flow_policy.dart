enum ProtectedAction {
  favorite,
  favorites,
  productSubmission,
  account,
  feedback,
}

class AuthFlowRequest {
  const AuthFlowRequest({required this.action, this.payload});

  final ProtectedAction action;
  final Map<String, dynamic>? payload;

  Map<String, dynamic> toArguments({String? phone}) => {
    'authAction': action.name,
    if (payload != null) 'authPayload': payload,
    if (phone != null) 'phone': phone,
  };

  static AuthFlowRequest? fromArguments(Object? arguments) {
    if (arguments is! Map) return null;
    final actionName = arguments['authAction'];
    for (final action in ProtectedAction.values) {
      if (action.name == actionName) {
        final payload = arguments['authPayload'];
        return AuthFlowRequest(
          action: action,
          payload: payload is Map ? Map<String, dynamic>.from(payload) : null,
        );
      }
    }
    return null;
  }
}

class AuthFlowPolicy {
  static bool shouldShowOnboarding(bool hasCompletedOnboarding) =>
      !hasCompletedOnboarding;

  static bool shouldCreateProfile(bool? isNewUser) => isNewUser == true;

  static List<String> splitOtpDigits(String input, {int length = 6}) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    return List.generate(
      length,
      (index) => index < digits.length ? digits[index] : '',
    );
  }

  static String? normalizePhone({
    required String countryCode,
    required String localNumber,
  }) {
    final countryDigits = countryCode.replaceAll(RegExp(r'\D'), '');
    var localDigits = localNumber.replaceAll(RegExp(r'\D'), '');
    localDigits = localDigits.replaceFirst(RegExp(r'^0+'), '');

    final fullNumber = '+$countryDigits$localDigits';
    if (!RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(fullNumber)) return null;
    return fullNumber;
  }
}
