import 'models/achievement_model.dart';

//TODO: push ke main baru import package dari module a dan b

class AchievementIds {
  const AchievementIds._();

  static const sahabatPertama = 'sahabat_pertama';
  static const dokterHewan = 'dokter_hewan';
  static const keluargaBesar = 'keluarga_besar';
  static const tumbuhDewasa = 'tumbuh_dewasa';
  static const juragan = 'juragan';
  static const penjelajah = 'penjelajah';
}

class AchievementDefinitions {
  const AchievementDefinitions._();

  static const List<Achievement> all = [
    Achievement(
      id: AchievementIds.sahabatPertama,
      name: 'Sahabat Pertama',
      reward: 10,
    ),
    Achievement(
      id: AchievementIds.dokterHewan,
      name: 'Dokter Hewan',
      reward: 15,
    ),
    Achievement(id: AchievementIds.penjelajah, name: 'Penjelajah', reward: 30),
    Achievement(
      id: AchievementIds.keluargaBesar,
      name: 'Keluarga Besar',
      reward: 50,
    ),
    Achievement(
      id: AchievementIds.tumbuhDewasa,
      name: 'Tumbuh Dewasa',
      reward: 40,
    ),
    Achievement(id: AchievementIds.juragan, name: 'Juragan', reward: 20),
  ];
}
