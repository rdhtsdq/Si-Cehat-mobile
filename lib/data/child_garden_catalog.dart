import 'models/child_education_models.dart';

class ChildGardenCatalog {
  const ChildGardenCatalog._();

  static const List<GardenPlant> plants = [
    GardenPlant(
      id: 'wortel',
      name: 'Wortel',
      emoji: '🥕',
      category: 'Sayur',
      mainNutrients: 'Vitamin A (Beta-karoten), Serat, Kalium',
      bodyBenefit: 'Membantu menjaga kesehatan mata dan pencernaan agar tetap lancar.',
      sugarTip: 'Renyah dimakan langsung atau dalam sup tanpa tambahan gula!',
      quizQuestion: 'Zat gizi apa yang terkenal banyak terdapat pada wortel untuk kesehatan mata?',
      quizOptions: ['Vitamin A', 'Gula pasir'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'bayam',
      name: 'Bayam',
      emoji: '🥬',
      category: 'Sayur',
      mainNutrients: 'Zat Besi, Folat, Serat, Kalsium',
      bodyBenefit: 'Membantu tubuh tetap bertenaga saat bermain dan belajar.',
      sugarTip: 'Sayuran hijau kaya serat membantu penyerapan energi lebih stabil.',
      quizQuestion: 'Mengapa bayam baik untuk menemani nasi dan lauk setiap hari?',
      quizOptions: ['Kaya serat dan zat besi', 'Karena rasanya sangat asin'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'brokoli',
      name: 'Brokoli',
      emoji: '🥦',
      category: 'Sayur',
      mainNutrients: 'Vitamin C, Serat, Vitamin K',
      bodyBenefit: 'Mendukung daya tahan tubuh dan membantu kenyang lebih lama.',
      sugarTip: 'Kukus atau tumis sebentar agar warnanya tetap hijau segar dan renyah.',
      quizQuestion: 'Apa manfaat serat dalam brokoli bagi tubuh?',
      quizOptions: ['Membantu kenyang lebih lama', 'Membuat cepat haus'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'tomat',
      name: 'Tomat',
      emoji: '🍅',
      category: 'Sayur',
      mainNutrients: 'Likopen, Vitamin C, Air Alami',
      bodyBenefit: 'Menyegarkan tubuh dan melindungi sel-sel tubuh tetap sehat.',
      sugarTip: 'Tomat segar lebih sedikit gula dan garam dibanding saus tomat kemasan.',
      quizQuestion: 'Mana yang tidak diberi tambahan gula dan garam?',
      quizOptions: ['Tomat segar iris', 'Saus tomat botol manis'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'apel',
      name: 'Apel',
      emoji: '🍎',
      category: 'Buah',
      mainNutrients: 'Serat Pektin, Vitamin C, Air',
      bodyBenefit: 'Memberi rasa manis alami bersama serat yang ramah bagi pencernaan.',
      sugarTip: 'Makan apel utuh bersama kulitnya (yang sudah dicuci) lebih kaya serat daripada jus manis.',
      quizQuestion: 'Mengapa apel utuh lebih unggul daripada minuman rasa apel?',
      quizOptions: ['Masih punya serat buah utuh', 'Hanya berisi perisa buatan'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'pisang',
      name: 'Pisang',
      emoji: '🍌',
      category: 'Buah',
      mainNutrients: 'Kalium, Vitamin B6, Serat',
      bodyBenefit: 'Sumber energi alami sebelum atau sesudah bermain aktif.',
      sugarTip: 'Camilan praktis tanpa bungkus plastik dan tanpa gula tambahan.',
      quizQuestion: 'Kapan pisang cocok dinikmati sebagai camilan?',
      quizOptions: ['Saat butuh energi sehat sebelum bermain', 'Hanya jika dicampur sirup kental'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'pepaya',
      name: 'Pepaya',
      emoji: '🥭',
      category: 'Buah',
      mainNutrients: 'Vitamin C, Vitamin A, Serat',
      bodyBenefit: 'Membantu pencernaan lancar dan menjaga daya tahan tubuh.',
      sugarTip: 'Potongan pepaya segar manis alami tanpa perlu ditaburi gula.',
      quizQuestion: 'Apa manfaat makan potongan buah pepaya segar?',
      quizOptions: ['Membantu pencernaan tetap lancar', 'Menggantikan kebutuhan air putih'],
      quizCorrectIndex: 0,
    ),
    GardenPlant(
      id: 'kacang_hijau',
      name: 'Kacang Hijau',
      emoji: '🫛',
      category: 'Kacang',
      mainNutrients: 'Protein Nabati, Serat, Vitamin B',
      bodyBenefit: 'Membantu pertumbuhan otot dan memberi energi yang tahan lama.',
      sugarTip: 'Jika membuat bubur kacang hijau, cukup pakai sedikit gula saja ya!',
      quizQuestion: 'Zat gizi pembangun otot apa yang banyak terdapat di kacang hijau?',
      quizOptions: ['Protein nabati', 'Garam dapur'],
      quizCorrectIndex: 0,
    ),
  ];

  static GardenPlant? byId(String? id) {
    if (id == null) return null;
    for (final p in plants) {
      if (p.id == id) return p;
    }
    return null;
  }
}
