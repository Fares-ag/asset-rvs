import 'package:inventory_clean/models/item_model.dart';
import 'package:inventory_clean/export_file_web.dart' if (dart.library.io) 'package:inventory_clean/export_file_stub.dart' as export_file;

/// Export current user's items to CSV (web: download; other platforms: throws).
Future<void> exportItemsToCsv(List<ItemModel> items) async {
  final sb = StringBuffer();
  sb.writeln('id,name,category,type,status,condition,location,tagged,writtenOff,date,qrCodeId');
  for (final i in items) {
    sb.writeln([
      i.id,
      _escapeCsv(i.name),
      _escapeCsv(i.category),
      i.itemType.name,
      i.status ?? '',
      i.condition ?? '',
      i.location ?? '',
      i.isTagged,
      i.isWrittenOff,
      i.date,
      i.qrCodeId ?? '',
    ].join(','));
  }
  await export_file.downloadTextFile(
    'my_assets_${DateTime.now().millisecondsSinceEpoch}.csv',
    'text/csv',
    sb.toString(),
  );
}

String _escapeCsv(String s) {
  if (s.contains(',') || s.contains('"') || s.contains('\n')) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}
