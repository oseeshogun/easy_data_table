import 'package:equatable/equatable.dart';
import 'package:faker/faker.dart';

class Person extends Equatable {
  final int id;
  final String name;
  final int age;
  final bool isMarried;
  final double height;
  final String city;

  const Person({
    required this.id,
    required this.name,
    required this.age,
    required this.isMarried,
    required this.height,
    required this.city,
  });

  // Rows are matched by `==` for selection, so compare a unique id.
  @override
  List<Object?> get props => [id];
}

final persons = [
  for (var i = 0; i < 42; i++)
    Person(
      id: i,
      name: faker.person.firstName(),
      age: faker.randomGenerator.integer(50, min: 16),
      isMarried: faker.randomGenerator.boolean(),
      height: 1.5 + faker.randomGenerator.decimal(scale: 0.5),
      city: faker.address.city(),
    ),
];
