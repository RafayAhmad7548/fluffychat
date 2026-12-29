import 'package:fluffychat/utils/contacts_manager.dart';
import 'package:matrix/matrix.dart';

extension ContactExtension on Room {
  
  String getContactDisplayname(
    ContactsManager contactsManager,
    [MatrixLocalizations i18n = const MatrixDefaultLocalizations()]
  ) {
    String? contactDisplayName;
    if (isDirectChat) {
      contactDisplayName = contactsManager
        .getContactDisplayname(directChatMatrixID!);
    }
    return contactDisplayName 
      ?? getLocalizedDisplayname(i18n);
  }

}
