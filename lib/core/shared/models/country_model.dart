import 'package:equatable/equatable.dart';

class CountryModel extends Equatable {
  final int id;
  final String name;
  final String key;
  final String flag;

  const CountryModel({
    required this.id,
    required this.name,
    required this.key,
    required this.flag,
  });
  factory CountryModel.initial() =>
      const CountryModel(id: 0, name: '', key: '', flag: '');
  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    key: json['key'] ?? '',
    flag: json['flag'] ?? '',
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'key': key,
    'flag': flag,
  };
  CountryModel copyWith({int? id, String? name, String? key, String? flag}) =>
      CountryModel(
        id: id ?? this.id,
        name: name ?? this.name,
        key: key ?? this.key,
        flag: flag ?? this.flag,
      );
  @override
  List<Object?> get props => [id, name, key, flag];
}

class NationalityModel extends Equatable {
  final int id;
  final String name;
  final String locale;

  const NationalityModel({
    required this.id,
    required this.name,
    required this.locale,
  });
  factory NationalityModel.initial() =>
      const NationalityModel(id: 0, name: '', locale: '');
  factory NationalityModel.fromJson(Map<String, dynamic> json) =>
      NationalityModel(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        locale: json['locale'] ?? '',
      );
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'locale': locale};
  NationalityModel copyWith({int? id, String? name, String? locale}) =>
      NationalityModel(
        id: id ?? this.id,
        name: name ?? this.name,
        locale: locale ?? this.locale,
      );
  @override
  List<Object?> get props => [id, name, locale];
}

class CityModel extends Equatable {
  final int id;
  final String name;
  final String region;
  final int regionId;

  const CityModel({
    required this.id,
    required this.name,
    required this.region,
    required this.regionId,
  });
  factory CityModel.initial() =>
      const CityModel(id: 0, name: '', region: '', regionId: 0);
  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    region: json['region'] ?? '',
    regionId: json['region_id'] ?? 0,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'region': region,
    'region_id': regionId,
  };
  CityModel copyWith({int? id, String? name, String? region, int? regionId}) =>
      CityModel(
        id: id ?? this.id,
        name: name ?? this.name,
        region: region ?? this.region,
        regionId: regionId ?? this.regionId,
      );
  @override
  List<Object?> get props => [id, name, region, regionId];
}

class ActivityCloth extends Equatable {
  final int id;
  final String name;
  final String type;

  const ActivityCloth({required this.id, this.name = '', required this.type});
  factory ActivityCloth.initial() =>
      const ActivityCloth(id: 0, name: '', type: '');
  factory ActivityCloth.fromJson(Map<String, dynamic> json) => ActivityCloth(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    type: json['type'] ?? '',
  );
  Map<String, dynamic> toJson() => {'id': id, 'type': type};
  ActivityCloth copyWith({int? id, String? name, String? type}) =>
      ActivityCloth(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
      );
  @override
  List<Object?> get props => [id, name, type];
}

class ActivityAge extends Equatable {
  final int id;
  final String name;
  final String type;

  const ActivityAge({required this.id, this.name = '', required this.type});
  factory ActivityAge.initial() => const ActivityAge(id: 0, name: '', type: '');
  factory ActivityAge.fromJson(Map<String, dynamic> json) => ActivityAge(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    type: json['type'] ?? '',
  );
  Map<String, dynamic> toJson() => {'id': id, 'type': type};
  ActivityAge copyWith({int? id, String? name, String? type}) => ActivityAge(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
  );
  @override
  List<Object?> get props => [id, name, type];
}
