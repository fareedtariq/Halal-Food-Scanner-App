import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../product/controller/product_controller.dart';
import 'auth_flow_policy.dart';

class AuthFlowController {
  static bool _authenticationAttemptInProgress = false;
  static bool _authenticationFinished = false;

  static void requireAuthentication(AuthFlowRequest request) {
    resetAuthenticationAttempt();
    Get.toNamed(AppRoutes.login, arguments: request.toArguments());
  }

  static bool beginAuthenticationAttempt() {
    if (_authenticationAttemptInProgress || _authenticationFinished) {
      return false;
    }
    _authenticationAttemptInProgress = true;
    return true;
  }

  static void failAuthenticationAttempt() {
    _authenticationAttemptInProgress = false;
  }

  static void resetAuthenticationAttempt() {
    _authenticationAttemptInProgress = false;
    _authenticationFinished = false;
  }

  static AuthFlowRequest? requestFrom(Object? arguments) =>
      AuthFlowRequest.fromArguments(arguments);

  static Future<void> finishAuthentication({
    required UserCredential credential,
    required String phone,
    required AuthFlowRequest? request,
    required int authStackDepth,
  }) async {
    _authenticationAttemptInProgress = false;
    _authenticationFinished = true;
    if (AuthFlowPolicy.shouldCreateProfile(
      credential.additionalUserInfo?.isNewUser,
    )) {
      Get.toNamed(
        AppRoutes.profile,
        arguments: {
          ...?request?.toArguments(phone: phone),
          'phone': phone,
          'authStackDepth': authStackDepth,
        },
      );
      return;
    }

    await completeProtectedAction(
      request: request,
      authStackDepth: authStackDepth,
    );
  }

  static Future<void> completeProtectedAction({
    required AuthFlowRequest? request,
    required int authStackDepth,
    bool completingProfile = false,
  }) async {
    final routesToPop = authStackDepth + (completingProfile ? 1 : 0);
    for (var index = 0; index < routesToPop; index++) {
      final navigator = Get.key.currentState;
      if (navigator?.canPop() ?? false) navigator!.pop<void>();
    }

    switch (request?.action) {
      case ProtectedAction.favorite:
        if (Get.isRegistered<ProductController>()) {
          await Get.find<ProductController>()
              .toggleFavoriteAfterAuthentication();
        }
        break;
      case ProtectedAction.productSubmission:
        Get.snackbar(
          'Submission unavailable',
          'Product submission is not available yet.',
          snackPosition: SnackPosition.BOTTOM,
        );
        break;
      case ProtectedAction.favorites:
        Get.toNamed(AppRoutes.favorites);
        break;
      case ProtectedAction.account:
        Get.offNamed(AppRoutes.account);
        break;
      case null:
        break;
    }
  }
}
