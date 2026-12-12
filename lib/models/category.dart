/// Her kategori bir Urartu motifiyle eşleşir.
enum Motif {
  /// Dairesel çiçek: Urartu kalkan ve kemerlerindeki rozet
  rosette,

  /// Hayat ağacı: palmet dallı kutsal ağaç
  tree,

  /// Zikzak ve baklava şeritleri: kemer bordürleri
  zigzag,

  /// Kale burcu dişleri: Van Kalesi siluetinden
  fortress;

  static Motif fromName(String name) =>
      Motif.values.firstWhere((m) => m.name == name, orElse: () => Motif.rosette);
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.motif,
    required this.description,
  });

  final String id;
  final String name;
  final Motif motif;
  final String description;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        name: json['name'] as String,
        motif: Motif.fromName(json['motif'] as String),
        description: json['description'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'motif': motif.name,
        'description': description,
      };
}
