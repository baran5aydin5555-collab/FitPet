class FitPetContent {
  const FitPetContent({required this.id, required this.category, required this.title, required this.description});
  final int id;
  final String category;
  final String title;
  final String description;
}

const _exerciseMoves = ['Goblet squat','Dambıl row','Şınav','Romanian deadlift','Omuz press','Lateral raise','Biceps curl','Triceps extension','Glute bridge','Step-up','Reverse lunge','Plank','Dead bug','Calf raise','Lat pulldown','Bench press','Leg press','Hip thrust','Bulgarian split squat','Face pull','Cable row','Incline press','Mountain climber','Bird dog','Side plank','Wall sit','Dumbbell pullover','Chest fly','Hammer curl','Good morning'];
const _exerciseGoals = ['kontrollü teknik','kuvvet temeli','kas dayanıklılığı','denge ve koordinasyon','hareket açıklığı','gövde kontrolü','tek taraflı güç','yavaş negatif tekrar','stabilizasyon','başlangıç pratiği'];
const _exerciseCues = ['Her tekrarda formunu koru; acele etme.','Hareket boyunca nefesini düzenli kullan.','Ağırlığı kontrol et, savurarak kaldırma.','Ağrısız hareket aralığında çalış.','Setler arasında ihtiyacın kadar dinlen.','Önce tekniği oturt, sonra zorluğu artır.','Gövdeni dengeli ve sabit tut.','Son tekrarda da kontrollü ol.','Hareketi rahatça yönetebildiğin seviyede seç.','Antrenman sonunda nasıl hissettiğini not et.'];
const _mealProteins = ['Tavuk','Hindi','Yumurta','Somon','Ton balığı','Nohut','Mercimek','Kuru fasulye','Yoğurt','Lor peyniri','Tofu','Kefir','Karides','Yağsız dana','Beyaz peynir','Kinoa','Edamame','Barbunya','Süzme yoğurt','Yeşil mercimek'];
const _mealSides = ['bulgur ve yeşillik','tam tahıllı makarna','fırın sebzeler','yoğurtlu salata','esmer pirinç','avokadolu salata','mevsim sebzeleri','tam buğday lavaş','zeytinyağlı sebze','karabuğday'];
const _mealMethods = ['ızgara tabak','fırın kasesi','pratik öğle öğünü','doyurucu akşam tabağı','tek tencere yemeği','soğuk öğün kasesi','hafif akşam alternatifi','önceden hazırlanabilir öğün','renkli salata','ev yapımı dürüm'];
const _recoveryActivities = ['hafif yürüyüş','kalça mobilitesi','omuz mobilitesi','nazik esneme','nefes egzersizi','ayak bileği mobilitesi','thoracic rotation','hafif bisiklet','tam vücut mobilitesi','rahat tempo yüzme','dinlenme molası','ekran molası','açık hava molası','gevşeme rutini','boyun hareket açıklığı','hamstring mobilitesi','göğüs açma','denge çalışması','foam roller rutini','uyku hazırlığı'];
const _recoveryFocus = ['antrenman sonrası toparlanma','hareket açıklığını koruma','günlük hareketlilik','stresi azaltma','eklem konforu','aktif dinlenme','duruş farkındalığı','nefes ritmi','uyku rutinini destekleme','bedeni dinleme'];
const _recoveryDurations = ['3 dakikalık','5 dakikalık','8 dakikalık','10 dakikalık','12 dakikalık','15 dakikalık','kısa','rahat tempolu','başlangıç seviyesi','ekipmansız'];
const _nutritionFoods = ['yulaf','yoğurt','yumurta','nohut','mercimek','tam tahıllı ekmek','muz','orman meyveleri','ıspanak','brokoli','zeytinyağı','ceviz','badem','kefir','bulgur','kinoa','tatlı patates','avokado','domates','salatalık'];
const _nutritionPairs = ['protein kaynağıyla eşleştir','lif içeren sebzeler ekle','tam tahıllı seçenekle tamamla','mevsim meyvesiyle çeşitlendir','su tüketimini ihmal etme','porsiyonunu ihtiyacına göre ayarla','farklı renklerde sebzeler seç','yavaş yiyip tokluk sinyallerini izle','evde kolay hazırlanacak şekilde planla','öğün düzenine uygun kullan'];
const _nutritionSlots = ['kahvaltı fikri','ara öğün fikri','öğle yemeği fikri','akşam yemeği fikri','antrenman öncesi fikir','antrenman sonrası fikir','pratik mutfak önerisi','alışveriş listesi notu','haftalık hazırlık fikri','dengeli tabak önerisi'];
const _petOpeners = ['Bugün küçük bir adım atalım.','İstikrar, mükemmel olmaktan daha değerli.','Vücudunun verdiği sinyalleri dinle.','Kendine ayırdığın zaman kıymetli.','Bugün dünden biraz daha bilinçli ol.','Mola vermek de planın bir parçası.','Hedefini küçük parçalara bölelim.','Güçlü alışkanlıklar zamanla kurulur.','Her antrenmanın bir amacı olsun.','Kendine karşı sabırlı davran.','Bugün enerjini akıllıca kullanalım.','İlerlemeni sadece tartıyla ölçme.','Tekniğin, ağırlıktan önce gelir.','Su içmeyi hatırlatmamı ister misin?','Bir öğün her şeyi belirlemez.','Dinlenme gününü de sahiplen.','Küçük kazanımlar birikir.','Planını hayatına uyarlayabiliriz.','Bugün nasıl hissettiğin önemli.','Birlikte sürdürülebilir ilerleyelim.'];
const _petNudges = ['Önce ısınmayı unutma.','Bugün bir bardak suyla başlayabilirsin.','Set aralarında nefesini toparla.','Öğünlerine renk katmayı dene.','Kısa bir yürüyüş bile iyi bir başlangıç.','Uyku saatini mümkün olduğunca sabitle.','Hareketleri kontrollü yap.','Kendine gerçekçi bir hedef koy.','Açlık ve tokluk sinyallerine kulak ver.','Gelişimini küçük notlarla takip et.'];
const _petClosings = ['Ben buradayım, devam edelim! 🦊','Bugün kendinle gurur duyabilirsin. 💚','Yarın yeniden görüşürüz!','Adım adım, acele etmeden.','Unutma, sürdürülebilirlik en önemlisi.'];

