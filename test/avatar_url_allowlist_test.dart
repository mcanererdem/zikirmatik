import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/avatar_url_allowlist.dart';

void main() {
  const allowed =
      'https://tkhdemvsbzjiofgpnbcn.supabase.co/storage/v1/object/public/avatars/avatar_1.jpg';

  test('allows only https avatars on the project host and bucket', () {
    expect(AvatarUrlAllowlist.isAllowed(allowed), isTrue);
    expect(AvatarUrlAllowlist.sanitize(allowed), allowed);
    expect(AvatarUrlAllowlist.objectName(allowed), 'avatar_1.jpg');
  });

  test('rejects other hosts, schemes, and buckets', () {
    expect(
      AvatarUrlAllowlist.isAllowed(
        'http://tkhdemvsbzjiofgpnbcn.supabase.co/storage/v1/object/public/avatars/a.jpg',
      ),
      isFalse,
    );
    expect(
      AvatarUrlAllowlist.isAllowed(
        'https://evil.example/storage/v1/object/public/avatars/a.jpg',
      ),
      isFalse,
    );
    expect(
      AvatarUrlAllowlist.isAllowed(
        'https://tkhdemvsbzjiofgpnbcn.supabase.co/storage/v1/object/public/other/a.jpg',
      ),
      isFalse,
    );
    expect(
      AvatarUrlAllowlist.isAllowed(
        'https://user:pass@tkhdemvsbzjiofgpnbcn.supabase.co/storage/v1/object/public/avatars/a.jpg',
      ),
      isFalse,
    );
    expect(AvatarUrlAllowlist.sanitize('file:///data/avatar.jpg'), isNull);
    expect(AvatarUrlAllowlist.objectName('https://cdn.example/a.jpg'), isNull);
  });
}
