import 'package:equatable/equatable.dart';

class Category extends Equatable {

  const Category({this.id, required this.name, this.description});
  final int? id;
  final String name;
  final String? description;

  Category copyWith({int? id, String? name, String? description}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [id, name, description];
}
