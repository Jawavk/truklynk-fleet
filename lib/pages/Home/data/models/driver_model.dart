// class Driver {
//   final String name;
//   final int age;
//   final double rating;
//   final int totalSize;
//
//   const Driver({
//     required this.name,
//     required this.age,
//     required this.rating,
//     required this.totalSize,
//   });
//
//   // Override == operator for comparison
//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//
//     return other is Driver &&
//         other.name == name &&
//         other.age == age &&
//         other.rating == rating &&
//         other.totalSize == totalSize;
//   }
//
//   // Override hashCode for using this class in hash-based collections
//   @override
//   int get hashCode {
//     return name.hashCode ^
//     age.hashCode ^
//     rating.hashCode ^
//     totalSize.hashCode;
//   }
// }
//
// void main() {
//   final driver1 = Driver(name: 'John', age: 30, rating: 4.5, totalSize: 300);
//   final driver2 = Driver(name: 'John', age: 30, rating: 4.5, totalSize: 300);
//
//   print(driver1 == driver2); // true
// }
