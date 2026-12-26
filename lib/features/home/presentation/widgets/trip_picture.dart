import 'package:material_ui/material_ui.dart';

import '../../domain/home_models.dart';
import 'home_layout.dart';
import 'trip_artwork.dart';

/// The picture on a card: a photo when there is one, or the drawn scene.
///
/// A photo is decoded at the size it is shown, not at its full size, which
/// saves memory and avoids slow frames. The drawing shows until the photo is
/// ready, and stays if the photo cannot be read.
class TripPicture extends StatelessWidget {
  const TripPicture({super.key, required this.scene, this.imageAsset});

  final TripScene scene;
  final String? imageAsset;

  @override
  Widget build(BuildContext context) {
    final artwork = TripArtwork(scene: scene);
    final asset = imageAsset;
    if (asset == null) return artwork;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pixels =
            constraints.maxWidth * MediaQuery.devicePixelRatioOf(context);
        return Stack(
          fit: StackFit.expand,
          children: [
            artwork,
            Image.asset(
              asset,
              cacheWidth: pixels.isFinite && pixels > 0 ? pixels.ceil() : null,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              frameBuilder: (context, child, frame, loadedAtOnce) {
                if (loadedAtOnce) return child;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: homeMotion(context),
                  curve: Curves.easeOutCubic,
                  child: child,
                );
              },
              errorBuilder: (context, error, stack) => const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}
