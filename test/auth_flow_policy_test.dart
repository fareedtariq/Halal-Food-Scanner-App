import 'package:flutter_test/flutter_test.dart';
import 'package:halal_scanner/features/authentication/controller/auth_flow_policy.dart';

void main() {
  test('protected favorites destination survives authentication arguments', () {
    const request = AuthFlowRequest(
      action: ProtectedAction.favorites,
      payload: {'source': 'profile'},
    );

    final restored = AuthFlowRequest.fromArguments(request.toArguments());

    expect(restored?.action, ProtectedAction.favorites);
    expect(restored?.payload, {'source': 'profile'});
  });
}
