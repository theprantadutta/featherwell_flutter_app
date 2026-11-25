import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';

/// One node of a bird rig (an art part or a transform-only group).
final class RigNode {
  const RigNode({
    required this.name,
    required this.parent,
    required this.pivot,
    this.file,
    this.z = -1,
    this.offset = Offset.zero,
    this.size = Size.zero,
    this.opacity = 1,
    this.mirrors,
    this.empty = false,
  });

  final String name;
  final String parent;
  final Offset pivot;
  final String? file;
  final int z;
  final Offset offset;
  final Size size;
  final double opacity;
  final String? mirrors;
  final bool empty;

  bool get isArt => file != null && !empty;
}

/// Parsed `rig.json`: parts, pivots, sockets and anchors in design units,
/// origin between the feet.
final class Rig {
  Rig({
    required this.species,
    required this.nodes,
    required this.sockets,
    required this.anchors,
    required this.rimColor,
  }) : artInZOrder = (nodes.values.where((n) => n.isArt).toList()
          ..sort((a, b) => a.z.compareTo(b.z)));

  final Species species;
  final Map<String, RigNode> nodes;
  final Map<String, Offset> sockets;
  final Map<String, Offset> anchors;
  final Color rimColor;
  final List<RigNode> artInZOrder;

  /// Ancestor chain from the root down to [name] (excluding "root").
  List<String> chain(String name) {
    final out = <String>[];
    String? current = name;
    while (current != null && current != 'root') {
      out.add(current);
      current = nodes[current]?.parent;
    }
    return out.reversed.toList();
  }

  static Rig parse(Species species, String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    Offset point(Object? p) {
      final m = p as Map<String, dynamic>;
      return Offset((m['x'] as num).toDouble(), (m['y'] as num).toDouble());
    }

    final nodes = <String, RigNode>{};
    for (final raw in json['parts'] as List<dynamic>) {
      final p = raw as Map<String, dynamic>;
      final size = p['size'] as Map<String, dynamic>?;
      nodes[p['name'] as String] = RigNode(
        name: p['name'] as String,
        parent: p['parent'] as String,
        pivot: point(p['pivot']),
        file: p['file'] as String?,
        z: (p['z'] as num?)?.toInt() ?? -1,
        offset: p['offset'] == null ? Offset.zero : point(p['offset']),
        size: size == null
            ? Size.zero
            : Size((size['w'] as num).toDouble(), (size['h'] as num).toDouble()),
        opacity: (p['opacity'] as num?)?.toDouble() ?? 1,
        mirrors: p['mirrors'] as String?,
        empty: p['empty'] == true,
      );
    }
    final sockets = {
      for (final e in (json['sockets'] as Map<String, dynamic>).entries)
        e.key: point(e.value),
    };
    final anchors = {
      for (final e in (json['anchors'] as Map<String, dynamic>).entries)
        e.key: point(e.value),
    };
    final colors = json['colors'] as Map<String, dynamic>;
    return Rig(
      species: species,
      nodes: nodes,
      sockets: sockets,
      anchors: anchors,
      rimColor: _hex(colors['rim'] as String),
    );
  }
}

Color _hex(String hex) => Color(int.parse('FF${hex.substring(1)}', radix: 16));
