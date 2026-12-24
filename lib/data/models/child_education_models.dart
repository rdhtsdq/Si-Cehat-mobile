class GardenPlant {
  final String id;
  final String name;
  final String emoji;
  final String category; // 'Sayur' | 'Buah' | 'Kacang'
  final String mainNutrients;
  final String bodyBenefit;
  final String sugarTip;
  final String quizQuestion;
  final List<String> quizOptions;
  final int quizCorrectIndex;

  const GardenPlant({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.mainNutrients,
    required this.bodyBenefit,
    required this.sugarTip,
    required this.quizQuestion,
    required this.quizOptions,
    required this.quizCorrectIndex,
  });
}

class GardenPlotState {
  final int plotIndex;
  final String? plantId;
  final int stage; // 0: empty, 1: seeded, 2: watered, 3: sunlit/ready to harvest

  const GardenPlotState({
    required this.plotIndex,
    this.plantId,
    this.stage = 0,
  });

  bool get isEmpty => plantId == null || stage == 0;
  bool get isReadyToHarvest => plantId != null && stage >= 3;

  Map<String, dynamic> toJson() => {
        'plotIndex': plotIndex,
        'plantId': plantId,
        'stage': stage,
      };

  factory GardenPlotState.fromJson(int index, Map<String, dynamic>? json) {
    if (json == null) return GardenPlotState(plotIndex: index);
    return GardenPlotState(
      plotIndex: index,
      plantId: json['plantId'] as String?,
      stage: (json['stage'] as num?)?.toInt() ?? 0,
    );
  }

  GardenPlotState copyWith({
    String? plantId,
    int? stage,
    bool clearPlant = false,
  }) {
    return GardenPlotState(
      plotIndex: plotIndex,
      plantId: clearPlant ? null : (plantId ?? this.plantId),
      stage: stage ?? this.stage,
    );
  }
}

class ChildStory {
  final int id;
  final int topicIndex;
  final String title;
  final String intro;
  final List<List<String>> hints;
  final String question;
  final List<String> answers;
  final int goodIndex;
  final String ending;

  const ChildStory({
    required this.id,
    required this.topicIndex,
    required this.title,
    required this.intro,
    required this.hints,
    required this.question,
    required this.answers,
    required this.goodIndex,
    required this.ending,
  });
}

class MoveActivityItem {
  final int id;
  final String title;
  final String instruction;
  final String group; // 'Bersama Teman' | 'Bersama Keluarga'
  final String emoji;

  const MoveActivityItem({
    required this.id,
    required this.title,
    required this.instruction,
    required this.group,
    required this.emoji,
  });
}

class SugarOption {
  final String label;
  final String emoji;
  final double sugarSpoons;
  final String detail;

  const SugarOption({
    required this.label,
    required this.emoji,
    required this.sugarSpoons,
    required this.detail,
  });
}

class SugarChallenge {
  final String id;
  final String prompt;
  final SugarOption optionA;
  final SugarOption optionB;
  final int healthierIndex; // 0 for A, 1 for B
  final String explanation;

  const SugarChallenge({
    required this.id,
    required this.prompt,
    required this.optionA,
    required this.optionB,
    required this.healthierIndex,
    required this.explanation,
  });
}

class ChildBadge {
  final String id;
  final String title;
  final String description;
  final String emoji;

  const ChildBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
  });
}

class DailyMission {
  final String id;
  final String title;
  final String emoji;
  final int current;
  final int target;

  const DailyMission({
    required this.id,
    required this.title,
    required this.emoji,
    required this.current,
    required this.target,
  });

  bool get isCompleted => current >= target;
  double get progress => target == 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}
