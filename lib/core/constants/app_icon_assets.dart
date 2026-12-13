/// Central registry of hand-drawn watercolor-and-ink feature icon assets
/// matching the Mini Market food illustrations (`assets/foods/*.webp`).
///
/// Icons currently set to `null` fall back cleanly to Material `IconData`.
/// Once generated via Gemini and converted to `300x300` transparent WebP in
/// `assets/icons/`, set the corresponding constant to its asset path.
class AppIconAssets {
  AppIconAssets._();

  // Official Si Cehat brand icon (from Web `/icons/app-icon-512x512.png`)
  static const String appIcon = 'assets/icons/app_icon.png';

  // Core Home & Feature Icons (bundled)
  static const String screening = 'assets/icons/menu_screening.webp';
  static const String recipes = 'assets/icons/menu_recipes.webp';
  static const String reminder = 'assets/icons/menu_reminder.webp';
  static const String consultation = 'assets/icons/menu_consultation.webp';
  static const String community = 'assets/icons/menu_community.webp';
  static const String market = 'assets/icons/menu_market.webp';
  static const String mealPlan = 'assets/icons/menu_meal_plan.webp';
  static const String calculator = 'assets/icons/menu_calculator.webp';

  // Tracker & Habit Icons (bundled)
  static const String weight = 'assets/icons/icon_weight.webp';
  static const String activity = 'assets/icons/icon_activity.webp';
  static const String sleep = 'assets/icons/icon_sleep.webp';

  // Remaining slots — ready to activate once generated with Gemini
  static const String? height = null; // 'assets/icons/icon_height.webp'
  static const String? water = null; // 'assets/icons/icon_water.webp'
  static const String? wallet = null; // 'assets/icons/icon_wallet.webp'
  static const String? playlab = null; // 'assets/icons/icon_playlab.webp'
  static const String? quiz = null; // 'assets/icons/icon_quiz.webp'
  static const String? video = null; // 'assets/icons/icon_video.webp'
  static const String? podcast = null; // 'assets/icons/icon_podcast.webp'
  static const String? mother = null; // 'assets/icons/icon_mother.webp'
  static const String? child = null; // 'assets/icons/icon_child.webp'
  static const String? privacy = null; // 'assets/icons/icon_privacy.webp'
  static const String? cameraFood = null; // 'assets/icons/icon_camera_food.webp'
}
