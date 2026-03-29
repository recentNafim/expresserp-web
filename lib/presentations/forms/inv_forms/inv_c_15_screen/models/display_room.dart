



class DisplayRoom {
  final String roomNo;
  final String roomName;
  final String? assignee;

  const DisplayRoom({
    required this.roomNo,
    required this.roomName,
    this.assignee,
  });

  factory DisplayRoom.fromJson(Map<String, dynamic> j) {
    return DisplayRoom(
      roomNo: '${j['ROOM_NO'] ?? ''}'.trim(),
      roomName: '${j['ROOM_NAME'] ?? ''}'.trim(),
      assignee: j['ASSIGNEE']?.toString(),
    );
  }

  @override
  String toString() => '$roomNo - $roomName';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is DisplayRoom && roomNo == other.roomNo;

  @override
  int get hashCode => roomNo.hashCode;
}