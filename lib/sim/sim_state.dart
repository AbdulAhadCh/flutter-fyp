import 'sim_traits.dart';

class SimTimelineEntry {
  const SimTimelineEntry({
    required this.nodeId,
    required this.kind,
    this.detail,
  });

  final String nodeId;
  final String kind;
  final String? detail;

  Map<String, dynamic> toJson() => {
    'nodeId': nodeId,
    'kind': kind,
    if (detail != null) 'detail': detail,
  };

  factory SimTimelineEntry.fromJson(Map<String, dynamic> json) {
    return SimTimelineEntry(
      nodeId: json['nodeId']?.toString() ?? '',
      kind: json['kind']?.toString() ?? '',
      detail: json['detail']?.toString(),
    );
  }
}

class SimState {
  static const int contentVersion = 1;
  static const String checkpointKey = 'sim_s3_checkpoint';

  SimState({
    this.nodeId = 'N01',
    this.lineIndex = 0,
    this.clock = 0,
    this.distance = 12,
    this.minDistance = 12,
    this.pressure = 10,
    this.brave = 20,
    this.peopleNearby = 9,
    this.waitSpot = 'guardBooth',
    this.codeWord = 'Mango Rocket',
    Set<String>? flagsShown,
    Set<String>? flagsSpotted,
    Set<String>? flags,
    Set<String>? disabledOptions,
    Map<String, int>? attempts,
    Map<String, int>? dimEarned,
    Map<String, int>? dimPossible,
    this.quickStars = 0,
    SimTraits? traits,
    Map<String, String>? recalled,
    List<SimTimelineEntry>? timeline,
    this.route = 'confirm',
    this.safePlace = 'shop',
  }) : flagsShown = flagsShown ?? <String>{},
       flagsSpotted = flagsSpotted ?? <String>{},
       flags = flags ?? <String>{},
       disabledOptions = disabledOptions ?? <String>{},
       attempts = attempts ?? <String, int>{},
       dimEarned = dimEarned ?? <String, int>{},
       dimPossible = dimPossible ?? <String, int>{},
       traits = traits ?? SimTraits.fromSeed(0),
       recalled = recalled ?? <String, String>{},
       timeline = timeline ?? <SimTimelineEntry>[];

  factory SimState.initial({
    int seed = 0,
    String codeWord = 'Mango Rocket',
    String waitSpot = 'guardBooth',
  }) {
    return SimState(
      nodeId: 'N01',
      codeWord: codeWord,
      waitSpot: waitSpot,
      traits: SimTraits.fromSeed(seed),
    );
  }

  String nodeId;
  int lineIndex;
  double clock;
  double distance;
  double minDistance;
  double pressure;
  double brave;
  int peopleNearby;
  String waitSpot;
  String codeWord;
  Set<String> flagsShown;
  Set<String> flagsSpotted;
  Set<String> flags;
  Set<String> disabledOptions;
  Map<String, int> attempts;
  Map<String, int> dimEarned;
  Map<String, int> dimPossible;
  int quickStars;
  SimTraits traits;
  Map<String, String> recalled;
  List<SimTimelineEntry> timeline;
  String route;
  String safePlace;

  int get seed => traits.seed;

  Map<String, dynamic> toJson() {
    return {
      'contentVersion': contentVersion,
      'seed': traits.seed,
      'nodeId': nodeId,
      'lineIndex': lineIndex,
      'clock': clock,
      'distance': distance,
      'minDistance': minDistance,
      'pressure': pressure,
      'brave': brave,
      'peopleNearby': peopleNearby,
      'waitSpot': waitSpot,
      'codeWord': codeWord,
      'flagsShown': flagsShown.toList(),
      'flagsSpotted': flagsSpotted.toList(),
      'flags': flags.toList(),
      'disabledOptions': disabledOptions.toList(),
      'attempts': attempts,
      'dimEarned': dimEarned,
      'dimPossible': dimPossible,
      'quickStars': quickStars,
      'traits': traits.toJson(),
      'recalled': recalled,
      'timeline': timeline.map((entry) => entry.toJson()).toList(),
      'route': route,
      'safePlace': safePlace,
    };
  }

  Map<String, dynamic> checkpoint() => toJson();

  factory SimState.fromJson(Map<String, dynamic> json) {
    Set<String> readSet(String key) {
      final value = json[key];
      if (value is List) return value.map((item) => item.toString()).toSet();
      return <String>{};
    }

    Map<String, int> readIntMap(String key) {
      final value = json[key];
      if (value is Map) {
        return value.map(
          (itemKey, itemValue) =>
              MapEntry(itemKey.toString(), (itemValue as num).toInt()),
        );
      }
      return <String, int>{};
    }

    final traitsJson = json['traits'];
    final traits = traitsJson is Map<String, dynamic>
        ? SimTraits.fromJson(traitsJson)
        : SimTraits.fromSeed(json['seed'] is int ? json['seed'] as int : 0);

    final timelineJson = json['timeline'];
    final timeline = timelineJson is List
        ? timelineJson
              .whereType<Map>()
              .map(
                (entry) =>
                    SimTimelineEntry.fromJson(Map<String, dynamic>.from(entry)),
              )
              .toList()
        : <SimTimelineEntry>[];

    final recalledJson = json['recalled'];
    final recalled = recalledJson is Map
        ? recalledJson.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          )
        : <String, String>{};

    return SimState(
      nodeId: json['nodeId']?.toString() ?? 'N01',
      lineIndex: json['lineIndex'] is num
          ? (json['lineIndex'] as num).toInt()
          : 0,
      clock: json['clock'] is num ? (json['clock'] as num).toDouble() : 0,
      distance: json['distance'] is num
          ? (json['distance'] as num).toDouble()
          : 12,
      minDistance: json['minDistance'] is num
          ? (json['minDistance'] as num).toDouble()
          : 12,
      pressure: json['pressure'] is num
          ? (json['pressure'] as num).toDouble()
          : 10,
      brave: json['brave'] is num ? (json['brave'] as num).toDouble() : 20,
      peopleNearby: json['peopleNearby'] is num
          ? (json['peopleNearby'] as num).toInt()
          : 9,
      waitSpot: json['waitSpot']?.toString() ?? 'guardBooth',
      codeWord: json['codeWord']?.toString() ?? 'Mango Rocket',
      flagsShown: readSet('flagsShown'),
      flagsSpotted: readSet('flagsSpotted'),
      flags: readSet('flags'),
      disabledOptions: readSet('disabledOptions'),
      attempts: readIntMap('attempts'),
      dimEarned: readIntMap('dimEarned'),
      dimPossible: readIntMap('dimPossible'),
      quickStars: json['quickStars'] is num
          ? (json['quickStars'] as num).toInt()
          : 0,
      traits: traits,
      recalled: recalled,
      timeline: timeline,
      route: json['route']?.toString() ?? 'confirm',
      safePlace: json['safePlace']?.toString() ?? 'shop',
    );
  }

  static SimState? resumeFromCheckpoint(Map<String, dynamic> json) {
    if (json['contentVersion'] != contentVersion) return null;
    return SimState.fromJson(json);
  }

  void clampMeters() {
    if (distance < 0) distance = 0;
    if (distance > 12) distance = 12;
    if (pressure < 0) pressure = 0;
    if (pressure > 100) pressure = 100;
    if (brave < 0) brave = 0;
    if (brave > 100) brave = 100;
    if (peopleNearby < 0) peopleNearby = 0;
    if (peopleNearby > 12) peopleNearby = 12;
  }
}
