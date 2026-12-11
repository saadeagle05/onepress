import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/motion.dart';
import '../../app/tokens.dart';

/// A responsive grid built row by row, so every tile keeps its natural
/// height (product cards vary with title length). Tiles fade in with a
/// short stagger per row.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minTileWidth = OPGrid.minTileWidth,
    this.maxColumns = OPGrid.maxColumns,
    this.keyPrefix = 'grid',
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Columns are added while each tile can be at least this wide.
  final double minTileWidth;
  final int maxColumns;

  /// Prefix for tile keys, so tiles animate in again when the list changes.
  final String keyPrefix;

  static int columnsFor(
    double width, {
    double minTileWidth = OPGrid.minTileWidth,
    int maxColumns = OPGrid.maxColumns,
  }) => (width / minTileWidth).floor().clamp(2, math.max(2, maxColumns));

  @override
  Widget build(BuildContext context) {
    final gap = context.isMobile ? OPSpace.lg : OPSpace.xl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(
          constraints.maxWidth,
          minTileWidth: minTileWidth,
          maxColumns: maxColumns,
        );
        final rows = (itemCount / columns).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.isMobile ? OPSpace.xl : OPSpace.xxl,
          children: [
            for (var row = 0; row < rows; row++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: gap,
                children: [
                  for (var col = 0; col < columns; col++)
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final index = row * columns + col;
                          if (index >= itemCount) {
                            return const SizedBox.shrink();
                          }
                          return FadeSlideIn(
                            key: ValueKey('$keyPrefix-$index'),
                            delay: StaggeredList.delayFor(col, maxStaggered: 5),
                            child: itemBuilder(context, index),
                          );
                        },
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

/// Shimmering card shapes shown while products load.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({
    super.key,
    this.rows = 2,
    this.minTileWidth = OPGrid.minTileWidth,
  });

  final int rows;
  final double minTileWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = ResponsiveGrid.columnsFor(
          constraints.maxWidth,
          minTileWidth: minTileWidth,
        );
        return Column(
          spacing: OPSpace.xxl,
          children: [
            for (var r = 0; r < rows; r++)
              Row(
                spacing: context.isMobile ? OPSpace.lg : OPSpace.xl,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < columns; i++)
                    const Expanded(child: _SkeletonCard()),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: OPRadius.card)),
        SizedBox(height: 10),
        SkeletonBox(width: 60, height: 10),
        SizedBox(height: 8),
        SkeletonBox(height: 14),
        SizedBox(height: 8),
        SkeletonBox(width: 80),
      ],
    );
  }
}
