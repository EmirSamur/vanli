/// Van'ın bir ilçesi. [x] ve [y], haritadaki yerini 0–1 arasında
/// (batıdan doğuya, kuzeyden güneye) gösterir.
class District {
  const District({required this.id, required this.name, required this.x, required this.y});

  final String id;
  final String name;
  final double x;
  final double y;

  factory District.fromJson(Map<String, dynamic> json) => District(
        id: json['id'] as String,
        name: json['name'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'x': x, 'y': y};
}
