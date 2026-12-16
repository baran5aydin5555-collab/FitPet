class FitPetContent {
  const FitPetContent({required this.id, required this.category, required this.title, required this.description});
  final int id;
  final String category;
  final String title;
  final String description;
}

// A deliberately curated starter library: every entry is distinct and useful.
// The catalogue grows by adding reviewed content, never by multiplying templates.
const fitPetContentLibrary = <FitPetContent>[
  FitPetContent(id: 1, category: 'Egzersiz', title: 'Goblet squat', description: 'Dambılı göğüs hizasında tut. Ayaklarını omuz genişliğinde aç, kalçanı geriye ve aşağı indir. Dizlerini ayak parmaklarının yönünde tut; topuklarını yerden kaldırmadan yüksel. 2–3 set, 8–12 kontrollü tekrar iyi bir başlangıç aralığıdır.'),
  FitPetContent(id: 2, category: 'Egzersiz', title: 'Dambıl row', description: 'Bir elini sehpaya dayayıp sırtını nötr konumda tut. Dambılı dirseğini kalçana doğru götürerek çek; omzunu kulağına yükseltme. Ağırlığı savurmadan indir. 2–3 set, her kol için 8–12 tekrar uygula.'),
  FitPetContent(id: 3, category: 'Egzersiz', title: 'Şınav', description: 'Ellerini omuzlarının biraz dışına yerleştir. Başından topuklarına kadar gövdeni düz tut; dirseklerini kontrollü bükerek alçal ve zemini it. Zor gelirse ellerini yükseltilmiş sağlam bir yüzeye koy. 2–3 set, formun bozulmadan yapabildiğin tekrar.'),
  FitPetContent(id: 4, category: 'Egzersiz', title: 'Romanian deadlift', description: 'Dizlerini hafif bük, ağırlığı bacaklarına yakın tut. Kalçanı geriye gönderirken gövdeni öne eğ ve sırtını nötr koru. Arka bacakta gerilme hissettiğinde kalçanı öne getirerek yüksel. Belini yuvarlama.'),
  FitPetContent(id: 5, category: 'Egzersiz', title: 'Lat pulldown', description: 'Barı omuz genişliğinden biraz daha açık kavra. Göğsünü açık tutarak barı üst göğse doğru çek; gövdeni geriye savurma. Yukarı dönüşü yavaşça kontrol et. 2–3 set, 8–12 tekrar.'),
  FitPetContent(id: 6, category: 'Egzersiz', title: 'Dumbbell shoulder press', description: 'Dambılları omuz hizasında başlat. Karın kaslarını sıkıp belini aşırı çukurlaştırmadan ağırlıkları yukarı it. Dirsekleri kontrollü indir. Omuzda ağrı oluşursa hareket aralığını azalt veya bırak.'),
  FitPetContent(id: 7, category: 'Egzersiz', title: 'Lateral raise', description: 'Dambılları yanlarında tut, dirseklerini hafif bük. Kollarını omuz hizasına kadar yana kaldır; omuzlarını yukarı çekme ve ağırlığı savurma. Hafif ağırlıkla 2–3 set, 12–15 tekrar.'),
  FitPetContent(id: 8, category: 'Egzersiz', title: 'Plank', description: 'Dirseklerini omuzlarının altına yerleştir. Baş, sırt, kalça ve topuklarını aynı hizada tut; karnını ve kalçanı sık. Belin çökmeye başlarsa seti bitir. 3 tur, 15–40 saniye.'),
  FitPetContent(id: 9, category: 'Egzersiz', title: 'Hip thrust', description: 'Kürek kemiklerini sabit bir sehpaya dayayıp ayaklarını yere yerleştir. Kalçanı yukarı kaldırırken kaburgalarını aşağıda tut; tepede kalçanı sık. Belini aşırı geriye bükme.'),
  FitPetContent(id: 10, category: 'Egzersiz', title: 'Bulgarian split squat', description: 'Arka ayağını alçak ve sabit bir sehpaya koy. Öndeki ayağının tamamına basarak kontrollü alçal ve yüksel. Denge için önce vücut ağırlığıyla çalış; her iki tarafı eşit uygula.'),
  FitPetContent(id: 11, category: 'Egzersiz', title: 'Face pull', description: 'Kabloyu yüz hizasına ayarla ve ip tutacağı kullan. İpi yüzüne doğru çekerken dirseklerini dışarı aç, omuzlarını aşağıda tut. Geri dönüşü kontrollü yap; hareketi belinden ivme alarak yapma.'),
  FitPetContent(id: 12, category: 'Egzersiz', title: 'Dead bug', description: 'Sırtüstü yat, kollarını tavana kaldır ve dizlerini 90 derece bük. Bel boşluğunu kontrollü koruyarak karşı kol ve bacağını uzat. Taraf değiştir; belin yerden ayrılıyorsa hareket mesafesini kısalt.'),
  FitPetContent(id: 13, category: 'Yemek fikri', title: 'Tavuklu bulgur kasesi', description: 'Izgara tavuk göğsünü pişmiş bulgur, salatalık, domates ve yeşillikle birleştir. Limon ve yoğurtla pratik bir sos hazırla. Porsiyonları açlık, hedef ve günlük ihtiyacına göre ayarla.'),
  FitPetContent(id: 14, category: 'Yemek fikri', title: 'Yoğurtlu yulaf kasesi', description: 'Yulafı yoğurt veya sütle karıştır. Üzerine muz ya da mevsim meyvesi, ceviz ve tarçın ekle. Önceden hazırlayıp buzdolabında bekletebilirsin.'),
  FitPetContent(id: 15, category: 'Yemek fikri', title: 'Mercimekli sebze tabağı', description: 'Haşlanmış yeşil mercimeği fırınlanmış sebzeler, yeşillik ve limonla birleştir. İstersen yanında yoğurt veya tam tahıllı ekmek kullan.'),
  FitPetContent(id: 16, category: 'Yemek fikri', title: 'Ton balıklı tam buğday dürüm', description: 'Ton balığını süz, yoğurt, limon ve karabiberle karıştır. Tam buğday lavaşa marul, domates ve salatalıkla sar. Tuz miktarına dikkat et.'),
  FitPetContent(id: 17, category: 'Yemek fikri', title: 'Yumurtalı sebzeli omlet', description: 'Yumurtayı ıspanak, biber ve domatesle tavada pişir. Yanına tam tahıllı ekmek ve mevsim yeşilliği ekleyerek öğünü tamamla.'),
  FitPetContent(id: 18, category: 'Yemek fikri', title: 'Somon ve fırın sebze', description: 'Somonu limon ve baharatla fırında pişir. Yanına brokoli, havuç ve patates gibi sebzeler ekle. Pişirme yağını ölçülü kullan.'),
  FitPetContent(id: 19, category: 'Yemek fikri', title: 'Nohutlu Akdeniz salatası', description: 'Haşlanmış nohudu domates, salatalık, maydanoz ve az miktarda beyaz peynirle karıştır. Zeytinyağı ve limon ekle; tek başına veya yan öğün olarak tüket.'),
  FitPetContent(id: 20, category: 'Yemek fikri', title: 'Lor peynirli tost', description: 'Tam tahıllı ekmeğe lor peyniri, domates ve roka ekle. Tost makinesinde ısıt. Yanına ayran veya meyve ekleyerek öğünü çeşitlendirebilirsin.'),
  FitPetContent(id: 21, category: 'Beslenme', title: 'Protein kaynaklarını çeşitlendir', description: 'Yumurta, yoğurt, balık, tavuk, baklagiller ve tofu gibi farklı kaynakları kullan. Her öğünde aynı besine bağlı kalmak zorunda değilsin.'),
  FitPetContent(id: 22, category: 'Beslenme', title: 'Lif alımını kademeli artır', description: 'Sebze, meyve, baklagil ve tam tahılları öğünlerine ekle. Lif miktarını birden artırmak yerine yavaş ilerle ve yeterli sıvı tüket.'),
  FitPetContent(id: 23, category: 'Beslenme', title: 'Antrenman öncesi öğün', description: 'Antrenmandan önce sana iyi gelen, sindirimi rahat bir karbonhidrat ve protein içeren öğün seç. Zamanlamayı ve porsiyonu kişisel toleransına göre ayarla.'),
  FitPetContent(id: 24, category: 'Beslenme', title: 'Antrenman sonrası toparlanma öğünü', description: 'Antrenmandan sonra protein kaynağı ve karbonhidrat içeren normal bir öğün tüketebilirsin. Özel ürün şart değil; günlük toplam beslenme düzeni daha önemlidir.'),
  FitPetContent(id: 25, category: 'Beslenme', title: 'Su tüketimini gün içine yay', description: 'Suyu tek seferde yüklenmek yerine gün boyunca düzenli iç. Sıcaklık, terleme, aktivite ve kişisel ihtiyaçların miktarı değiştirir.'),
  FitPetContent(id: 26, category: 'Beslenme', title: 'Tabak dengesi kur', description: 'Öğünlerinde sebze veya meyveye, protein kaynağına ve tahıl ya da nişastalı bir besine yer ver. Kesin oranlar yerine sürdürülebilir çeşitliliği hedefle.'),
  FitPetContent(id: 27, category: 'Beslenme', title: 'Öğün atladığında telafi baskısı kurma', description: 'Bir öğünün planlandığı gibi gitmemesi bütün günü bozmaz. Sonraki öğününde normal düzenine dön; aşırı kısıtlama veya cezalandırıcı egzersiz yapma.'),
  FitPetContent(id: 28, category: 'Toparlanma', title: 'Antrenman sonrası hafif yürüyüş', description: 'Antrenman bittikten sonra 5–10 dakika rahat tempoda yürü. Nefesinin normale dönmesine izin ver; bunu zorunlu bir kalori yakma seansı gibi görme.'),
  FitPetContent(id: 29, category: 'Toparlanma', title: 'Kalça mobilitesi', description: 'Destek alarak kontrollü kalça daireleri ve hafif lunge pozisyonunda mobilite yap. Keskin ağrıya gitme; her iki tarafı rahat aralıkta çalıştır.'),
  FitPetContent(id: 30, category: 'Toparlanma', title: 'Omuz ve göğüs açma', description: 'Kapı eşiğinde ön kolunu dayayıp gövdeni hafifçe çevir. Omuz önünde nazik bir gerilme hisset; uyuşma veya ağrı olursa bırak.'),
  FitPetContent(id: 31, category: 'Toparlanma', title: 'Uyku öncesi sakinleşme', description: 'Yatmadan önce ekran parlaklığını azalt, odanı serin ve karanlık tutmaya çalış. Mümkün olduğunca benzer saatlerde yatıp kalkmak rutin kurmana yardımcı olur.'),
  FitPetContent(id: 32, category: 'Toparlanma', title: 'Dinlenme gününü planla', description: 'Her gün yoğun antrenman yapmak gerekmez. Dinlenme gününde hafif yürüyüş veya rahat mobilite seçebilir, yorgun hissediyorsan tamamen dinlenebilirsin.'),
  FitPetContent(id: 33, category: 'Toparlanma', title: 'Isınma rutini', description: 'Antrenmandan önce 5–10 dakika hafif hareket et ve çalışacağın eklemleri kontrollü şekilde hazırla. İlk çalışma setlerinde ağırlığı kademeli artır.'),
  FitPetContent(id: 34, category: 'Toparlanma', title: 'Yorgunluğu takip et', description: 'Uyku, kas yorgunluğu, motivasyon ve performansını kısa notlarla kaydet. Sürekli düşen performans veya geçmeyen ağrı varsa yükü azaltıp destek al.'),
  FitPetContent(id: 35, category: 'Koç mesajı', title: 'Tekniğin önce gelir', description: 'Bugün ağırlığı artırmak zorunda değilsin. Kontrollü tekrarlar ve düzgün hareket aralığı uzun vadede daha sağlam temel kurar.'),
  FitPetContent(id: 36, category: 'Koç mesajı', title: 'Küçük adım görevi', description: 'Bugün 10 dakikalık yürüyüş, bir öğününü planlamak veya su şişeni doldurmak gibi tek bir uygulanabilir hedef seç. Tamamlayınca kendine kredi ver.'),
  FitPetContent(id: 37, category: 'Koç mesajı', title: 'Dinlenmek de ilerlemedir', description: 'Kasların ve zihnin toparlanmaya ihtiyaç duyar. Planındaki dinlenme gününü suçluluk duymadan kullan; yarın daha hazır olabilirsin.'),
  FitPetContent(id: 38, category: 'Koç mesajı', title: 'Tartı tek ölçüt değil', description: 'Gelişimini antrenman kayıtları, enerji, uyku, dayanıklılık ve alışkanlıklarınla birlikte değerlendir. Günlük ağırlık dalgalanmaları normaldir.'),
  FitPetContent(id: 39, category: 'Koç mesajı', title: 'Bugün nasıl hissediyorsun?', description: 'Enerjin düşükse planı hafifletmek başarısızlık değildir. Kendini iyi hissediyorsan da tekniği ve toparlanmayı önceliklendir.'),
  FitPetContent(id: 40, category: 'Koç mesajı', title: 'İstikrar mükemmellikten önemli', description: 'Bir gün kaçırmak bütün emeğini silmez. Bir sonraki uygun zamanda rutinine geri dön; küçük tekrarlar büyük alışkanlıklar oluşturur.'),
];

List<FitPetContent> searchFitPetContent(String query, {String? category}) {
  final normalized = query.trim().toLowerCase();
  return fitPetContentLibrary.where((item) {
    final matchesCategory = category == null || item.category == category;
    final matchesQuery = normalized.isEmpty ||
        item.title.toLowerCase().contains(normalized) ||
        item.description.toLowerCase().contains(normalized) ||
        item.category.toLowerCase().contains(normalized);
    return matchesCategory && matchesQuery;
  }).toList();
}
