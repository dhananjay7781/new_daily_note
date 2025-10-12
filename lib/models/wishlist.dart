class WishlistItem {
  final int? id;
  final String name;
  final double price;
  final bool isBought;
  final DateTime dateAdded;
  final DateTime? dateBought;
  final String? note;
  final String? imageUrl;

  WishlistItem({
    this.id,
    required this.name,
    required this.price,
    this.isBought = false,
    required this.dateAdded,
    this.dateBought,
    this.note,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'isBought': isBought ? 1 : 0,
      'dateAdded': dateAdded.toIso8601String(),
      'dateBought': dateBought?.toIso8601String(),
      'note': note,
      'imageUrl': imageUrl,
    };
  }

  factory WishlistItem.fromMap(Map<String, dynamic> map) {
    return WishlistItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      price: map['price'] as double,
      isBought: map['isBought'] == 1,
      dateAdded: DateTime.parse(map['dateAdded'] as String),
      dateBought: map['dateBought'] != null 
          ? DateTime.parse(map['dateBought'] as String) 
          : null,
      note: map['note'] as String?,
      imageUrl: map['imageUrl'] as String?,
    );
  }

  WishlistItem copyWith({
    int? id,
    String? name,
    double? price,
    bool? isBought,
    DateTime? dateAdded,
    DateTime? dateBought,
    String? note,
    String? imageUrl,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      isBought: isBought ?? this.isBought,
      dateAdded: dateAdded ?? this.dateAdded,
      dateBought: dateBought ?? this.dateBought,
      note: note ?? this.note,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
