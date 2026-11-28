import 'package:featherwell_flutter_app/state/session.dart';
import 'package:featherwell_flutter_app/ui/screens/settings/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

ApiUser _user({String? email, String? displayName}) => ApiUser(
      id: 'u1',
      username: 'JollyKestrel3974',
      isAnonymous: false,
      provider: 'google',
      email: email,
      displayName: displayName,
    );

void main() {
  test('the profile name is the title and the email sits below it', () {
    expect(accountIdentity(_user(email: 'kds@example.com', displayName: 'KDS Group')), ('KDS Group', 'kds@example.com'));
  });

  test('without a profile name the email shows once, never twice', () {
    expect(accountIdentity(_user(email: 'kds@example.com')), ('kds@example.com', null));
    expect(accountIdentity(_user(email: 'kds@example.com', displayName: '  ')), ('kds@example.com', null));
  });

  test('with neither, the leaderboard name stands in', () {
    expect(accountIdentity(_user()), ('JollyKestrel3974', null));
  });
}
