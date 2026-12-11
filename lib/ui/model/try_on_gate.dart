import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model_art.dart';
import '../../data/models/product.dart';

/// Shows [child] (a "Try it on" button) only when the model can show
/// [product]: clothes with a drawing, and bags or watches once they have a
/// picture on a model figure (see [ModelArt.canShow]).
class TryOnGate extends ConsumerWidget {
  const TryOnGate({super.key, required this.product, required this.child});

  final Product product;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(modelArtNowProvider).canShow(product)
      ? child
      : const SizedBox.shrink();
}
