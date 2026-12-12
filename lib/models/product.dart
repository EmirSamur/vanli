/// Ürünü yapan kişi ya da kooperatif.
class Producer {
  const Producer({required this.name, required this.village, required this.since});

  final String name;
  final String village;
  final int since;

  factory Producer.fromJson(Map<String, dynamic> json) => Producer(
        name: json['name'] as String,
        village: json['village'] as String,
        since: json['since'] as int,
      );

  Map<String, dynamic> toJson() => {'name': name, 'village': village, 'since': since};
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.districtId,
    required this.price,
    required this.unit,
    required this.description,
    required this.story,
    required this.producer,
    required this.seasonMonths,
    this.tags = const [],
    this.image,
  });

  final String id;
  final String name;
  final String categoryId;
  final String districtId;
  final double price;
  final String unit;
  final String description;
  final String story;
  final Producer producer;

  /// Ürünün bulunduğu aylar (1 = Ocak … 12 = Aralık)
  final List<int> seasonMonths;
  final List<String> tags;

  /// assets/images/ altındaki fotoğrafın adı. Boşsa kapak motifle çizilir.
  final String? image;

  factory Product.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as String?;
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      districtId: json['districtId'] as String,
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String,
      description: json['description'] as String,
      story: json['story'] as String? ?? '',
      producer: Producer.fromJson(json['producer'] as Map<String, dynamic>),
      seasonMonths: (json['seasonMonths'] as List<dynamic>).cast<int>(),
      tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
      image: (image == null || image.isEmpty) ? null : image,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'districtId': districtId,
        'price': price,
        'unit': unit,
        'description': description,
        'story': story,
        'producer': producer.toJson(),
        'seasonMonths': seasonMonths,
        'tags': tags,
        'image': image ?? '',
      };

  /// Yılın her ayı bulunuyorsa ürün mevsimlik değildir.
  bool get isYearRound => seasonMonths.toSet().length >= 12;

  bool isInSeason(DateTime date) => seasonMonths.contains(date.month);

  /// Sadece mevsimlik ürünler için: şu an mevsiminde mi?
  bool isSeasonalNow(DateTime date) => !isYearRound && isInSeason(date);

  String? get imageAsset => image == null ? null : 'assets/images/$image';

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
