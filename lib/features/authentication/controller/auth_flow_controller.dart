import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../product/controller/product_add_controller.dart';
import '../../product/controller/product_controller.dart';
import 'auth_flow_policy.dart';
import '../../home/controller/history_controller.dart';
import '../../../services/backend_api_service.dart';

class AuthFlowController {
  static void requireAuthentication(AuthFlowRequest request) {
    Get.toNamed(AppRoutes.login, arguments: request.toArguments());
  }

  static AuthFlowRequest? requestFrom(Object? arguments) =>
      AuthFlowRequest.fromArguments(arguments);

  static Future<void> finishAuthentication({
    required UserCredential credential,
    required String phone,
    required AuthFlowRequest? request,
    required int authStackDepth,
  }) async {
    await _syncGuestHistory();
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
      case ProtectedAction.favorites:
        Get.offNamed(AppRoutes.favorites);
        break;
      case ProtectedAction.productSubmission:
        if (Get.isRegistered<ProductAddController>()) {
          await Get.find<ProductAddController>().submitAfterAuthentication();
        }
        break;
      case ProtectedAction.account:
        Get.offNamed(AppRoutes.account);
        break;
      case ProtectedAction.feedback:
        final payload = request?.payload;
        if (payload != null && Get.isRegistered<ProductController>()) {
          await Get.find<ProductController>().submitFeedback(
            payload['message']?.toString() ?? '',
          );
        }
        break;
      case null:
        break;
    }
  }

  static Future<void> _syncGuestHistory() async {
    if (!Get.isRegistered<HistoryController>()) return;
    try {
      await Get.find<HistoryController>().uploadGuestHistory();
    } on BackendApiException catch (error) {
      Get.snackbar(
        'History sync unavailable',
        error.message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FormatException {
      Get.snackbar(
        'History sync unavailable',
        'Saved scan history could not be read for upload.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
