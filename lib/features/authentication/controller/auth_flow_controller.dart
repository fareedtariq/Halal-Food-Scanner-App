import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../product/controller/product_add_controller.dart';
import '../../product/controller/product_controller.dart';
import 'auth_flow_policy.dart';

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
          Get.find<ProductController>().toggleFavoriteAfterAuthentication();
        }
        break;
      case ProtectedAction.productSubmission:
        if (Get.isRegistered<ProductAddController>()) {
          await Get.find<ProductAddController>().submitAfterAuthentication();
        }
        break;
      case ProtectedAction.account:
        Get.toNamed(AppRoutes.account);
        break;
      case null:
        break;
    }
  }
}
