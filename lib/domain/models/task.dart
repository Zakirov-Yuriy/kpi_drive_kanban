class Task {
  final int id;         
  final int parentId;   
  final String name;    
  final int order;      

  Task({
    required this.id,
    required this.parentId,
    required this.name,
    required this.order,
  });

  Task copyWith({int? parentId, String? name, int? order}) => Task(
    id: id,
    parentId: parentId ?? this.parentId,
    name: name ?? this.name,
    order: order ?? this.order,
  );

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: int.parse('${json['indicator_to_mo_id']}'),
    parentId: int.tryParse('${json['parent_id']}') ?? 0,
    name: (json['name'] ?? '').toString(),
    order: int.tryParse('${json['order']}') ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'indicator_to_mo_id': id,
    'parent_id': parentId,
    'name': name,
    'order': order,
  };
}
