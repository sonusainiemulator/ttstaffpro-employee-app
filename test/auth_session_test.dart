import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nb_utils/nb_utils.dart';
import 'package:open_core_hr/api/network_utils.dart';
import 'package:open_core_hr/utils/app_constants.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initialize();
    await setValue(isLoggedInPref, true);
    await setValue(tokenPref, 'saved-session-token');
  });

  test('401 responses keep the saved local login session by default', () async {
    final response = http.Response(
      '{}',
      401,
      request: http.Request('GET', Uri.parse('https://example.test/profile')),
    );

    await expectLater(
      handleResponse(response),
      throwsA(equals('Please login again')),
    );

    expect(getBoolAsync(isLoggedInPref), isTrue);
    expect(getStringAsync(tokenPref), 'saved-session-token');
  });
}