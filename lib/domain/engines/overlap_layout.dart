import 'package:equatable/equatable.dart';

import 'free_slot_finder.dart';

/// Where one block sits among the blocks it overlaps: column [column] of
/// [columns] side-by-side columns (0-based).
class OverlapSlot extends Equatable {
  const OverlapSlot(this.column, this.columns);

  final int column;
  final int columns;

  @override
  List<Object?> get props => [column, columns];

  @override
  String toString() => 'OverlapSlot($column/$columns)';
}

/// Lays out [ranges] (half-open minutes) side by side, like a calendar day
/// column. Returns one [OverlapSlot] per range, in the input order.
///
/// Ranges that overlap — directly or through a chain — form a cluster. Each
/// range takes the first column whose previous block has ended (greedy, by
/// start then end), and every range in a cluster shares the cluster's column
/// count. So a chain A–B, B–C where A and C don't touch needs 2 columns.
/// Empty ranges count as 1 minute long.
List<OverlapSlot> packColumns(List<MinuteRange> ranges) {
  int endOf(int i) => ranges[i].isEmpty ? ranges[i].start + 1 : ranges[i].end;

  final order = List.generate(ranges.length, (i) => i)
    ..sort((a, b) {
      final byStart = ranges[a].start.compareTo(ranges[b].start);
      return byStart != 0 ? byStart : endOf(a).compareTo(endOf(b));
    });
  final column = List.filled(ranges.length, 0);
  final columns = List.filled(ranges.length, 1);

  var cluster = <int>[];
  var columnEnds = <int>[];
  var clusterEnd = -1;

  void closeCluster() {
    for (final i in cluster) {
      columns[i] = columnEnds.length;
    }
    cluster = [];
    columnEnds = [];
  }

  for (final i in order) {
    final start = ranges[i].start;
    if (cluster.isNotEmpty && start >= clusterEnd) closeCluster();
    var c = columnEnds.indexWhere((end) => end <= start);
    if (c == -1) {
      c = columnEnds.length;
      columnEnds.add(endOf(i));
    } else {
      columnEnds[c] = endOf(i);
    }
    column[i] = c;
    cluster.add(i);
    if (cluster.length == 1 || endOf(i) > clusterEnd) clusterEnd = endOf(i);
  }
  closeCluster();

  return [
    for (var i = 0; i < ranges.length; i++) OverlapSlot(column[i], columns[i]),
  ];
}
