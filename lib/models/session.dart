class Session {
  final String id;
  final String userId;
  final DateTime startTime;
  DateTime? endTime;
  final List<QAPair> qaPairs;
  int? score;

  Session({
    required this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    this.qaPairs = const [],
    this.score,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'startTime': startTime,
      'endTime': endTime,
      'qaPairs': qaPairs.map((qa) => qa.toMap()).toList(),
      'score': score,
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'],
      userId: map['userId'],
      startTime: map['startTime'].toDate(),
      endTime: map['endTime']?.toDate(),
      qaPairs: List<QAPair>.from(
          map['qaPairs']?.map((x) => QAPair.fromMap(x)) ?? []),
      score: map['score'],
    );
  }
}

class QAPair {
  final String question;
  final String answer;
  final bool correct;

  QAPair({
    required this.question,
    required this.answer,
    this.correct = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'answer': answer,
      'correct': correct,
    };
  }

  factory QAPair.fromMap(Map<String, dynamic> map) {
    return QAPair(
      question: map['question'],
      answer: map['answer'],
      correct: map['correct'] ?? false,
    );
  }
}