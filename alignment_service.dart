import 'dart:math';
import 'dart:typed_data';

class AlignmentService {
  /// Energy-based VAD (Voice Activity Detection) timestamping
  /// For now, we distribute time proportionally based on word count
  Future<List<Map<String, dynamic>>> alignSentencesToAudio(
    double audioDurationSeconds,
    List<String> sentences, {
    double silenceThreshold = 0.01,
  }) async {
    if (sentences.isEmpty || audioDurationSeconds <= 0) {
      return [];
    }

    // Calculate total word count for proportional distribution
    final wordCounts = sentences.map((s) => s.split(RegExp(r'\s+')).length).toList();
    final totalWords = wordCounts.fold<int>(0, (sum, count) => sum + count);
    
    if (totalWords == 0) {
      // Fallback: equal distribution
      final durationPerSentence = audioDurationSeconds / sentences.length;
      return List.generate(sentences.length, (i) {
        return {
          'text': sentences[i],
          'start_time': i * durationPerSentence,
          'end_time': (i + 1) * durationPerSentence,
        };
      });
    }

    // Distribute time proportionally by word count
    List<Map<String, dynamic>> alignments = [];
    double currentTime = 0.0;

    for (int i = 0; i < sentences.length; i++) {
      final proportion = wordCounts[i] / totalWords;
      final duration = audioDurationSeconds * proportion;
      
      alignments.add({
        'text': sentences[i],
        'start_time': currentTime,
        'end_time': currentTime + duration,
      });
      
      currentTime += duration;
    }

    return alignments;
  }

  /// Distribute sentence time to individual words proportionally
  Future<List<Map<String, dynamic>>> distributeWordsToSentence(
    String sentenceText,
    double startTime,
    double endTime,
  ) async {
    final words = sentenceText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return [];

    final duration = endTime - startTime;
    final durationPerWord = duration / words.length;

    return List.generate(words.length, (i) {
      return {
        'text': words[i],
        'start_time': startTime + (i * durationPerWord),
        'end_time': startTime + ((i + 1) * durationPerWord),
      };
    });
  }

  /// Analyze audio energy for better alignment (placeholder for future VAD implementation)
  Future<List<double>> analyzeAudioEnergy(Uint8List audioBytes) async {
    // This would use an audio processing library for real VAD
    // For now, return a placeholder
    return [];
  }

  /// Calculate silence regions in audio (placeholder)
  Future<List<Map<String, double>>> detectSilenceRegions(
    Uint8List audioBytes, {
    double threshold = 0.01,
    int minSilenceDuration = 300,
  }) async {
    // Placeholder for real audio analysis
    return [];
  }
}
