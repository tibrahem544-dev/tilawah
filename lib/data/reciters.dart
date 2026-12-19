/// Ayah-by-ayah recitation sources.
///
/// Every file is a single ayah from the EveryAyah archive, whose naming scheme
/// is SSSAAA.mp3 (surah and ayah zero-padded to three digits), served from
/// https://everyayah.com/data/`<folder>`/.
class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.folder,
    required this.note,
  });

  final String id;
  final String name;
  final String folder;
  final String note;

  String urlFor(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$folder/$s$a.mp3';
  }
}

const List<Reciter> reciters = <Reciter>[
  Reciter(
    id: 'husary',
    name: 'محمود خليل الحصري',
    folder: 'Husary_128kbps',
    note: 'مرتل',
  ),
  Reciter(
    id: 'husary_muallim',
    name: 'الحصري — المُعلِّم',
    folder: 'Husary_Muallim_128kbps',
    note: 'تلاوة تعليمية',
  ),
  Reciter(
    id: 'minshawi',
    name: 'محمد صديق المنشاوي',
    folder: 'Minshawy_Murattal_128kbps',
    note: 'مرتل',
  ),
];

Reciter reciterById(String? id) =>
    reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);