List<FitPetContent> buildFitPetLibrary() {
  final items = <FitPetContent>[];
  void add(String category, String title, String description) => items.add(FitPetContent(id: items.length + 1, category: category, title: title, description: description));
  for (final move in _exerciseMoves) { for (final goal in _exerciseGoals) { for (final cue in _exerciseCues) { add('Egzersiz', '$move • $goal', cue); } } }
  for (final protein in _mealProteins) { for (final side in _mealSides) { for (final method in _mealMethods) { add('Yemek fikri', '$protein ile $side • $method', 'Bir protein kaynağını sebze ve uygun bir karbonhidrat seçeneğiyle birleştir. Porsiyonları kişisel ihtiyacına göre ayarla.'); } } }
  for (final activity in _recoveryActivities) { for (final focus in _recoveryFocus) { for (final duration in _recoveryDurations) { add('Toparlanma', '$duration $activity', '$focus için nazik bir seçenek. Rahatsızlık veya ağrı hissedersen hareketi bırak ve zorlamadan dinlen.'); } } }
  for (final food in _nutritionFoods) { for (final pair in _nutritionPairs) { for (final slot in _nutritionSlots) { add('Beslenme', '$food • $slot', 'İpucu: $pair. Tek bir besini mucize gibi görme; çeşitlilik ve genel beslenme düzeni önemlidir.'); } } }
  for (final opener in _petOpeners) { for (final nudge in _petNudges) { for (final closing in _petClosings) { add('Koç mesajı', opener, '$nudge $closing'); } } }
  return List.unmodifiable(items);
}

final fitPetContentLibrary = buildFitPetLibrary();

List<FitPetContent> searchFitPetContent(String query, {String? category}) {
  final normalized = query.trim().toLowerCase();
  return fitPetContentLibrary.where((item) {
    final matchesCategory = category == null || item.category == category;
    final matchesQuery = normalized.isEmpty || item.title.toLowerCase().contains(normalized) || item.description.toLowerCase().contains(normalized) || item.category.toLowerCase().contains(normalized);
    return matchesCategory && matchesQuery;
  }).toList();
}
