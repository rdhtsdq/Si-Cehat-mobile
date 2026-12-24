import 'models/child_education_models.dart';

class ChildSugarCatalog {
  const ChildSugarCatalog._();

  static const List<SugarChallenge> challenges = [
    SugarChallenge(
      id: 's1',
      prompt: 'Sehabis bermain, minuman mana yang paling segar tanpa gula tambahan?',
      optionA: SugarOption(
        label: 'Air Putih Dingin',
        emoji: '💧',
        sugarSpoons: 0,
        detail: '0 sendok gula · Menghilangkan haus seketika',
      ),
      optionB: SugarOption(
        label: 'Soda Manis Kaleng',
        emoji: '🥤',
        sugarSpoons: 8,
        detail: '± 8 sendok teh gula dalam 1 kaleng',
      ),
      healthierIndex: 0,
      explanation: 'Air putih punya 0 gula dan membantu tubuh tetap bugar setelah bermain!',
    ),
    SugarChallenge(
      id: 's2',
      prompt: 'Mana yang masih punya serat buah utuh dan lebih sedikit gula tambahan?',
      optionA: SugarOption(
        label: 'Minuman Rasa Jeruk Kotak',
        emoji: '🧃',
        sugarSpoons: 5,
        detail: '± 5 sendok teh gula, tanpa serat utuh',
      ),
      optionB: SugarOption(
        label: 'Jeruk Kupas Segar',
        emoji: '🍊',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Kaya serat & vitamin C',
      ),
      healthierIndex: 1,
      explanation: 'Buah jeruk utuh punya serat alami yang membantu tubuh menyerap energi perlahan.',
    ),
    SugarChallenge(
      id: 's3',
      prompt: 'Di meja sarapan, pilihan susu mana yang tanpa gula tambahan?',
      optionA: SugarOption(
        label: 'Susu Tawar (Plain)',
        emoji: '🥛',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Hanya laktosa alami susu',
      ),
      optionB: SugarOption(
        label: 'Susu Cokelat Kemasan',
        emoji: '🍫',
        sugarSpoons: 4,
        detail: '± 4 sendok teh gula tambahan per kotak',
      ),
      healthierIndex: 0,
      explanation: 'Susu tawar memberi kalsium dan protein tanpa tambahan gula berlebih.',
    ),
    SugarChallenge(
      id: 's4',
      prompt: 'Kalau ingin minum teh bersama keluarga, mana yang lebih ramah gula?',
      optionA: SugarOption(
        label: 'Es Teh Sirup + Jeli Manis',
        emoji: '🧋',
        sugarSpoons: 7,
        detail: '± 7 sendok teh gula dari sirup dan jeli',
      ),
      optionB: SugarOption(
        label: 'Teh Tawar + Irisan Lemon',
        emoji: '🍋',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Segar beraroma lemon',
      ),
      healthierIndex: 1,
      explanation: 'Menambahkan irisan lemon atau daun mint bikin minuman segar tanpa perlu sirup manis!',
    ),
    SugarChallenge(
      id: 's5',
      prompt: 'Camilan sore mana yang bikin kenyang lebih lama dengan serat alami?',
      optionA: SugarOption(
        label: 'Potongan Pepaya & Pisang',
        emoji: '🍌',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Manis alami + serat',
      ),
      optionB: SugarOption(
        label: 'Biskuit Krim Manis (4 keping)',
        emoji: '🍪',
        sugarSpoons: 4,
        detail: '± 4 sendok teh gula + lemak jenuh',
      ),
      healthierIndex: 0,
      explanation: 'Buah segar adalah camilan manis alami yang ramah bagi tubuh.',
    ),
    SugarChallenge(
      id: 's6',
      prompt: 'Saat ingin air beraroma segar, pilihan mana yang bebas gula tambahan?',
      optionA: SugarOption(
        label: 'Sirup Melon',
        emoji: '🍈',
        sugarSpoons: 6,
        detail: '± 6 sendok teh gula per gelas',
      ),
      optionB: SugarOption(
        label: 'Air Putih + Daun Mint',
        emoji: '🌿',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Aroma sejuk alami',
      ),
      healthierIndex: 1,
      explanation: 'Air wangi dengan daun mint atau irisan buah terasa segar tanpa tambahan sirup.',
    ),
    SugarChallenge(
      id: 's7',
      prompt: 'Mana topping roti isi yang lebih banyak serat dan lebih sedikit gula?',
      optionA: SugarOption(
        label: 'Irisan Tomat & Telur',
        emoji: '🍅',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Protein & serat',
      ),
      optionB: SugarOption(
        label: 'Saus Tomat Manis + Selai',
        emoji: '🍯',
        sugarSpoons: 3.5,
        detail: '± 3,5 sendok teh gula tambahan',
      ),
      healthierIndex: 0,
      explanation: 'Saus kemasan sering memakai gula tambahan, sedangkan tomat segar bebas gula tambahan.',
    ),
    SugarChallenge(
      id: 's8',
      prompt: 'Untuk pencuci mulut setelah makan siang, mana yang lebih berserat?',
      optionA: SugarOption(
        label: 'Es Krim Cokelat Cup',
        emoji: '🍨',
        sugarSpoons: 5,
        detail: '± 5 sendok teh gula per cup',
      ),
      optionB: SugarOption(
        label: 'Jambu Biji Potong',
        emoji: '🍐',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Kaya vitamin C',
      ),
      healthierIndex: 1,
      explanation: 'Buah potong memberi rasa manis alami sekaligus vitamin dan serat.',
    ),
    SugarChallenge(
      id: 's9',
      prompt: 'Mana camilan gurih yang lebih rendah garam (natrium)?',
      optionA: SugarOption(
        label: 'Jagung Rebus Hangat',
        emoji: '🌽',
        sugarSpoons: 0,
        detail: 'Rendah garam · Sumber karbohidrat & serat',
      ),
      optionB: SugarOption(
        label: 'Keripik Asin Kemasan',
        emoji: '🥨',
        sugarSpoons: 0.5,
        detail: 'Tinggi garam/natrium dan lemak',
      ),
      healthierIndex: 0,
      explanation: 'Jagung rebus lebih mengenyangkan dan tidak setinggi keripik dalam kadar garam.',
    ),
    SugarChallenge(
      id: 's10',
      prompt: 'Jika haus di sekolah, mana kebiasaan paling sehat?',
      optionA: SugarOption(
        label: 'Bawa Botol Air Putih Isi Ulang',
        emoji: '🫗',
        sugarSpoons: 0,
        detail: '0 gula · Hemat dan segar sepanjang hari',
      ),
      optionB: SugarOption(
        label: 'Beli Teh Manis Botol Besar',
        emoji: '🧋',
        sugarSpoons: 6,
        detail: '± 6 sendok teh gula per botol',
      ),
      healthierIndex: 0,
      explanation: 'Membawa botol air putih isi ulang memudahkan kita minum cukup air setiap hari.',
    ),
    SugarChallenge(
      id: 's11',
      prompt: 'Mana pilihan sarapan yang energinya lebih tahan lama?',
      optionA: SugarOption(
        label: 'Donat Gula Tabur',
        emoji: '🍩',
        sugarSpoons: 5,
        detail: '± 5 sendok teh gula · Cepat lapar lagi',
      ),
      optionB: SugarOption(
        label: 'Nasi, Telur, & Tumis Bayam',
        emoji: '🍳',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Karbohidrat, protein & serat',
      ),
      healthierIndex: 1,
      explanation: 'Gabungan karbohidrat, lauk, dan sayur membuat energi stabil untuk belajar!',
    ),
    SugarChallenge(
      id: 's12',
      prompt: 'Untuk menemani nonton bersama keluarga, mana yang lebih seimbang?',
      optionA: SugarOption(
        label: 'Potongan Apel & Kacang Rebus',
        emoji: '🍎',
        sugarSpoons: 0,
        detail: '0 gula tambahan · Renyah & bergizi',
      ),
      optionB: SugarOption(
        label: 'Permen Jeli & Minuman Manis',
        emoji: '🍬',
        sugarSpoons: 6,
        detail: '± 6 sendok teh gula cepat serap',
      ),
      healthierIndex: 0,
      explanation: 'Apel dan kacang memberi serat dan protein tanpa lonjakan gula berlebih.',
    ),
  ];

