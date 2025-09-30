// Clear UI preference to default to old design
import 'package:megaplug/config/clients/storage/storage_client.dart';

void clearUIPreference() {
  // Clear the UI version preference to default to old design
  StorageClient().save(StorageClientKeys.uiVersion, 'v1');
  print('UI preference cleared - app will use old design (MegaPlug)');
}

void main() {
  clearUIPreference();
}
