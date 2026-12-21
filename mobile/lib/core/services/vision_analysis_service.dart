/// Abstract service for future AI-assisted visual cue extraction.
abstract interface class VisionAnalysisService {
  Future<VisionAnalysisResult> analyzeImage({required String localPath});
}

class VisionAnalysisResult {
  const VisionAnalysisResult({
    required this.isAvailable,
    this.visualCues = const [],
    this.message,
  });

  final bool isAvailable;
  final List<String> visualCues;
  final String? message;
}

class UnavailableVisionAnalysisService implements VisionAnalysisService {
  const UnavailableVisionAnalysisService();

  @override
  Future<VisionAnalysisResult> analyzeImage({required String localPath}) async {
    return const VisionAnalysisResult(
      isAvailable: false,
      message: 'AI image analysis is not connected yet. Photos remain on your device and are not uploaded.',
    );
  }
}
