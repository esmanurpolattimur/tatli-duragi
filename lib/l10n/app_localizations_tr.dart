// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tatlı Durağı';

  @override
  String get fridgeDesserts => 'Tatlılar';

  @override
  String get fridgeBoxing => 'Kutulama';

  @override
  String get fridgeShowBoxing => 'Kutulama rafı';

  @override
  String get fridgeShowDesserts => 'Tatlı tabanları';

  @override
  String get dessertEclair => 'Ekler';

  @override
  String get dessertCupcake => 'Cupcake';

  @override
  String get cupboardDoughCream => 'Hamur ve krema';

  @override
  String get cupboardDecor => 'Süsler';

  @override
  String get cupboardStrokes => 'Serpme ve soslar';

  @override
  String get headingDough => 'Hamur';

  @override
  String get headingCream => 'Krema';

  @override
  String get undo => 'Geri al';

  @override
  String get redo => 'Yinele';

  @override
  String get trash => 'Çöp';

  @override
  String get toFridge => 'Buzdolabına koy';

  @override
  String get openFridge => 'Buzdolabını aç ya da kapat';

  @override
  String get openCupboard => 'Dolabı aç ya da kapat';

  @override
  String get hintEmptyGrill => 'Buzdolabından bir taban sürükle';

  @override
  String get hintTapDessert => 'Hamura ya da kremaya dokun, süs sürükle';

  @override
  String get hintNoDessertShelf => 'Önce ızgaraya bir taban koy';

  @override
  String get rackEmpty => 'Raf boş';

  @override
  String get noticeOutsideMask => 'Süs tatlının üstüne bırakılmalı';

  @override
  String get noticeDecorRemoved => 'Süs kaldırıldı';

  @override
  String get noticeDecorLimit => 'Bu süsten en fazla 12 tane konabilir';

  @override
  String get noticeStrokeTooShort => 'Biraz daha uzun gezdir';

  @override
  String get noticeGrillBusy => 'Izgara dolu';

  @override
  String get noticeNoDessert => 'Önce ızgaraya bir taban koy';

  @override
  String get noticeRackFull => 'Raf dolu';

  @override
  String get noticeNotAllowed => 'Bu malzeme bu tatlıya uymuyor';

  @override
  String ingredientName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'eclair_dough_vanilla': 'Vanilyalı hamur',
      'eclair_glaze_dark': 'Bitter sır',
      'eclair_glaze_white': 'Beyaz sır',
      'eclair_powdered_sugar': 'Pudra şekeri',
      'eclair_cream_blueberry': 'Yaban mersinli krema',
      'eclair_cream_pistachio': 'Fıstıklı krema',
      'cupcake_dough_vanilla': 'Vanilyalı kek',
      'cupcake_dough_chocolate': 'Çikolatalı kek',
      'cupcake_dough_matcha': 'Matcha kek',
      'cupcake_cream_vanilla': 'Vanilyalı krema',
      'cupcake_cream_strawberry': 'Çilekli krema',
      'cupcake_cream_chocolate': 'Çikolatalı krema',
      'decor_cherry': 'Kiraz',
      'decor_orange': 'Portakal dilimi',
      'decor_banana': 'Muz dilimi',
      'decor_blueberry': 'Yaban mersini',
      'decor_hazelnut': 'Fındık',
      'decor_gummy': 'Jelibon',
      'decor_strawberry': 'Çilek',
      'decor_mint': 'Nane yaprağı',
      'sprinkle_rainbow': 'Gökkuşağı serpme',
      'sprinkle_chocolate': 'Çikolata serpme',
      'syrup_chocolate': 'Çikolata sosu',
      'syrup_caramel': 'Karamel sos',
      'syrup_strawberry': 'Çilek sosu',
      'syrup_lemon': 'Limon sosu',
      'syrup_orange': 'Portakal sosu',
      'syrup_coconut': 'Hindistan cevizi sosu',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String customerName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'nehir': 'Nehir',
      'tuna': 'Tuna',
      'safiye': 'Safiye Hanım',
      'aras': 'Aras',
      'defne': 'Defne',
      'kerem': 'Kerem',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String recipeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'classic_eclair': 'Klasik Ekler',
      'classic_cupcake': 'Klasik Cupcake',
      'special_nehir': 'Müze Durağı',
      'special_tuna': 'Gece Vardiyası',
      'special_safiye': 'Terzi Düğmesi',
      'special_aras': 'Portakal Ezgisi',
      'special_defne': 'Sera Cupcake\'i',
      'special_kerem': 'Saat Kulesi',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String boxColorName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'pink': 'Pembe',
      'blue': 'Mavi',
      'white': 'Beyaz',
      'yellow': 'Sarı',
      'green': 'Yeşil',
      'teal': 'Turkuaz',
      'lavender': 'Lavanta',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String familyName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'Berry': 'orman meyveli',
      'Candy': 'şekerleme',
      'Caramel': 'karamelli',
      'Chocolate': 'çikolatalı',
      'Citrus': 'narenciyeli',
      'Coconut': 'hindistan cevizli',
      'Fruit': 'meyveli',
      'Matcha': 'matchalı',
      'Mint': 'naneli',
      'Nut': 'fındık/fıstık',
      'Vanilla': 'vanilyalı',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String dayLabel(int day) {
    return 'Gün $day';
  }

  @override
  String levelLabel(int level) {
    return 'Svy $level';
  }

  @override
  String get menuButton => 'Menü';

  @override
  String get goKitchen => 'Mutfağa git';

  @override
  String get goCounter => 'Tezgâha dön';

  @override
  String get registerStart => 'Başla';

  @override
  String get registerNext => 'Sıradaki müşteri';

  @override
  String get registerPay => 'Ödeme';

  @override
  String get registerEndDay => 'Günü bitir';

  @override
  String get registerBusy => 'Sipariş hazırlanıyor';

  @override
  String get cardReader => 'Kart cihazı';

  @override
  String get cardTapHint => 'Kart cihazına dokun';

  @override
  String get orderGreeting => 'Merhaba! Şunu alabilir miyim?';

  @override
  String get orderReply => 'Hemen hazırlıyorum!';

  @override
  String get orderWaiting => 'Bekliyorum…';

  @override
  String get orderTypeMenu => 'Menüden';

  @override
  String get orderTypeExact => 'Benim tarifim';

  @override
  String get orderTypeCreative => 'Sürpriz yap';

  @override
  String orderBox(String color) {
    return 'Kutu: $color';
  }

  @override
  String get orderBoxAny => 'Kutu: Farketmez';

  @override
  String orderWanted(String family) {
    return '$family olsun';
  }

  @override
  String orderBanned(String family) {
    return '$family olmasın';
  }

  @override
  String quantity(int n) {
    return '×$n';
  }

  @override
  String get payCard => 'Kartla ödeyeceğim.';

  @override
  String payCash(String amount) {
    return 'Buyrun, $amount.';
  }

  @override
  String get resultPerfect => 'Kusursuz! Tam istediğim gibi.';

  @override
  String get resultGood => 'Çok güzel olmuş, teşekkürler.';

  @override
  String get resultOk => 'Fena değil.';

  @override
  String get resultSpoiled => 'Bu istediğim değildi…';

  @override
  String get resultTitlePerfect => 'Kusursuz';

  @override
  String get resultTitleGood => 'İyi';

  @override
  String get resultTitleOk => 'İdare eder';

  @override
  String get resultTitleSpoiled => 'Bozuk';

  @override
  String get farewell => 'Hoşça kal!';

  @override
  String get earnPrice => 'Satış';

  @override
  String get earnQuality => 'Kalite bonusu';

  @override
  String get earnTip => 'Bahşiş';

  @override
  String get earnExact => 'İstek bonusu';

  @override
  String get earnLost => 'Fazla verilen para üstü';

  @override
  String get earnTotal => 'Toplam';

  @override
  String earnXp(int xp) {
    return '+$xp XP';
  }

  @override
  String earnFriendship(String delta) {
    return 'Dostluk $delta';
  }

  @override
  String earnStreak(int n) {
    return 'Seri: $n';
  }

  @override
  String get tipLostWrongChange => 'Para üstü yanlış olduğu için bahşiş yok';

  @override
  String get cashTitle => 'Para üstü';

  @override
  String get cashPaid => 'Müşterinin verdiği';

  @override
  String get cashDue => 'Sipariş tutarı';

  @override
  String get cashChangeNeeded => 'Verilecek para üstü';

  @override
  String get cashTray => 'Şu anki para üstü';

  @override
  String get cashReset => 'Sıfırla';

  @override
  String get cashConfirm => 'Onayla';

  @override
  String cashShortWarning(String amount) {
    return 'Bir dakika, para üstü eksik! ($amount)';
  }

  @override
  String get cashHardHint => 'Tutarı kendin hesapla';

  @override
  String get boxesTab => 'Kutular';

  @override
  String get boxSize => 'Boy';

  @override
  String get boxPickHint => 'Dolaptan bir kutu seç';

  @override
  String get boxDropHint => 'Raftaki tatlıları kutuya sürükle';

  @override
  String get boxClose => 'Kapağı kapat';

  @override
  String get boxClosed => 'Kutu hazır! Tezgâhta ödemeyi al.';

  @override
  String get noticeBoxNoRoom => 'Kutuda yer yok, tatlı rafa döndü';

  @override
  String get noticeBoxMissing =>
      'Kutuda eksik tatlı var. Yine de kapatmak için tekrar bas.';

  @override
  String get noticeNoBox => 'Önce bir kutu seç';

  @override
  String get noticeNoOrder => 'Şu an bekleyen sipariş yok';

  @override
  String get settingsTitle => 'Menü';

  @override
  String get settingsContinue => 'Devam';

  @override
  String get settingsChange => 'Para üstü';

  @override
  String get changeAuto => 'Saymak istemiyorum';

  @override
  String get changeEasy => 'Kolay';

  @override
  String get changeNormal => 'Normal';

  @override
  String get changeHard => 'Zor';

  @override
  String get changeAutoInfo => 'Para üstü otomatik verilir';

  @override
  String get changeEasyInfo => 'Tutar yazılır, para üstü tam sayı';

  @override
  String get changeNormalInfo => 'Tutar yazılmaz, 0,50\'nin katı';

  @override
  String get changeHardInfo => 'Tutar yazılmaz, 0,05\'in katı';

  @override
  String get patience => 'Sabır';

  @override
  String get orderSlip => 'Sipariş fişi';

  @override
  String get cashShortWarningPlain => 'Bir dakika, para üstü eksik!';

  @override
  String seasonName(String season) {
    String _temp0 = intl.Intl.selectLogic(season, {
      's0': 'İlkbahar',
      's1': 'Yaz',
      's2': 'Sonbahar',
      's3': 'Kış',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String yearLabel(int year) {
    return 'Yıl $year';
  }

  @override
  String get clockClosed => 'Kapalı';

  @override
  String get shopClosedForCustomers => 'Dükkân kapandı. Günü bitirebilirsin.';

  @override
  String summaryTitle(int day) {
    return '$day. günün özeti';
  }

  @override
  String get summaryCustomers => 'Müşteri';

  @override
  String get summarySales => 'Satış';

  @override
  String get summaryTips => 'Bahşiş ve bonus';

  @override
  String get summaryCost => 'Malzeme gideri';

  @override
  String get summaryNet => 'Net kazanç';

  @override
  String get summaryXp => 'Kazanılan XP';

  @override
  String get summaryStreak => 'En uzun seri';

  @override
  String summaryLevelUp(int level) {
    return 'Seviye $level! Yeni ürünleri mağazadan satın alabilirsin.';
  }

  @override
  String get summarySaved => 'İlerleme kaydedildi.';

  @override
  String get copyCode => 'Kayıt kodunu kopyala';

  @override
  String get codeCopied => 'Kayıt kodu kopyalandı';

  @override
  String get newDay => 'Yeni gün';

  @override
  String get settingsSaveCode => 'Kayıt kodu';

  @override
  String get saveCodeInfo =>
      'Kod, son gün sonundaki ilerlemeyi taşır. Başka bir tarayıcıda yapıştırıp devam edebilirsin.';

  @override
  String get pasteCodeHint => 'Kodu buraya yapıştır';

  @override
  String get loadCode => 'Yükle';

  @override
  String get loadCodeConfirmTitle => 'Kayıt yüklensin mi?';

  @override
  String loadCodeConfirmBody(int day, String money) {
    return 'Gün $day, $money para. Şu anki ilerlemenin yerine geçecek.';
  }

  @override
  String get codeLoaded => 'Kayıt yüklendi';

  @override
  String codeError(String reason) {
    return 'Bu kod okunamadı ($reason). Mevcut kaydın değişmedi.';
  }

  @override
  String codeErrorReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'empty': 'boş',
      'prefix': 'başı yanlış',
      'shape': 'biçim bozuk',
      'encoding': 'içerik bozuk',
      'checksum': 'doğrulama tutmadı',
      'content': 'oyun verisi geçersiz',
      'other': 'bilinmiyor',
    });
    return '$_temp0';
  }

  @override
  String get newGame => 'Yeni oyun';

  @override
  String get newGameConfirmTitle => 'Yeni oyuna başlansın mı?';

  @override
  String get newGameConfirmBody =>
      'Tüm ilerleme silinecek. Önce kayıt kodunu kopyalamak isteyebilirsin.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get confirm => 'Evet';

  @override
  String furnitureName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wall_mint': 'Nane çizgili duvar',
      'wall_peach': 'Şeftali duvar',
      'wall_lilac': 'Leylak desenli duvar',
      'wall_sky': 'Gök mavisi duvar',
      'tile_cream': 'Krem karo',
      'tile_checker': 'Damalı karo',
      'tile_sage': 'Adaçayı karo',
      'table_white': 'Beyaz bistro masası',
      'table_red': 'Kırmızı bistro masası',
      'table_walnut': 'Ceviz masa',
      'awning_peach': 'Şeftali tente',
      'awning_mint': 'Nane tente',
      'awning_night': 'Gece tentesi',
      'counter_oak': 'Meşe tezgâh',
      'counter_rose': 'Gül pembesi tezgâh',
      'counter_marble': 'Mermer tezgâh',
      'cloth_linen': 'Keten örtü',
      'cloth_gingham': 'Kareli örtü',
      'cloth_lace': 'Dantel örtü',
      'reader_navy': 'Lacivert kart cihazı',
      'reader_coral': 'Mercan kart cihazı',
      'till_slate': 'Arduvaz kasa',
      'till_mint': 'Nane kasa',
      'till_brass': 'Pirinç kasa',
      'garland_none': 'Çelenksiz',
      'garland_flags': 'Bayrak çelenk',
      'garland_lights': 'Işık çelenk',
      'stand_slate': 'Kara tahta',
      'stand_green': 'Yeşil tahta',
      'stand_white': 'Beyaz pano',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String furnitureCategory(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wallpaper': 'Duvar kâğıdı',
      'kitchen_tile': 'Mutfak karosu',
      'tables': 'Masalar',
      'awning': 'Tente',
      'counter': 'Tezgâh',
      'cloth': 'Örtü',
      'card_reader': 'Kart cihazı',
      'till': 'Kasa',
      'garland': 'Çelenk',
      'menu_stand': 'Menü standı',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String tagName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'Vanilla': 'Vanilya',
      'Chocolate': 'Çikolata',
      'Sugar': 'Şeker',
      'Blueberry': 'Yaban mersini',
      'Pistachio': 'Antep fıstığı',
      'Matcha': 'Matcha',
      'Strawberry': 'Çilek',
      'Cherry': 'Kiraz',
      'Orange': 'Portakal',
      'Banana': 'Muz',
      'Hazelnut': 'Fındık',
      'Gummy': 'Jelibon',
      'Mint': 'Nane',
      'Caramel': 'Karamel',
      'Lemon': 'Limon',
      'Coconut': 'Hindistan cevizi',
      'Candy': 'Şekerleme',
      'Berry': 'Orman meyvesi',
      'Fruit': 'Meyve',
      'Nut': 'Kuruyemiş',
      'Citrus': 'Narenciye',
      'Brown': 'Kahverengi',
      'White': 'Beyaz',
      'Purple': 'Mor',
      'Green': 'Yeşil',
      'Pink': 'Pembe',
      'Red': 'Kırmızı',
      'Yellow': 'Sarı',
      'Blue': 'Mavi',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String customerRole(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'nehir': 'Tramvay müzesi rehberi',
      'tuna': 'Gece vardiyasında fırıncı',
      'safiye': 'Emekli terzi',
      'aras': 'Sokak müzisyeni',
      'defne': 'Botanik öğrencisi',
      'kerem': 'Saat tamircisi',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get bookButton => 'Kitap';

  @override
  String get bookTabMenu => 'Menü';

  @override
  String get bookTabCustomers => 'Müşteriler';

  @override
  String get bookTabGifts => 'Hediyeler';

  @override
  String get bookTabInfo => 'Bilgi';

  @override
  String get filterAll => 'Tümü';

  @override
  String get bookPrice => 'Menü fiyatı';

  @override
  String get bookProfit => 'Kusursuz siparişte kâr';

  @override
  String get bookSpace => 'Kutuda kapladığı yer';

  @override
  String bookSpaceValue(int n) {
    return '$n yer';
  }

  @override
  String get bookEffort => 'Emek';

  @override
  String get bookIngredients => 'Malzemeler';

  @override
  String get bookTotalCost => 'Toplam maliyet';

  @override
  String get rename => 'Yeniden adlandır';

  @override
  String get delete => 'Sil';

  @override
  String get deleteRecipeTitle => 'Tarif silinsin mi?';

  @override
  String deleteRecipeBody(String name) {
    return '\"$name\" menüden çıkarılacak.';
  }

  @override
  String get lastRecipeNotice => 'Menüde en az bir tarif kalmalı.';

  @override
  String get unknownCustomer => '???';

  @override
  String friendshipValue(int n) {
    return 'Dostluk $n/100';
  }

  @override
  String likesLabel(String what) {
    return 'Sever: $what';
  }

  @override
  String dislikesLabel(String what) {
    return 'Sevmez: $what';
  }

  @override
  String get tasteHidden => 'Zevkleri dostluk 40 olunca açılır';

  @override
  String get noGifts => 'Henüz hediye yok';

  @override
  String get infoOrdersTitle => 'Siparişler';

  @override
  String get infoOrders =>
      'Menüden: menüdeki bir tarifin aynısı. Benim tarifim: müşterinin tarif ettiği tatlı. Sürpriz yap: istenen tatlar olsun, istenmeyenler olmasın. Doğru tatlı, iç malzeme, süs ve kutu gerekir.';

  @override
  String get infoTimeTitle => 'Zaman';

  @override
  String get infoTime =>
      'Dükkân 08:00–20:00 açık. 20:00\'den sonra yeni müşteri gelmez; elindeki siparişi bitirip günü kapatırsın. Kitap ve menü açıkken saat ve sabır durur.';

  @override
  String get infoMoneyTitle => 'Para';

  @override
  String get infoMoney =>
      'Fiyat, malzeme maliyetinin iki katıdır. Malzeme gideri gün sonunda toplu ödenir. Bozuk sipariş yalnızca malzeme parasını getirir; eksik süsün parası alınmaz.';

  @override
  String get infoTipsTitle => 'Bahşiş';

  @override
  String get infoTips =>
      'Kusursuz, hızlı ve para üstü doğru siparişte bahşiş alırsın. Arka arkaya kusursuz siparişler bahşişi büyütür.';

  @override
  String get infoCustomersTitle => 'Müşteriler';

  @override
  String get infoCustomers =>
      'İyi hizmet dostluğu artırır, bozuk sipariş azaltır. Her müşterinin sevdiği ve sevmediği tatlar vardır.';

  @override
  String get chalkboardLabel => 'Menü tahtası: yeni tarif tasarla';

  @override
  String get chalkboardText => 'Yeni\ntarif';

  @override
  String get cargoBikeLabel => 'Kargo bisikleti: mağaza sokağına git';

  @override
  String get noticeStreetClosed =>
      'Mağaza sokağına yalnızca dükkân kapalıyken gidebilirsin.';

  @override
  String get noticeDesignBusy => 'Önce elindeki siparişi bitir.';

  @override
  String get designTips => 'İpuçları';

  @override
  String get designTipsBody =>
      'Buzdolabından bir taban sürükle, hamur ve kremayı seç, süsle. Bitince \"Tarifi kaydet\"e bas ve ad ver. Kaydedilen tarifi müşteriler menüden sipariş edebilir. Tasarlamak bedavadır; malzeme yalnızca satışta harcanır.';

  @override
  String get exitDesign => 'Çık';

  @override
  String get saveRecipe => 'Tarifi kaydet';

  @override
  String get recipeNameTitle => 'Tarife ad ver';

  @override
  String recipeDefaultName(String type, int n) {
    return '$type $n';
  }

  @override
  String recipeSaved(String name) {
    return '\"$name\" menüye eklendi.';
  }

  @override
  String get recipeNameEmpty => 'Bir ad yaz.';

  @override
  String get save => 'Kaydet';

  @override
  String get streetTitle => 'Mağaza sokağı';

  @override
  String get shopPastry => 'Pastacılık';

  @override
  String get shopFurniture => 'Mobilya';

  @override
  String get catIngredients => 'Malzemeler';

  @override
  String get catDecor => 'Süsler';

  @override
  String get catStrokes => 'Serpme ve Soslar';

  @override
  String get catBoxes => 'Kutular';

  @override
  String get statusOwned => 'Sahip';

  @override
  String get statusInUse => 'Kullanımda';

  @override
  String statusLevel(int n) {
    return 'Svy $n';
  }

  @override
  String get perUseCost => 'Kullanım başı maliyet';

  @override
  String get tagFlavor => 'Tat';

  @override
  String get tagFamily => 'Aile';

  @override
  String get tagColor => 'Renk';

  @override
  String buyFor(String price) {
    return 'Satın al · $price';
  }

  @override
  String get useItem => 'Kullan';

  @override
  String boughtItem(String name) {
    return '$name alındı.';
  }

  @override
  String get buyNoMoney => 'Paran yetmiyor.';

  @override
  String buyLocked(int n) {
    return 'Seviye $n gerekiyor.';
  }

  @override
  String boxItemName(String color) {
    return '$color kutu';
  }

  @override
  String get pickAnItem => 'Ayrıntı için bir ürüne dokun';

  @override
  String levelUpTitle(int n) {
    return 'Seviye $n!';
  }

  @override
  String get levelUpBody => 'Bu ürünleri artık mağazadan satın alabilirsin:';

  @override
  String get levelUpNothing =>
      'Bu seviyede yeni ürün yok; dükkânın büyümeye devam ediyor.';

  @override
  String get ok => 'Tamam';

  @override
  String get dessertBase => 'Taban';

  @override
  String sceneTitle(String unlock) {
    String _temp0 = intl.Intl.selectLogic(unlock, {
      'info': 'Biraz daha tanışalım',
      'taste': 'Bir zevk itirafı',
      'gift': 'Sana bir hediye',
      'story': 'Özel bir hikâye',
      'recipe': 'Özel bir tarif',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String sceneFriendship(int n) {
    return 'Dostluk $n';
  }

  @override
  String sceneGiftReward(String name) {
    return 'Hediye kitaba eklendi: $name';
  }

  @override
  String sceneRecipeReward(String name) {
    return 'Menüne yeni tarif eklendi: $name';
  }

  @override
  String get sceneInfoReward => 'Kitapta yeni bir bilgi açıldı.';

  @override
  String get sceneTasteReward => 'Kitapta zevkleri açıldı.';

  @override
  String get sceneStoryReward => 'Bu hikâyeyi yalnızca dostları duyar.';

  @override
  String infoLocked(int n) {
    return 'Dostluk $n olunca açılır';
  }

  @override
  String get customerFacts => 'Bilgiler';

  @override
  String get customerTastes => 'Zevkleri';

  @override
  String nextMilestone(int n) {
    return 'Sonraki: dostluk $n';
  }

  @override
  String giftFrom(String name) {
    return '$name verdi';
  }

  @override
  String get pickACustomer => 'Bir müşteriye dokun';

  @override
  String get tutorialTitle => 'Öğretici';

  @override
  String tutorialText(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'welcome':
          'Tatlı Durağı\'na hoş geldin! Önce menüne kendi tarifini ekleyelim, sonra ilk müşterine bakalım.',
      'board': 'Menü tabelasına dokun: yeni tarifler burada tasarlanır.',
      'designBase': 'Cupcake\'i ızgaraya sürükle (ya da üstüne dokun).',
      'designCream': 'Kremaya dokun; dolap yalnızca kremaları gösterir.',
      'designPick': 'Dolaptan çilekli kremayı seç.',
      'closeCupboard': 'Dolabı kapat: kenarındaki tutamağa dokun.',
      'saveRecipe': 'Tarifi kaydet ve ona bir ad ver.',
      'exitDesign': 'Çık\'a dokunup tezgâha dön.',
      'book':
          'Kitapta menün, müşterilerin, hediyeler ve kurallar durur. Ne zaman istersen aç.',
      'street':
          'Dükkân kapalıyken kargo bisikletiyle alışverişe çıkarsın: malzeme, kutu ve mobilya.',
      'start': 'Başla\'ya bas; ilk müşterin geliyor.',
      'accept':
          'Siparişi dinle ve kabul et. Sabır şimdi başlar ama öğreticide azalmaz.',
      'slip':
          'Fiş hep yukarıda durur: ne istendiğini buradan okursun. Dokunursan büyür.',
      'kitchen': 'Mutfağa git.',
      'base': 'Cupcake\'i ızgaraya koy.',
      'dough': 'Fişte çikolatalı hamur yazıyor. Hamura dokun.',
      'doughPick': 'Çikolatalı hamuru seç.',
      'cream': 'Şimdi kremaya dokun.',
      'creamPick': 'Çilekli kremayı seç.',
      'decorTab': 'Süsler sekmesini aç.',
      'cherry': 'Kirazı seç ya da tatlının üstüne sürükle.',
      'cherryPlace': 'Kirazı koymak için kremanın tepesine dokun.',
      'fridge': 'Tatlı hazır. Buzdolabına koy.',
      'box': 'Bir kutu seç; bu siparişte renk farketmez.',
      'boxIn': 'Tatlıyı raftan kutuya koy: dokun ya da sürükle.',
      'lid': 'Kapağı kapat.',
      'counter': 'Tezgâha dön.',
      'pay': 'Kutuyu ver: Ödeme\'ye bas.',
      'card': 'Müşteri kartla ödüyor. Kart okuyucuya dokun.',
      'farewell': 'Müşteriyle vedalaş.',
      'done':
          'Hazırsın! Bundan sonrası sende. Öğreticiyi menüden yeniden açabilirsin.',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get tutorialSkip => 'Atla';

  @override
  String get tutorialNext => 'İleri';

  @override
  String get tutorialFinish => 'Bitir';

  @override
  String get tutorialAskTitle => 'Öğreticiyle başlayalım mı?';

  @override
  String get tutorialAskBody =>
      'Kısa bir turla tarif tasarlamayı ve ilk siparişi birlikte yapalım. İstersen atlayabilir, sonra menüden açabilirsin.';

  @override
  String get tutorialAskYes => 'Başlayalım';

  @override
  String get tutorialAskNo => 'Atla';

  @override
  String get menuTutorial => 'Öğreticiyi başlat';

  @override
  String get tutorialOnlyAtDayStart =>
      'Öğretici, gün başında (Başla\'ya basmadan önce) açılabilir.';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String languageName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'tr': 'Türkçe',
      'en': 'English',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get settingsSound => 'Ses';

  @override
  String get musicVolume => 'Müzik';

  @override
  String get sfxVolume => 'Efektler';

  @override
  String get settingsAccess => 'Erişilebilirlik';

  @override
  String get reduceMotion => 'Hareketi azalt';

  @override
  String get reduceMotionInfo => 'Kayma ve zıplama animasyonları kapanır.';

  @override
  String get untimedMode => 'Süresiz mod';

  @override
  String get untimedModeInfo => 'Sabır azalmaz; geri kalan her şey aynı.';

  @override
  String get settingsTutorial => 'Öğretici';
}
