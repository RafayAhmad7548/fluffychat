import 'package:fluffychat/utils/contacts_manager.dart';
import 'package:matrix/matrix.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

const _trustedHomeservers = {'fluxgrid.pk'};
const _trustedPrefix = 'whatsapp_';

bool _isTrustedForPhoneMatching(String matrixID) {
  return _trustedHomeservers.contains(matrixID.domain) &&
      (matrixID.localpart?.startsWith(_trustedPrefix) ?? false);
}

String? _lookupByPhone(String? value, ContactsManager contactsManager) {
  if (value == null || value.isEmpty) return null;
  try {
    final phone = PhoneNumber.parse(value, callerCountry: IsoCode.PK);
    if (!phone.isValid()) return null;
    return contactsManager.getContactDisplayname(phone.international);
  } on PhoneNumberException {
    return null;
  }
}

extension RoomContactExtension on Room {
  String getContactDisplayname(
    ContactsManager contactsManager, [
    MatrixLocalizations i18n = const MatrixDefaultLocalizations(),
  ]) {
    String? contactDisplayName;
    if (isDirectChat) {
      final bridgedUser = getParticipants(const [Membership.join])
          .where(
            (user) =>
                user.id != client.userID && _isTrustedForPhoneMatching(user.id),
          )
          .singleOrNull;
      if (bridgedUser != null) {
        contactDisplayName = contactsManager.getContactDisplayname(
          bridgedUser.id,
        );
      }
      contactDisplayName ??= contactsManager.getContactDisplayname(
        directChatMatrixID!,
      );
      if (contactDisplayName == null &&
          _isTrustedForPhoneMatching(directChatMatrixID!)) {
        contactDisplayName =
            _lookupByPhone(getLocalizedDisplayname(i18n), contactsManager) ??
            _lookupByPhone(bridgedUser?.displayName, contactsManager) ??
            _lookupByPhone(
              unsafeGetUserFromMemoryOrFallback(
                directChatMatrixID!,
              ).displayName,
              contactsManager,
            );
      }
    }
    return contactDisplayName ?? getLocalizedDisplayname(i18n);
  }
}

extension UserContactExtension on User {
  String getContactDisplayname(
    ContactsManager contactsManager, {
    MatrixLocalizations i18n = const MatrixDefaultLocalizations(),
  }) {
    var contactDisplayName = contactsManager.getContactDisplayname(id);
    if (contactDisplayName == null && _isTrustedForPhoneMatching(id)) {
      contactDisplayName = _lookupByPhone(displayName, contactsManager);
    }
    return contactDisplayName ?? calcDisplayname(i18n: i18n);
  }
}

extension ProfileContactExtension on Profile {
  String getContactDisplayname(ContactsManager contactsManager) {
    var contactDisplayName = contactsManager.getContactDisplayname(userId);
    if (contactDisplayName == null && _isTrustedForPhoneMatching(userId)) {
      contactDisplayName = _lookupByPhone(displayName, contactsManager);
    }
    return contactDisplayName ?? displayName ?? userId.localpart ?? userId;
  }
}
