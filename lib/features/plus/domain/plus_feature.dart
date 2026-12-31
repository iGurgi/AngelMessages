/// Something Plus unlocks, as listed on the Plus screen.
class PlusFeature {
  const PlusFeature({required this.title, required this.description});

  final String title;
  final String description;
}

/// Only features that are already built. Each one adds itself here.
const plusFeatures = [
  PlusFeature(
    title: 'Your own times and quiet hours',
    description:
        'Get messages at times you choose, such as 3:33 or 4:44, and none '
        'while you sleep.',
  ),
  PlusFeature(
    title: 'Home and lock screen widgets',
    description:
        'See your current message on your home screen, and on the lock screen '
        'of an iPhone.',
  ),
];
