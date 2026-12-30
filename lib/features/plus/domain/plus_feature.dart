/// Something Plus unlocks, as listed on the Plus screen.
class PlusFeature {
  const PlusFeature({required this.title, required this.description});

  final String title;
  final String description;
}

/// Only features that are already built. Each one adds itself here.
const plusFeatures = <PlusFeature>[];
