import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/providers/shared_prefs_provider.dart';

/// Filter categories for the 56+ Listen Quran reciters screen.
enum ListenReciterCategory {
  all,
  haramain,
  classic,
  calm,
  favorites;

  String label({required bool isUrdu}) => switch (this) {
    all => isUrdu ? 'تمام' : 'All',
    haramain => isUrdu ? 'حرمین' : 'Haramain',
    classic => isUrdu ? 'کلاسک' : 'Classic',
    calm => isUrdu ? 'پُرسکون' : 'Calm',
    favorites => isUrdu ? 'پسندیدہ' : 'Favorites',
  };
}

/// Immutable metadata and verified CDN streaming endpoints for a Quran reciter.
@immutable
class ListenReciter {
  const ListenReciter({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.category,
    required this.serverBaseUrl,
    this.fallbackServerUrls = const <String>[],
    this.imageUrl = '',
    this.fallbackImageUrl = '',
    this.styleEn = 'Murattal',
    this.styleUr = 'مرتل',
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final ListenReciterCategory category;
  final String serverBaseUrl;
  final List<String> fallbackServerUrls;
  final String imageUrl;
  final String fallbackImageUrl;
  final String styleEn;
  final String styleUr;

  /// Verified 3-digit padded MP3 URL (`001.mp3` .. `114.mp3`).
  String surahAudioUrl(int surahNumber) =>
      _buildUrl(serverBaseUrl, surahNumber);

  /// Multi-tier deduplicated candidate stream chain:
  /// 1. Reciter primary server
  /// 2. Reciter secondary mirror(s) (if configured)
  /// 3. Global verified high-availability CDN mirrors
  List<String> candidateAudioUrls(int surahNumber) {
    final urls = <String>[
      surahAudioUrl(surahNumber),
      for (final mirror in fallbackServerUrls) _buildUrl(mirror, surahNumber),
      _buildUrl('https://server8.mp3quran.net/afs', surahNumber),
      _buildUrl(
        'https://download.quranicaudio.com/quran/mishaari_raashid_al_3afaasee',
        surahNumber,
      ),
    ];
    final seen = <String>{};
    return urls.where((u) => seen.add(u)).toList(growable: false);
  }

  static String _buildUrl(String baseUrl, int surahNumber) {
    final safe = surahNumber.clamp(1, 114);
    if (baseUrl.contains('cdn.islamic.network/quran/audio-surah')) {
      return '$baseUrl/$safe.mp3';
    }
    final padded = safe.toString().padLeft(3, '0');
    return '$baseUrl/$padded.mp3';
  }
}

/// Curated catalog of 56 verified global Qur'an reciters backed by official
/// `mp3quran.net` high-speed CDN servers (zero API key, complete 114 Surahs).
const List<ListenReciter> kListenRecitersCatalog = <ListenReciter>[
  // ── HARAMAIN (18) ──────────────────────────────────────────────────────────
  ListenReciter(
    id: 'alafasy',
    nameEn: 'Mishary Rashid Alafasy',
    nameAr: 'مشاري راشد العفاسي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server8.mp3quran.net/afs',
    imageUrl:
        'https://static.qurancdn.com/images/reciters/6/mishary-rashid-alafasy-profile.jpeg?v=1',
  ),
  ListenReciter(
    id: 'sudais',
    nameEn: 'Abdurrahman As-Sudais',
    nameAr: 'عبدالرحمن السديس',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server11.mp3quran.net/sds',
    imageUrl:
        'https://www.assabile.com/media/person/280x219/abdul-rahman-al-sudais.png',
  ),
  ListenReciter(
    id: 'shuraim',
    nameEn: 'Saud Ash-Shuraim',
    nameAr: 'سعود الشريم',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server7.mp3quran.net/shur',
    imageUrl: 'https://artwork.qurancentral.com/saud-al-shuraim.jpg',
  ),
  ListenReciter(
    id: 'maher',
    nameEn: 'Maher Al-Muaiqly',
    nameAr: 'ماهر المعيقلي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server12.mp3quran.net/maher',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/9/90/Maher_Al_Mueaqly.png',
  ),
  ListenReciter(
    id: 'yasser_dosari',
    nameEn: 'Yasser Al-Dosari',
    nameAr: 'ياسر الدوسري',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server11.mp3quran.net/yasser',
    imageUrl: 'https://artwork.qurancentral.com/yasser-al-dossari.jpg',
  ),
  ListenReciter(
    id: 'bandar_baleela',
    nameEn: 'Bandar Baleela',
    nameAr: 'بندر بليلة',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server6.mp3quran.net/balilah',
  ),
  ListenReciter(
    id: 'juhany',
    nameEn: 'Abdullah Awad Al-Juhany',
    nameAr: 'عبدالله عواد الجهني',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server13.mp3quran.net/jhn',
    imageUrl: 'https://artwork.qurancentral.com/abdullah-awad-al-juhani.jpg',
  ),
  ListenReciter(
    id: 'hudhaify',
    nameEn: 'Ali Al-Hudhaify',
    nameAr: 'علي بن عبدالرحمن الحذيفي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server9.mp3quran.net/hthfi',
    imageUrl:
        'https://artwork.qurancentral.com/ali-abdur-rahman-al-huthaify.jpg',
  ),
  ListenReciter(
    id: 'budair',
    nameEn: 'Salah Al-Budair',
    nameAr: 'صلاح البدير',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server6.mp3quran.net/s_bud',
    imageUrl: 'https://artwork.qurancentral.com/salah-al-budair.jpg',
  ),
  ListenReciter(
    id: 'qasim',
    nameEn: 'Abdul Muhsin Al-Qasim',
    nameAr: 'عبدالمحسن القاسم',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server8.mp3quran.net/qasm',
    imageUrl: 'https://artwork.qurancentral.com/abdul-muhsin-al-qasim.jpg',
  ),
  ListenReciter(
    id: 'saleh_taleb',
    nameEn: 'Saleh Al-Taleb',
    nameAr: 'صالح آل طالب',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server9.mp3quran.net/tlb',
    imageUrl: 'https://artwork.qurancentral.com/saleh-al-taleb.jpg',
  ),
  ListenReciter(
    id: 'khalid_ghamdi',
    nameEn: 'Khalid Al-Ghamdi',
    nameAr: 'خالد الغامدي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server6.mp3quran.net/ghamdi',
    imageUrl: 'https://artwork.qurancentral.com/khalid-al-ghamdi.jpg',
  ),
  ListenReciter(
    id: 'ali_jaber',
    nameEn: 'Ali Jaber',
    nameAr: 'علي جابر',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server11.mp3quran.net/a_jbr',
  ),
  ListenReciter(
    id: 'muhammad_ayyub',
    nameEn: 'Muhammad Ayyub',
    nameAr: 'محمد أيوب',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server8.mp3quran.net/ayyub',
    imageUrl: 'https://artwork.qurancentral.com/muhammad-ayyub.jpg',
  ),
  ListenReciter(
    id: 'abdullah_khayat',
    nameEn: 'Abdullah Khayat',
    nameAr: 'عبدالله خياط',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server12.mp3quran.net/kyat',
  ),
  ListenReciter(
    id: 'thubaiti',
    nameEn: 'Abdulbari Al-Thubaiti',
    nameAr: 'عبدالباري الثبيتي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server6.mp3quran.net/thubti',
  ),
  ListenReciter(
    id: 'badr_turki',
    nameEn: 'Badr Al-Turki',
    nameAr: 'بدر التركي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server10.mp3quran.net/bader/Rewayat-Hafs-A-n-Assem',
  ),
  ListenReciter(
    id: 'ahmad_hudhaify',
    nameEn: 'Ahmad Al-Hudhaify',
    nameAr: 'أحمد الحذيفي',
    category: ListenReciterCategory.haramain,
    serverBaseUrl: 'https://server8.mp3quran.net/ahmad_huth',
  ),

  // ── CLASSIC MASTERS (20) ───────────────────────────────────────────────────
  ListenReciter(
    id: 'abdulbasit_murattal',
    nameEn: 'Abdul Basit Abdus Samad',
    nameAr: 'عبدالباسط عبدالصمد',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server7.mp3quran.net/basit',
    imageUrl:
        'https://static.qurancdn.com/images/reciters/1/abdelbasset-profile.jpeg',
  ),
  ListenReciter(
    id: 'abdulbasit_mujawwad',
    nameEn: 'Abdul Basit (Mujawwad)',
    nameAr: 'عبدالباسط عبدالصمد — مجود',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server7.mp3quran.net/basit/Almusshaf-Al-Mojawwad',
    imageUrl:
        'https://i1.sndcdn.com/artworks-uxNTGLCV3g9UzJto-lBaJkw-t500x500.jpg',
    styleEn: 'Mujawwad',
    styleUr: 'مجود',
  ),
  ListenReciter(
    id: 'minshawi_murattal',
    nameEn: 'Mohamed Siddiq El-Minshawi',
    nameAr: 'محمد صديق المنشاوي',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server10.mp3quran.net/minsh',
    imageUrl: 'https://artwork.qurancentral.com/muhammad-siddiq-al-minshawi.jpg',
  ),
  ListenReciter(
    id: 'minshawi_mujawwad',
    nameEn: 'El-Minshawi (Mujawwad)',
    nameAr: 'محمد صديق المنشاوي — مجود',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server10.mp3quran.net/minsh/Almusshaf-Al-Mojawwad',
    imageUrl: 'https://artwork.qurancentral.com/muhammad-siddiq-al-minshawi.jpg',
    styleEn: 'Mujawwad',
    styleUr: 'مجود',
  ),
  ListenReciter(
    id: 'husary_murattal',
    nameEn: 'Mahmoud Khalil Al-Husary',
    nameAr: 'محمود خليل الحصري',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server13.mp3quran.net/husr',
    imageUrl: 'https://artwork.qurancentral.com/mahmoud-khalil-al-husary.jpg',
  ),
  ListenReciter(
    id: 'husary_mujawwad',
    nameEn: 'Al-Husary (Mujawwad)',
    nameAr: 'محمود خليل الحصري — مجود',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server13.mp3quran.net/husr/Almusshaf-Al-Mojawwad',
    imageUrl: 'https://artwork.qurancentral.com/mahmoud-khalil-al-husary.jpg',
    styleEn: 'Mujawwad',
    styleUr: 'مجود',
  ),
  ListenReciter(
    id: 'banna',
    nameEn: 'Mahmoud Ali Al-Banna',
    nameAr: 'محمود علي البنا',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server8.mp3quran.net/bna',
    imageUrl: 'https://artwork.qurancentral.com/mahmoud-ali-al-banna.jpg',
  ),
  ListenReciter(
    id: 'mustafa_ismail',
    nameEn: 'Mustafa Ismail',
    nameAr: 'مصطفى إسماعيل',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server8.mp3quran.net/mustafa',
    imageUrl: 'https://artwork.qurancentral.com/mustafa-ismail.jpg',
  ),
  ListenReciter(
    id: 'tablawi',
    nameEn: 'Muhammad Al-Tablawi',
    nameAr: 'محمد محمود الطبلاوي',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server12.mp3quran.net/tblawi',
  ),
  ListenReciter(
    id: 'saad_ghamdi',
    nameEn: 'Saad Al-Ghamdi',
    nameAr: 'سعد الغامدي',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server7.mp3quran.net/s_gmd',
    imageUrl: 'https://artwork.qurancentral.com/saad-al-ghamdi.jpg',
  ),
  ListenReciter(
    id: 'shatri',
    nameEn: 'Abu Bakr Ash-Shatri',
    nameAr: 'أبو بكر الشاطري',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server11.mp3quran.net/shatri',
    imageUrl: 'https://artwork.qurancentral.com/abu-bakr-al-shatri.jpg',
  ),
  ListenReciter(
    id: 'ajmy',
    nameEn: 'Ahmed ibn Ali Al-Ajmy',
    nameAr: 'أحمد بن علي العجمي',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server10.mp3quran.net/ajm',
    imageUrl: 'https://artwork.qurancentral.com/ahmed-al-ajmi.jpg',
  ),
  ListenReciter(
    id: 'hani_rifai',
    nameEn: 'Hani Ar-Rifai',
    nameAr: 'هاني الرفاعي',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server8.mp3quran.net/hani',
    imageUrl: 'https://artwork.qurancentral.com/hani-ar-rifai.jpg',
  ),
  ListenReciter(
    id: 'basfar',
    nameEn: 'Abdullah Basfar',
    nameAr: 'عبدالله بصفر',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server6.mp3quran.net/bsfr',
    imageUrl: 'https://artwork.qurancentral.com/abdullah-basfar.jpg',
  ),
  ListenReciter(
    id: 'jibreel',
    nameEn: 'Muhammad Jibreel',
    nameAr: 'محمد جبريل',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server8.mp3quran.net/jbrl',
    imageUrl: 'https://artwork.qurancentral.com/muhammad-jibreel.jpg',
  ),
  ListenReciter(
    id: 'ibrahim_akhdar',
    nameEn: 'Ibrahim Al-Akhdar',
    nameAr: 'إبراهيم الأخضر',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server6.mp3quran.net/akdr',
    imageUrl: 'https://artwork.qurancentral.com/ibrahim-al-akhdar.jpg',
  ),
  ListenReciter(
    id: 'luhaidan',
    nameEn: 'Muhammad Al-Luhaidan',
    nameAr: 'محمد اللحيدان',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server8.mp3quran.net/lhdan',
    imageUrl: 'https://artwork.qurancentral.com/muhammad-al-luhaidan.jpg',
  ),
  ListenReciter(
    id: 'sayegh',
    nameEn: 'Tawfiq Al-Sayegh',
    nameAr: 'توفيق الصايغ',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server6.mp3quran.net/twfeeq',
    imageUrl: 'https://artwork.qurancentral.com/tawfeeq-as-sayegh.jpg',
  ),
  ListenReciter(
    id: 'sufi',
    nameEn: 'Abdul Rashid Sufi',
    nameAr: 'عبدالرشيد صوفي',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server16.mp3quran.net/soufi/Rewayat-Hafs-A-n-Assem',
  ),
  ListenReciter(
    id: 'matrood',
    nameEn: 'Abdullah Al-Matrood',
    nameAr: 'عبدالله المطرود',
    category: ListenReciterCategory.classic,
    serverBaseUrl: 'https://server8.mp3quran.net/mtrod',
  ),

  // ── CALM & HEART-TOUCHING (18) ─────────────────────────────────────────────
  ListenReciter(
    id: 'abdulwali_arkani',
    nameEn: 'Abdul Wali Al-Arkani',
    nameAr: 'عبد الولي الأركاني',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server6.mp3quran.net/arkani',
    imageUrl: 'https://artwork.qurancentral.com/abdul-wali-al-arkani.jpg',
  ),
  ListenReciter(
    id: 'nasser_qatami',
    nameEn: 'Nasser Al-Qatami',
    nameAr: 'ناصر القطامي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server6.mp3quran.net/qtm',
    imageUrl: 'https://artwork.qurancentral.com/nasser-al-qatami.jpg',
  ),
  ListenReciter(
    id: 'khalid_jaleel',
    nameEn: 'Khalid Al-Jaleel',
    nameAr: 'خالد الجليل',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server10.mp3quran.net/jleel',
    imageUrl: 'https://artwork.qurancentral.com/khalid-al-jalil.jpg',
  ),
  ListenReciter(
    id: 'raad_kurdi',
    nameEn: 'Raad Mohammad Al-Kurdi',
    nameAr: 'رعد محمد الكردي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server6.mp3quran.net/kurdi',
    imageUrl: 'https://artwork.qurancentral.com/raad-mohammad-al-kurdi.jpg',
  ),
  ListenReciter(
    id: 'hazza_balushi',
    nameEn: 'Hazza Al-Balushi',
    nameAr: 'هزاع البلوشي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server11.mp3quran.net/hazza',
    imageUrl: 'https://artwork.qurancentral.com/hazza-al-balushi.jpg',
  ),
  ListenReciter(
    id: 'islam_sobhi',
    nameEn: 'Islam Sobhi',
    nameAr: 'إسلام صبحي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server14.mp3quran.net/islam/Rewayat-Hafs-A-n-Assem',
    imageUrl: 'https://artwork.qurancentral.com/islam-sobhi.jpg',
  ),
  ListenReciter(
    id: 'idris_abkar',
    nameEn: 'Idris Abkar',
    nameAr: 'إدريس أبكر',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server6.mp3quran.net/abkr',
  ),
  ListenReciter(
    id: 'fares_abbad',
    nameEn: 'Fares Abbad',
    nameAr: 'فارس عباد',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server8.mp3quran.net/frs_a',
    imageUrl: 'https://artwork.qurancentral.com/fares-abbad.jpg',
  ),
  ListenReciter(
    id: 'wadi_yamani',
    nameEn: 'Wadi Al-Yamani',
    nameAr: 'وديع اليمني',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server6.mp3quran.net/wdee3',
    imageUrl: 'https://artwork.qurancentral.com/wadee-hammadi-al-yamani.jpg',
  ),
  ListenReciter(
    id: 'ahmad_nufais',
    nameEn: 'Ahmad Al-Nufais',
    nameAr: 'أحمد النفيس',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server16.mp3quran.net/nufais/Rewayat-Hafs-A-n-Assem',
  ),
  ListenReciter(
    id: 'omar_qazabri',
    nameEn: 'Omar Al-Qazabri',
    nameAr: 'عمر القزابري',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server9.mp3quran.net/omar_warsh',
    styleEn: 'Warsh',
    styleUr: 'ورش',
  ),
  ListenReciter(
    id: 'noreen',
    nameEn: 'Noreen Muhammad Siddiq',
    nameAr: 'نورين محمد صديق',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server16.mp3quran.net/nourin_siddig/Rewayat-Aldori-A-n-Abi-Amr',
    styleEn: 'Al-Duri',
    styleUr: 'الدوري',
  ),
  ListenReciter(
    id: 'khalifa_tunaiji',
    nameEn: 'Khalifa Al-Tunaiji',
    nameAr: 'خليفة الطنيجي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server12.mp3quran.net/tnjy',
    imageUrl: 'https://artwork.qurancentral.com/khalifa-al-tunaiji.jpg',
  ),
  ListenReciter(
    id: 'salah_bukhatir',
    nameEn: 'Salah Bukhatir',
    nameAr: 'صلاح بو خاطر',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server8.mp3quran.net/bu_khtr',
    imageUrl: 'https://artwork.qurancentral.com/salah-bukhatir.jpg',
  ),
  ListenReciter(
    id: 'abdulrahman_ossi',
    nameEn: 'Abdulrahman Al-Ossi',
    nameAr: 'عبدالرحمن العوسي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server6.mp3quran.net/aloosi',
  ),
  ListenReciter(
    id: 'mansoor_salmi',
    nameEn: 'Mansoor Al-Salmi',
    nameAr: 'منصور السالمي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server14.mp3quran.net/mansor',
  ),
  ListenReciter(
    id: 'youssef_noah',
    nameEn: 'Yusuf Bin Noah Ahmad',
    nameAr: 'يوسف بن نوح أحمد',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://server8.mp3quran.net/noah',
  ),
  ListenReciter(
    id: 'sadaqat_ali',
    nameEn: 'Qari Syed Sadaqat Ali',
    nameAr: 'قاري سيد صداقت علي',
    category: ListenReciterCategory.calm,
    serverBaseUrl: 'https://download.quranicaudio.com/quran/sadaqat_ali',
    fallbackServerUrls: [
      'https://cdn.islamic.network/quran/audio-surah/128/ar.sadaqatali',
    ],
    imageUrl:
        'https://yt3.googleusercontent.com/ytc/AIf8zZS_XGJte6U5_jES4rfUmn5jsUdppKqcoh6VDEPu=s900-c-k-c0x00ffffff-no-rj',
  ),
];

ListenReciter findListenReciterById(String? id) {
  if (id == null || id.isEmpty) return kListenRecitersCatalog.first;
  return kListenRecitersCatalog.firstWhere(
    (r) => r.id == id,
    orElse: () => kListenRecitersCatalog.first,
  );
}

/// Persisted active reciter for Listen Quran.
final listenSelectedReciterProvider =
    NotifierProvider<ListenSelectedReciterNotifier, ListenReciter>(
      ListenSelectedReciterNotifier.new,
    );

class ListenSelectedReciterNotifier extends Notifier<ListenReciter> {
  static const _prefKey = 'listen_selected_reciter_id_v1';

  @override
  ListenReciter build() {
    try {
      final saved = ref.watch(sharedPreferencesProvider).getString(_prefKey);
      return findListenReciterById(saved);
    } catch (_) {
      return kListenRecitersCatalog.first;
    }
  }

  Future<void> select(ListenReciter reciter) async {
    state = reciter;
    try {
      await ref.read(sharedPreferencesProvider).setString(_prefKey, reciter.id);
    } catch (_) {}
  }
}

/// Persisted favorite reciter IDs for the Favorites tab in Choose Reciter.
final listenFavoriteRecitersProvider =
    NotifierProvider<ListenFavoriteRecitersNotifier, Set<String>>(
      ListenFavoriteRecitersNotifier.new,
    );

class ListenFavoriteRecitersNotifier extends Notifier<Set<String>> {
  static const _prefKey = 'listen_favorite_reciter_ids_v1';

  @override
  Set<String> build() {
    try {
      final list =
          ref.watch(sharedPreferencesProvider).getStringList(_prefKey) ??
          const <String>[];
      return list.toSet();
    } catch (_) {
      return const <String>{};
    }
  }

  Future<void> toggle(String reciterId) async {
    final next = Set<String>.from(state);
    if (next.contains(reciterId)) {
      next.remove(reciterId);
    } else {
      next.add(reciterId);
    }
    state = next;
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setStringList(_prefKey, next.toList());
    } catch (_) {}
  }
}

