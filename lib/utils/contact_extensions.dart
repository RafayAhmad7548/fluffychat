import 'package:fluffychat/utils/contacts_manager.dart';
import 'package:matrix/matrix.dart';

extension RoomContactExtension on Room {
  String getContactDisplayname(
    ContactsManager contactsManager, [
    MatrixLocalizations i18n = const MatrixDefaultLocalizations(),
  ]) {
    String? contactDisplayName;
    if (isDirectChat) {
      contactDisplayName = contactsManager.getContactDisplayname(
        directChatMatrixID!,
      );
    }
    return contactDisplayName ?? getLocalizedDisplayname(i18n);
  }
}

extension UserContactExtension on User {
  String getContactDisplayname(
    ContactsManager contactsManager, {
    MatrixLocalizations i18n = const MatrixDefaultLocalizations(),
  }) {
    return contactsManager.getContactDisplayname(id) ??
        calcDisplayname(i18n: i18n);
  }
}

extension ProfileContactExtension on Profile {
  String getContactDisplayname(ContactsManager contactsManager) {
    return contactsManager.getContactDisplayname(userId) ??
        displayName ??
        userId.localpart ??
        userId;
  }
}
