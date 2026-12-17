class Word {
  final int? id;
  final int sentenceId;
  final String text;
  final double startTime;
  final double endTime;

  Word({
    this.id,
    required this.sentenceId,
    required this.text,
    required this.startTime,
    required this.endTime,
  });

  factory Word.fromMap(Map<String, dynamic> map) {
    return Word(
      id: map['id'] as int?,
      sentenceId: map['sentence_id'] as int,
      text: map['text'] as String,
      startTime: (map['start_time'] as num).toDouble(),
      endTime: (map['end_time'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sentence_id': sentenceId,
      'text': text,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  @override
  String toString() => 'Word(id: $id, sentenceId: $sentenceId, text: $text, start: $startTime, end: $endTime)';
}

class Sentence {
  final int? id;
  final int lessonId;
  final String englishText;
  final String? persianText;
  final double startTime;
  final double endTime;
  List<Word> words;

  Sentence({
    this.id,
    required this.lessonId,
    required this.englishText,
    this.persianText,
    required this.startTime,
    required this.endTime,
    List<Word>? words,
  }) : words = words ?? [];

  factory Sentence.fromMap(Map<String, dynamic> map) {
    return Sentence(
      id: map['id'] as int?,
      lessonId: map['lesson_id'] as int,
      englishText: map['text_english'] as String,
      persianText: map['text_persian'] as String?,
      startTime: (map['start_time'] as num).toDouble(),
      endTime: (map['end_time'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'text_english': englishText,
      'text_persian': persianText,
      'start_time': startTime,
      'end_time': endTime,
    };
  }
}

class Lesson {
  final int? id;
  final String title;
  final String audioPath;
  final String? pdfPath;
  final String? sourceText;
  final DateTime createdAt;
  double duration;

  Lesson({
    this.id,
    required this.title,
    required this.audioPath,
    this.pdfPath,
    this.sourceText,
    DateTime? createdAt,
    this.duration = 0.0,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id: map['id'] as int?,
      title: map['title'] as String,
      audioPath: map['audio_path'] as String,
      pdfPath: map['pdf_path'] as String?,
      sourceText: map['source_text'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      duration: (map['duration'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'audio_path': audioPath,
      'pdf_path': pdfPath,
      'source_text': sourceText,
      'created_at': createdAt.toIso8601String(),
      'duration': duration,
    };
  }
}

class ProcessingJob {
  final int? id;
  final int lessonId;
  final String status;
  final double progress;
  final String? errorMessage;

  ProcessingJob({
    this.id,
    required this.lessonId,
    this.status = 'pending',
    this.progress = 0.0,
    this.errorMessage,
  });

  factory ProcessingJob.fromMap(Map<String, dynamic> map) {
    return ProcessingJob(
      id: map['id'] as int?,
      lessonId: map['lesson_id'] as int,
      status: map['status'] as String,
      progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
      errorMessage: map['error_message'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'status': status,
      'progress': progress,
      'error_message': errorMessage,
    };
  }
}