  static const List<ChildBadge> badges = [
    ChildBadge(
      id: 'petani_cilik',
      title: 'Petani Cilik',
      description: 'Panen tanaman pertamamu di Kebun Gizi',
      emoji: '🌱',
    ),
    ChildBadge(
      id: 'ahli_kebun',
      title: 'Ahli Kebun Gizi',
      description: 'Panen minimal 4 jenis sayur/buah berbeda',
      emoji: '🥕',
    ),
    ChildBadge(
      id: 'kutu_buku',
      title: 'Pembaca Hebat',
      description: 'Selesaikan cerita interaktif pertamamu',
      emoji: '📖',
    ),
    ChildBadge(
      id: 'kolektor_cerita',
      title: 'Kolektor 10 Cerita',
      description: 'Selesaikan 10 buku cerita sehat',
      emoji: '📚',
    ),
    ChildBadge(
      id: 'bintang_gerak',
      title: 'Bintang Gerak',
      description: 'Selesaikan minimal 3 aktivitas di Gerak Yuk!',
      emoji: '🤸',
    ),
    ChildBadge(
      id: 'detektif_gula',
      title: 'Detektif Gula',
      description: 'Selesaikan 3 tantangan Detektif Gula',
      emoji: '🔍',
    ),
    ChildBadge(
      id: 'master_gula',
      title: 'Jagoan Rendah Gula',
      description: 'Selesaikan semua 12 tantangan Detektif Gula',
      emoji: '🛡️',
    ),
    ChildBadge(
      id: 'sahabat_air',
      title: 'Sahabat Air Putih',
      description: 'Minum minimal 4 gelas air putih dalam sehari',
      emoji: '💧',
    ),
    ChildBadge(
      id: 'anak_rajin',
      title: 'Anak Rajin Mencatat',
      description: 'Catat 3 kegiatan sehat di menu Kegiatanku',
      emoji: '⭐',
    ),
    ChildBadge(
      id: 'pahlawan_sehat',
      title: 'Pahlawan Si Cehat',
      description: 'Kumpulkan minimal 150 Bintang XP',
      emoji: '🏆',
    ),
  ];
}
