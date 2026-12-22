import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tatlı Durağı'**
  String get appTitle;

  /// No description provided for @fridgeDesserts.
  ///
  /// In tr, this message translates to:
  /// **'Tatlılar'**
  String get fridgeDesserts;

  /// No description provided for @fridgeBoxing.
  ///
  /// In tr, this message translates to:
  /// **'Kutulama'**
  String get fridgeBoxing;

  /// No description provided for @fridgeShowBoxing.
  ///
  /// In tr, this message translates to:
  /// **'Kutulama rafı'**
  String get fridgeShowBoxing;

  /// No description provided for @fridgeShowDesserts.
  ///
  /// In tr, this message translates to:
  /// **'Tatlı tabanları'**
  String get fridgeShowDesserts;

  /// No description provided for @dessertEclair.
  ///
  /// In tr, this message translates to:
  /// **'Ekler'**
  String get dessertEclair;

  /// No description provided for @dessertCupcake.
  ///
  /// In tr, this message translates to:
  /// **'Cupcake'**
  String get dessertCupcake;

  /// No description provided for @cupboardDoughCream.
  ///
  /// In tr, this message translates to:
  /// **'Hamur ve krema'**
  String get cupboardDoughCream;

  /// No description provided for @cupboardDecor.
  ///
  /// In tr, this message translates to:
  /// **'Süsler'**
  String get cupboardDecor;

  /// No description provided for @cupboardStrokes.
  ///
  /// In tr, this message translates to:
  /// **'Serpme ve soslar'**
  String get cupboardStrokes;

  /// No description provided for @headingDough.
  ///
  /// In tr, this message translates to:
  /// **'Hamur'**
  String get headingDough;

  /// No description provided for @headingCream.
  ///
  /// In tr, this message translates to:
  /// **'Krema'**
  String get headingCream;

  /// No description provided for @undo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In tr, this message translates to:
  /// **'Yinele'**
  String get redo;

  /// No description provided for @trash.
  ///
  /// In tr, this message translates to:
  /// **'Çöp'**
  String get trash;

  /// No description provided for @toFridge.
  ///
  /// In tr, this message translates to:
  /// **'Buzdolabına koy'**
  String get toFridge;

  /// No description provided for @openFridge.
  ///
  /// In tr, this message translates to:
  /// **'Buzdolabını aç ya da kapat'**
  String get openFridge;

  /// No description provided for @openCupboard.
  ///
  /// In tr, this message translates to:
  /// **'Dolabı aç ya da kapat'**
  String get openCupboard;

  /// No description provided for @hintEmptyGrill.
  ///
  /// In tr, this message translates to:
  /// **'Buzdolabından bir taban sürükle'**
  String get hintEmptyGrill;

  /// No description provided for @hintTapDessert.
  ///
  /// In tr, this message translates to:
  /// **'Hamura ya da kremaya dokun, süs sürükle'**
  String get hintTapDessert;

  /// No description provided for @hintNoDessertShelf.
  ///
  /// In tr, this message translates to:
  /// **'Önce ızgaraya bir taban koy'**
  String get hintNoDessertShelf;

  /// No description provided for @rackEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Raf boş'**
  String get rackEmpty;

  /// No description provided for @noticeOutsideMask.
  ///
  /// In tr, this message translates to:
  /// **'Süs tatlının üstüne bırakılmalı'**
  String get noticeOutsideMask;

  /// No description provided for @noticeDecorRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Süs kaldırıldı'**
  String get noticeDecorRemoved;

  /// No description provided for @noticeDecorLimit.
  ///
  /// In tr, this message translates to:
  /// **'Bu süsten en fazla 12 tane konabilir'**
  String get noticeDecorLimit;

  /// No description provided for @noticeStrokeTooShort.
  ///
  /// In tr, this message translates to:
  /// **'Biraz daha uzun gezdir'**
  String get noticeStrokeTooShort;

  /// No description provided for @noticeGrillBusy.
  ///
  /// In tr, this message translates to:
  /// **'Izgara dolu'**
  String get noticeGrillBusy;

  /// No description provided for @noticeNoDessert.
  ///
  /// In tr, this message translates to:
  /// **'Önce ızgaraya bir taban koy'**
  String get noticeNoDessert;

  /// No description provided for @noticeRackFull.
  ///
  /// In tr, this message translates to:
  /// **'Raf dolu'**
  String get noticeRackFull;

  /// No description provided for @noticeNotAllowed.
  ///
  /// In tr, this message translates to:
  /// **'Bu malzeme bu tatlıya uymuyor'**
  String get noticeNotAllowed;

  /// Name of an ingredient by its id in ingredients.json
  ///
  /// In tr, this message translates to:
  /// **'{id, select, eclair_dough_vanilla{Vanilyalı hamur} eclair_glaze_dark{Bitter sır} eclair_glaze_white{Beyaz sır} eclair_powdered_sugar{Pudra şekeri} eclair_cream_blueberry{Yaban mersinli krema} eclair_cream_pistachio{Fıstıklı krema} cupcake_dough_vanilla{Vanilyalı kek} cupcake_dough_chocolate{Çikolatalı kek} cupcake_dough_matcha{Matcha kek} cupcake_cream_vanilla{Vanilyalı krema} cupcake_cream_strawberry{Çilekli krema} cupcake_cream_chocolate{Çikolatalı krema} decor_cherry{Kiraz} decor_orange{Portakal dilimi} decor_banana{Muz dilimi} decor_blueberry{Yaban mersini} decor_hazelnut{Fındık} decor_gummy{Jelibon} decor_strawberry{Çilek} decor_mint{Nane yaprağı} sprinkle_rainbow{Gökkuşağı serpme} sprinkle_chocolate{Çikolata serpme} syrup_chocolate{Çikolata sosu} syrup_caramel{Karamel sos} syrup_strawberry{Çilek sosu} syrup_lemon{Limon sosu} syrup_orange{Portakal sosu} syrup_coconut{Hindistan cevizi sosu} other{?}}'**
  String ingredientName(String id);

  /// No description provided for @customerName.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, nehir{Nehir} tuna{Tuna} safiye{Safiye Hanım} aras{Aras} defne{Defne} kerem{Kerem} other{?}}'**
  String customerName(String id);

  /// No description provided for @recipeName.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, classic_eclair{Klasik Ekler} classic_cupcake{Klasik Cupcake} special_nehir{Müze Durağı} special_tuna{Gece Vardiyası} special_safiye{Terzi Düğmesi} special_aras{Portakal Ezgisi} special_defne{Sera Cupcake\'i} special_kerem{Saat Kulesi} other{?}}'**
  String recipeName(String id);

  /// No description provided for @boxColorName.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, pink{Pembe} blue{Mavi} white{Beyaz} yellow{Sarı} green{Yeşil} teal{Turkuaz} lavender{Lavanta} other{?}}'**
  String boxColorName(String id);

  /// No description provided for @familyName.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, Berry{orman meyveli} Candy{şekerleme} Caramel{karamelli} Chocolate{çikolatalı} Citrus{narenciyeli} Coconut{hindistan cevizli} Fruit{meyveli} Matcha{matchalı} Mint{naneli} Nut{fındık/fıstık} Vanilla{vanilyalı} other{?}}'**
  String familyName(String id);

  /// No description provided for @dayLabel.
  ///
  /// In tr, this message translates to:
  /// **'Gün {day}'**
  String dayLabel(int day);

  /// No description provided for @levelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Svy {level}'**
  String levelLabel(int level);

  /// No description provided for @menuButton.
  ///
  /// In tr, this message translates to:
  /// **'Menü'**
  String get menuButton;

  /// No description provided for @goKitchen.
  ///
  /// In tr, this message translates to:
  /// **'Mutfağa git'**
  String get goKitchen;

  /// No description provided for @goCounter.
  ///
  /// In tr, this message translates to:
  /// **'Tezgâha dön'**
  String get goCounter;

  /// No description provided for @registerStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get registerStart;

  /// No description provided for @registerNext.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki müşteri'**
  String get registerNext;

  /// No description provided for @registerPay.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme'**
  String get registerPay;

  /// No description provided for @registerEndDay.
  ///
  /// In tr, this message translates to:
  /// **'Günü bitir'**
  String get registerEndDay;

  /// No description provided for @registerBusy.
  ///
  /// In tr, this message translates to:
  /// **'Sipariş hazırlanıyor'**
  String get registerBusy;

  /// No description provided for @cardReader.
  ///
  /// In tr, this message translates to:
  /// **'Kart cihazı'**
  String get cardReader;

  /// No description provided for @cardTapHint.
  ///
  /// In tr, this message translates to:
  /// **'Kart cihazına dokun'**
  String get cardTapHint;

  /// No description provided for @orderGreeting.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba! Şunu alabilir miyim?'**
  String get orderGreeting;

  /// No description provided for @orderReply.
  ///
  /// In tr, this message translates to:
  /// **'Hemen hazırlıyorum!'**
  String get orderReply;

  /// No description provided for @orderWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Bekliyorum…'**
  String get orderWaiting;

  /// No description provided for @orderTypeMenu.
  ///
  /// In tr, this message translates to:
  /// **'Menüden'**
  String get orderTypeMenu;

  /// No description provided for @orderTypeExact.
  ///
  /// In tr, this message translates to:
  /// **'Benim tarifim'**
  String get orderTypeExact;

  /// No description provided for @orderTypeCreative.
  ///
  /// In tr, this message translates to:
  /// **'Sürpriz yap'**
  String get orderTypeCreative;

  /// No description provided for @orderBox.
  ///
  /// In tr, this message translates to:
  /// **'Kutu: {color}'**
  String orderBox(String color);

  /// No description provided for @orderBoxAny.
  ///
  /// In tr, this message translates to:
  /// **'Kutu: Farketmez'**
  String get orderBoxAny;

  /// No description provided for @orderWanted.
  ///
  /// In tr, this message translates to:
  /// **'{family} olsun'**
  String orderWanted(String family);

  /// No description provided for @orderBanned.
  ///
  /// In tr, this message translates to:
  /// **'{family} olmasın'**
  String orderBanned(String family);

  /// No description provided for @quantity.
  ///
  /// In tr, this message translates to:
  /// **'×{n}'**
  String quantity(int n);

  /// No description provided for @payCard.
  ///
  /// In tr, this message translates to:
  /// **'Kartla ödeyeceğim.'**
  String get payCard;

  /// No description provided for @payCash.
  ///
  /// In tr, this message translates to:
  /// **'Buyrun, {amount}.'**
  String payCash(String amount);

  /// No description provided for @resultPerfect.
  ///
  /// In tr, this message translates to:
  /// **'Kusursuz! Tam istediğim gibi.'**
  String get resultPerfect;

  /// No description provided for @resultGood.
  ///
  /// In tr, this message translates to:
  /// **'Çok güzel olmuş, teşekkürler.'**
  String get resultGood;

  /// No description provided for @resultOk.
  ///
  /// In tr, this message translates to:
  /// **'Fena değil.'**
  String get resultOk;

  /// No description provided for @resultSpoiled.
  ///
  /// In tr, this message translates to:
  /// **'Bu istediğim değildi…'**
  String get resultSpoiled;

  /// No description provided for @resultTitlePerfect.
  ///
  /// In tr, this message translates to:
  /// **'Kusursuz'**
  String get resultTitlePerfect;

  /// No description provided for @resultTitleGood.
  ///
  /// In tr, this message translates to:
  /// **'İyi'**
  String get resultTitleGood;

  /// No description provided for @resultTitleOk.
  ///
  /// In tr, this message translates to:
  /// **'İdare eder'**
  String get resultTitleOk;

  /// No description provided for @resultTitleSpoiled.
  ///
  /// In tr, this message translates to:
  /// **'Bozuk'**
  String get resultTitleSpoiled;

  /// No description provided for @farewell.
  ///
  /// In tr, this message translates to:
  /// **'Hoşça kal!'**
  String get farewell;

  /// No description provided for @earnPrice.
  ///
  /// In tr, this message translates to:
  /// **'Satış'**
  String get earnPrice;

  /// No description provided for @earnQuality.
  ///
  /// In tr, this message translates to:
  /// **'Kalite bonusu'**
  String get earnQuality;

  /// No description provided for @earnTip.
  ///
  /// In tr, this message translates to:
  /// **'Bahşiş'**
  String get earnTip;

  /// No description provided for @earnExact.
  ///
  /// In tr, this message translates to:
  /// **'İstek bonusu'**
  String get earnExact;

  /// No description provided for @earnLost.
  ///
  /// In tr, this message translates to:
  /// **'Fazla verilen para üstü'**
  String get earnLost;

  /// No description provided for @earnTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get earnTotal;

  /// No description provided for @earnXp.
  ///
  /// In tr, this message translates to:
  /// **'+{xp} XP'**
  String earnXp(int xp);

  /// No description provided for @earnFriendship.
  ///
  /// In tr, this message translates to:
  /// **'Dostluk {delta}'**
  String earnFriendship(String delta);

  /// No description provided for @earnStreak.
  ///
  /// In tr, this message translates to:
  /// **'Seri: {n}'**
  String earnStreak(int n);

  /// No description provided for @tipLostWrongChange.
  ///
  /// In tr, this message translates to:
  /// **'Para üstü yanlış olduğu için bahşiş yok'**
  String get tipLostWrongChange;

  /// No description provided for @cashTitle.
  ///
  /// In tr, this message translates to:
  /// **'Para üstü'**
  String get cashTitle;

  /// No description provided for @cashPaid.
  ///
  /// In tr, this message translates to:
  /// **'Müşterinin verdiği'**
  String get cashPaid;

  /// No description provided for @cashDue.
  ///
  /// In tr, this message translates to:
  /// **'Sipariş tutarı'**
  String get cashDue;

  /// No description provided for @cashChangeNeeded.
  ///
  /// In tr, this message translates to:
  /// **'Verilecek para üstü'**
  String get cashChangeNeeded;

  /// No description provided for @cashTray.
  ///
  /// In tr, this message translates to:
  /// **'Şu anki para üstü'**
  String get cashTray;

  /// No description provided for @cashReset.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get cashReset;

  /// No description provided for @cashConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get cashConfirm;

  /// No description provided for @cashShortWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bir dakika, para üstü eksik! ({amount})'**
  String cashShortWarning(String amount);

  /// No description provided for @cashHardHint.
  ///
  /// In tr, this message translates to:
  /// **'Tutarı kendin hesapla'**
  String get cashHardHint;

  /// No description provided for @boxesTab.
  ///
  /// In tr, this message translates to:
  /// **'Kutular'**
  String get boxesTab;

  /// No description provided for @boxSize.
  ///
  /// In tr, this message translates to:
  /// **'Boy'**
  String get boxSize;

  /// No description provided for @boxPickHint.
  ///
  /// In tr, this message translates to:
  /// **'Dolaptan bir kutu seç'**
  String get boxPickHint;

  /// No description provided for @boxDropHint.
  ///
  /// In tr, this message translates to:
  /// **'Raftaki tatlıları kutuya sürükle'**
  String get boxDropHint;

  /// No description provided for @boxClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapağı kapat'**
  String get boxClose;

  /// No description provided for @boxClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kutu hazır! Tezgâhta ödemeyi al.'**
  String get boxClosed;

  /// No description provided for @noticeBoxNoRoom.
  ///
  /// In tr, this message translates to:
  /// **'Kutuda yer yok, tatlı rafa döndü'**
  String get noticeBoxNoRoom;

  /// No description provided for @noticeBoxMissing.
  ///
  /// In tr, this message translates to:
  /// **'Kutuda eksik tatlı var. Yine de kapatmak için tekrar bas.'**
  String get noticeBoxMissing;

  /// No description provided for @noticeNoBox.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir kutu seç'**
  String get noticeNoBox;

  /// No description provided for @noticeNoOrder.
  ///
  /// In tr, this message translates to:
  /// **'Şu an bekleyen sipariş yok'**
  String get noticeNoOrder;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Menü'**
  String get settingsTitle;

  /// No description provided for @settingsContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get settingsContinue;

  /// No description provided for @settingsChange.
  ///
  /// In tr, this message translates to:
  /// **'Para üstü'**
  String get settingsChange;

  /// No description provided for @changeAuto.
  ///
  /// In tr, this message translates to:
  /// **'Saymak istemiyorum'**
  String get changeAuto;

  /// No description provided for @changeEasy.
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get changeEasy;

  /// No description provided for @changeNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get changeNormal;

  /// No description provided for @changeHard.
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get changeHard;

  /// No description provided for @changeAutoInfo.
  ///
  /// In tr, this message translates to:
  /// **'Para üstü otomatik verilir'**
  String get changeAutoInfo;

  /// No description provided for @changeEasyInfo.
  ///
  /// In tr, this message translates to:
  /// **'Tutar yazılır, para üstü tam sayı'**
  String get changeEasyInfo;

  /// No description provided for @changeNormalInfo.
  ///
  /// In tr, this message translates to:
  /// **'Tutar yazılmaz, 0,50\'nin katı'**
  String get changeNormalInfo;

  /// No description provided for @changeHardInfo.
  ///
  /// In tr, this message translates to:
  /// **'Tutar yazılmaz, 0,05\'in katı'**
  String get changeHardInfo;

  /// No description provided for @patience.
  ///
  /// In tr, this message translates to:
  /// **'Sabır'**
  String get patience;

  /// No description provided for @orderSlip.
  ///
  /// In tr, this message translates to:
  /// **'Sipariş fişi'**
  String get orderSlip;

  /// No description provided for @cashShortWarningPlain.
  ///
  /// In tr, this message translates to:
  /// **'Bir dakika, para üstü eksik!'**
  String get cashShortWarningPlain;

  /// No description provided for @seasonName.
  ///
  /// In tr, this message translates to:
  /// **'{season, select, s0{İlkbahar} s1{Yaz} s2{Sonbahar} s3{Kış} other{?}}'**
  String seasonName(String season);

  /// No description provided for @yearLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yıl {year}'**
  String yearLabel(int year);

  /// No description provided for @clockClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get clockClosed;

  /// No description provided for @shopClosedForCustomers.
  ///
  /// In tr, this message translates to:
  /// **'Dükkân kapandı. Günü bitirebilirsin.'**
  String get shopClosedForCustomers;

  /// No description provided for @summaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'{day}. günün özeti'**
  String summaryTitle(int day);

  /// No description provided for @summaryCustomers.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri'**
  String get summaryCustomers;

  /// No description provided for @summarySales.
  ///
  /// In tr, this message translates to:
  /// **'Satış'**
  String get summarySales;

  /// No description provided for @summaryTips.
  ///
  /// In tr, this message translates to:
  /// **'Bahşiş ve bonus'**
  String get summaryTips;

  /// No description provided for @summaryCost.
  ///
  /// In tr, this message translates to:
  /// **'Malzeme gideri'**
  String get summaryCost;

  /// No description provided for @summaryNet.
  ///
  /// In tr, this message translates to:
  /// **'Net kazanç'**
  String get summaryNet;

  /// No description provided for @summaryXp.
  ///
  /// In tr, this message translates to:
  /// **'Kazanılan XP'**
  String get summaryXp;

  /// No description provided for @summaryStreak.
  ///
  /// In tr, this message translates to:
  /// **'En uzun seri'**
  String get summaryStreak;

  /// No description provided for @summaryLevelUp.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}! Yeni ürünleri mağazadan satın alabilirsin.'**
  String summaryLevelUp(int level);

  /// No description provided for @summarySaved.
  ///
  /// In tr, this message translates to:
  /// **'İlerleme kaydedildi.'**
  String get summarySaved;

  /// No description provided for @copyCode.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt kodunu kopyala'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt kodu kopyalandı'**
  String get codeCopied;

  /// No description provided for @newDay.
  ///
  /// In tr, this message translates to:
  /// **'Yeni gün'**
  String get newDay;

  /// No description provided for @settingsSaveCode.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt kodu'**
  String get settingsSaveCode;

  /// No description provided for @saveCodeInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kod, son gün sonundaki ilerlemeyi taşır. Başka bir tarayıcıda yapıştırıp devam edebilirsin.'**
  String get saveCodeInfo;

  /// No description provided for @pasteCodeHint.
  ///
  /// In tr, this message translates to:
  /// **'Kodu buraya yapıştır'**
  String get pasteCodeHint;

  /// No description provided for @loadCode.
  ///
  /// In tr, this message translates to:
  /// **'Yükle'**
  String get loadCode;

  /// No description provided for @loadCodeConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yüklensin mi?'**
  String get loadCodeConfirmTitle;

  /// No description provided for @loadCodeConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Gün {day}, {money} para. Şu anki ilerlemenin yerine geçecek.'**
  String loadCodeConfirmBody(int day, String money);

  /// No description provided for @codeLoaded.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yüklendi'**
  String get codeLoaded;

  /// No description provided for @codeError.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod okunamadı ({reason}). Mevcut kaydın değişmedi.'**
  String codeError(String reason);

  /// No description provided for @codeErrorReason.
  ///
  /// In tr, this message translates to:
  /// **'{reason, select, empty{boş} prefix{başı yanlış} shape{biçim bozuk} encoding{içerik bozuk} checksum{doğrulama tutmadı} content{oyun verisi geçersiz} other{bilinmiyor}}'**
  String codeErrorReason(String reason);

  /// No description provided for @newGame.
  ///
  /// In tr, this message translates to:
  /// **'Yeni oyun'**
  String get newGame;

  /// No description provided for @newGameConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni oyuna başlansın mı?'**
  String get newGameConfirmTitle;

  /// No description provided for @newGameConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ilerleme silinecek. Önce kayıt kodunu kopyalamak isteyebilirsin.'**
  String get newGameConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get confirm;

  /// No description provided for @furnitureName.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, wall_mint{Nane çizgili duvar} wall_peach{Şeftali duvar} wall_lilac{Leylak desenli duvar} wall_sky{Gök mavisi duvar} tile_cream{Krem karo} tile_checker{Damalı karo} tile_sage{Adaçayı karo} table_white{Beyaz bistro masası} table_red{Kırmızı bistro masası} table_walnut{Ceviz masa} awning_peach{Şeftali tente} awning_mint{Nane tente} awning_night{Gece tentesi} counter_oak{Meşe tezgâh} counter_rose{Gül pembesi tezgâh} counter_marble{Mermer tezgâh} cloth_linen{Keten örtü} cloth_gingham{Kareli örtü} cloth_lace{Dantel örtü} reader_navy{Lacivert kart cihazı} reader_coral{Mercan kart cihazı} till_slate{Arduvaz kasa} till_mint{Nane kasa} till_brass{Pirinç kasa} garland_none{Çelenksiz} garland_flags{Bayrak çelenk} garland_lights{Işık çelenk} stand_slate{Kara tahta} stand_green{Yeşil tahta} stand_white{Beyaz pano} other{?}}'**
  String furnitureName(String id);

  /// No description provided for @furnitureCategory.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, wallpaper{Duvar kâğıdı} kitchen_tile{Mutfak karosu} tables{Masalar} awning{Tente} counter{Tezgâh} cloth{Örtü} card_reader{Kart cihazı} till{Kasa} garland{Çelenk} menu_stand{Menü standı} other{?}}'**
  String furnitureCategory(String id);

  /// No description provided for @tagName.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, Vanilla{Vanilya} Chocolate{Çikolata} Sugar{Şeker} Blueberry{Yaban mersini} Pistachio{Antep fıstığı} Matcha{Matcha} Strawberry{Çilek} Cherry{Kiraz} Orange{Portakal} Banana{Muz} Hazelnut{Fındık} Gummy{Jelibon} Mint{Nane} Caramel{Karamel} Lemon{Limon} Coconut{Hindistan cevizi} Candy{Şekerleme} Berry{Orman meyvesi} Fruit{Meyve} Nut{Kuruyemiş} Citrus{Narenciye} Brown{Kahverengi} White{Beyaz} Purple{Mor} Green{Yeşil} Pink{Pembe} Red{Kırmızı} Yellow{Sarı} Blue{Mavi} other{?}}'**
  String tagName(String id);

  /// No description provided for @customerRole.
  ///
  /// In tr, this message translates to:
  /// **'{id, select, nehir{Tramvay müzesi rehberi} tuna{Gece vardiyasında fırıncı} safiye{Emekli terzi} aras{Sokak müzisyeni} defne{Botanik öğrencisi} kerem{Saat tamircisi} other{?}}'**
  String customerRole(String id);

  /// No description provided for @bookButton.
  ///
  /// In tr, this message translates to:
  /// **'Kitap'**
  String get bookButton;

  /// No description provided for @bookTabMenu.
  ///
  /// In tr, this message translates to:
  /// **'Menü'**
  String get bookTabMenu;

  /// No description provided for @bookTabCustomers.
  ///
  /// In tr, this message translates to:
  /// **'Müşteriler'**
  String get bookTabCustomers;

  /// No description provided for @bookTabGifts.
  ///
  /// In tr, this message translates to:
  /// **'Hediyeler'**
  String get bookTabGifts;

  /// No description provided for @bookTabInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi'**
  String get bookTabInfo;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @bookPrice.
  ///
  /// In tr, this message translates to:
  /// **'Menü fiyatı'**
  String get bookPrice;

  /// No description provided for @bookProfit.
  ///
  /// In tr, this message translates to:
  /// **'Kusursuz siparişte kâr'**
  String get bookProfit;

  /// No description provided for @bookSpace.
  ///
  /// In tr, this message translates to:
  /// **'Kutuda kapladığı yer'**
  String get bookSpace;

  /// No description provided for @bookSpaceValue.
  ///
  /// In tr, this message translates to:
  /// **'{n} yer'**
  String bookSpaceValue(int n);

  /// No description provided for @bookEffort.
  ///
  /// In tr, this message translates to:
  /// **'Emek'**
  String get bookEffort;

  /// No description provided for @bookIngredients.
  ///
  /// In tr, this message translates to:
  /// **'Malzemeler'**
  String get bookIngredients;

  /// No description provided for @bookTotalCost.
  ///
  /// In tr, this message translates to:
  /// **'Toplam maliyet'**
  String get bookTotalCost;

  /// No description provided for @rename.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden adlandır'**
  String get rename;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @deleteRecipeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarif silinsin mi?'**
  String get deleteRecipeTitle;

  /// No description provided for @deleteRecipeBody.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" menüden çıkarılacak.'**
  String deleteRecipeBody(String name);

  /// No description provided for @lastRecipeNotice.
  ///
  /// In tr, this message translates to:
  /// **'Menüde en az bir tarif kalmalı.'**
  String get lastRecipeNotice;

  /// No description provided for @unknownCustomer.
  ///
  /// In tr, this message translates to:
  /// **'???'**
  String get unknownCustomer;

  /// No description provided for @friendshipValue.
  ///
  /// In tr, this message translates to:
  /// **'Dostluk {n}/100'**
  String friendshipValue(int n);

  /// No description provided for @likesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sever: {what}'**
  String likesLabel(String what);

  /// No description provided for @dislikesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sevmez: {what}'**
  String dislikesLabel(String what);

  /// No description provided for @tasteHidden.
  ///
  /// In tr, this message translates to:
  /// **'Zevkleri dostluk 40 olunca açılır'**
  String get tasteHidden;

  /// No description provided for @noGifts.
  ///
  /// In tr, this message translates to:
  /// **'Henüz hediye yok'**
  String get noGifts;

  /// No description provided for @infoOrdersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Siparişler'**
  String get infoOrdersTitle;

  /// No description provided for @infoOrders.
  ///
  /// In tr, this message translates to:
  /// **'Menüden: menüdeki bir tarifin aynısı. Benim tarifim: müşterinin tarif ettiği tatlı. Sürpriz yap: istenen tatlar olsun, istenmeyenler olmasın. Doğru tatlı, iç malzeme, süs ve kutu gerekir.'**
  String get infoOrders;

  /// No description provided for @infoTimeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaman'**
  String get infoTimeTitle;

  /// No description provided for @infoTime.
  ///
  /// In tr, this message translates to:
  /// **'Dükkân 08:00–20:00 açık. 20:00\'den sonra yeni müşteri gelmez; elindeki siparişi bitirip günü kapatırsın. Kitap ve menü açıkken saat ve sabır durur.'**
  String get infoTime;

  /// No description provided for @infoMoneyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Para'**
  String get infoMoneyTitle;

  /// No description provided for @infoMoney.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat, malzeme maliyetinin iki katıdır. Malzeme gideri gün sonunda toplu ödenir. Bozuk sipariş yalnızca malzeme parasını getirir; eksik süsün parası alınmaz.'**
  String get infoMoney;

  /// No description provided for @infoTipsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bahşiş'**
  String get infoTipsTitle;

  /// No description provided for @infoTips.
  ///
  /// In tr, this message translates to:
  /// **'Kusursuz, hızlı ve para üstü doğru siparişte bahşiş alırsın. Arka arkaya kusursuz siparişler bahşişi büyütür.'**
  String get infoTips;

  /// No description provided for @infoCustomersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Müşteriler'**
  String get infoCustomersTitle;

  /// No description provided for @infoCustomers.
  ///
  /// In tr, this message translates to:
  /// **'İyi hizmet dostluğu artırır, bozuk sipariş azaltır. Her müşterinin sevdiği ve sevmediği tatlar vardır.'**
  String get infoCustomers;

  /// No description provided for @chalkboardLabel.
  ///
  /// In tr, this message translates to:
  /// **'Menü tahtası: yeni tarif tasarla'**
  String get chalkboardLabel;

  /// No description provided for @chalkboardText.
  ///
  /// In tr, this message translates to:
  /// **'Yeni\ntarif'**
  String get chalkboardText;

  /// No description provided for @cargoBikeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kargo bisikleti: mağaza sokağına git'**
  String get cargoBikeLabel;

  /// No description provided for @noticeStreetClosed.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza sokağına yalnızca dükkân kapalıyken gidebilirsin.'**
  String get noticeStreetClosed;

  /// No description provided for @noticeDesignBusy.
  ///
  /// In tr, this message translates to:
  /// **'Önce elindeki siparişi bitir.'**
  String get noticeDesignBusy;

  /// No description provided for @designTips.
  ///
  /// In tr, this message translates to:
  /// **'İpuçları'**
  String get designTips;

  /// No description provided for @designTipsBody.
  ///
  /// In tr, this message translates to:
  /// **'Buzdolabından bir taban sürükle, hamur ve kremayı seç, süsle. Bitince \"Tarifi kaydet\"e bas ve ad ver. Kaydedilen tarifi müşteriler menüden sipariş edebilir. Tasarlamak bedavadır; malzeme yalnızca satışta harcanır.'**
  String get designTipsBody;

  /// No description provided for @exitDesign.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get exitDesign;

  /// No description provided for @saveRecipe.
  ///
  /// In tr, this message translates to:
  /// **'Tarifi kaydet'**
  String get saveRecipe;

  /// No description provided for @recipeNameTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarife ad ver'**
  String get recipeNameTitle;

  /// No description provided for @recipeDefaultName.
  ///
  /// In tr, this message translates to:
  /// **'{type} {n}'**
  String recipeDefaultName(String type, int n);

  /// No description provided for @recipeSaved.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" menüye eklendi.'**
  String recipeSaved(String name);

  /// No description provided for @recipeNameEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad yaz.'**
  String get recipeNameEmpty;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @streetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza sokağı'**
  String get streetTitle;

  /// No description provided for @shopPastry.
  ///
  /// In tr, this message translates to:
  /// **'Pastacılık'**
  String get shopPastry;

  /// No description provided for @shopFurniture.
  ///
  /// In tr, this message translates to:
  /// **'Mobilya'**
  String get shopFurniture;

  /// No description provided for @catIngredients.
  ///
  /// In tr, this message translates to:
  /// **'Malzemeler'**
  String get catIngredients;

  /// No description provided for @catDecor.
  ///
  /// In tr, this message translates to:
  /// **'Süsler'**
  String get catDecor;

  /// No description provided for @catStrokes.
  ///
  /// In tr, this message translates to:
  /// **'Serpme ve Soslar'**
  String get catStrokes;

  /// No description provided for @catBoxes.
  ///
  /// In tr, this message translates to:
  /// **'Kutular'**
  String get catBoxes;

  /// No description provided for @statusOwned.
  ///
  /// In tr, this message translates to:
  /// **'Sahip'**
  String get statusOwned;

  /// No description provided for @statusInUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanımda'**
  String get statusInUse;

  /// No description provided for @statusLevel.
  ///
  /// In tr, this message translates to:
  /// **'Svy {n}'**
  String statusLevel(int n);

  /// No description provided for @perUseCost.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım başı maliyet'**
  String get perUseCost;

  /// No description provided for @tagFlavor.
  ///
  /// In tr, this message translates to:
  /// **'Tat'**
  String get tagFlavor;

  /// No description provided for @tagFamily.
  ///
  /// In tr, this message translates to:
  /// **'Aile'**
  String get tagFamily;

  /// No description provided for @tagColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get tagColor;

  /// No description provided for @buyFor.
  ///
  /// In tr, this message translates to:
  /// **'Satın al · {price}'**
  String buyFor(String price);

  /// No description provided for @useItem.
  ///
  /// In tr, this message translates to:
  /// **'Kullan'**
  String get useItem;

  /// No description provided for @boughtItem.
  ///
  /// In tr, this message translates to:
  /// **'{name} alındı.'**
  String boughtItem(String name);

  /// No description provided for @buyNoMoney.
  ///
  /// In tr, this message translates to:
  /// **'Paran yetmiyor.'**
  String get buyNoMoney;

  /// No description provided for @buyLocked.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {n} gerekiyor.'**
  String buyLocked(int n);

  /// No description provided for @boxItemName.
  ///
  /// In tr, this message translates to:
  /// **'{color} kutu'**
  String boxItemName(String color);

  /// No description provided for @pickAnItem.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntı için bir ürüne dokun'**
  String get pickAnItem;

  /// No description provided for @levelUpTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {n}!'**
  String levelUpTitle(int n);

  /// No description provided for @levelUpBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu ürünleri artık mağazadan satın alabilirsin:'**
  String get levelUpBody;

  /// No description provided for @levelUpNothing.
  ///
  /// In tr, this message translates to:
  /// **'Bu seviyede yeni ürün yok; dükkânın büyümeye devam ediyor.'**
  String get levelUpNothing;

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @dessertBase.
  ///
  /// In tr, this message translates to:
  /// **'Taban'**
  String get dessertBase;

  /// No description provided for @sceneTitle.
  ///
  /// In tr, this message translates to:
  /// **'{unlock, select, info{Biraz daha tanışalım} taste{Bir zevk itirafı} gift{Sana bir hediye} story{Özel bir hikâye} recipe{Özel bir tarif} other{?}}'**
  String sceneTitle(String unlock);

  /// No description provided for @sceneFriendship.
  ///
  /// In tr, this message translates to:
  /// **'Dostluk {n}'**
  String sceneFriendship(int n);

  /// No description provided for @sceneGiftReward.
  ///
  /// In tr, this message translates to:
  /// **'Hediye kitaba eklendi: {name}'**
  String sceneGiftReward(String name);

  /// No description provided for @sceneRecipeReward.
  ///
  /// In tr, this message translates to:
  /// **'Menüne yeni tarif eklendi: {name}'**
  String sceneRecipeReward(String name);

  /// No description provided for @sceneInfoReward.
  ///
  /// In tr, this message translates to:
  /// **'Kitapta yeni bir bilgi açıldı.'**
  String get sceneInfoReward;

  /// No description provided for @sceneTasteReward.
  ///
  /// In tr, this message translates to:
  /// **'Kitapta zevkleri açıldı.'**
  String get sceneTasteReward;

  /// No description provided for @sceneStoryReward.
  ///
  /// In tr, this message translates to:
  /// **'Bu hikâyeyi yalnızca dostları duyar.'**
  String get sceneStoryReward;

  /// No description provided for @infoLocked.
  ///
  /// In tr, this message translates to:
  /// **'Dostluk {n} olunca açılır'**
  String infoLocked(int n);

  /// No description provided for @customerFacts.
  ///
  /// In tr, this message translates to:
  /// **'Bilgiler'**
  String get customerFacts;

  /// No description provided for @customerTastes.
  ///
  /// In tr, this message translates to:
  /// **'Zevkleri'**
  String get customerTastes;

  /// No description provided for @nextMilestone.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki: dostluk {n}'**
  String nextMilestone(int n);

  /// No description provided for @giftFrom.
  ///
  /// In tr, this message translates to:
  /// **'{name} verdi'**
  String giftFrom(String name);

  /// No description provided for @pickACustomer.
  ///
  /// In tr, this message translates to:
  /// **'Bir müşteriye dokun'**
  String get pickACustomer;

  /// No description provided for @tutorialTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öğretici'**
  String get tutorialTitle;

  /// No description provided for @tutorialText.
  ///
  /// In tr, this message translates to:
  /// **'{step, select, welcome{Tatlı Durağı\'na hoş geldin! Önce menüne kendi tarifini ekleyelim, sonra ilk müşterine bakalım.} board{Menü tabelasına dokun: yeni tarifler burada tasarlanır.} designBase{Cupcake\'i ızgaraya sürükle (ya da üstüne dokun).} designCream{Kremaya dokun; dolap yalnızca kremaları gösterir.} designPick{Dolaptan çilekli kremayı seç.} closeCupboard{Dolabı kapat: kenarındaki tutamağa dokun.} saveRecipe{Tarifi kaydet ve ona bir ad ver.} exitDesign{Çık\'a dokunup tezgâha dön.} book{Kitapta menün, müşterilerin, hediyeler ve kurallar durur. Ne zaman istersen aç.} street{Dükkân kapalıyken kargo bisikletiyle alışverişe çıkarsın: malzeme, kutu ve mobilya.} start{Başla\'ya bas; ilk müşterin geliyor.} accept{Siparişi dinle ve kabul et. Sabır şimdi başlar ama öğreticide azalmaz.} slip{Fiş hep yukarıda durur: ne istendiğini buradan okursun. Dokunursan büyür.} kitchen{Mutfağa git.} base{Cupcake\'i ızgaraya koy.} dough{Fişte çikolatalı hamur yazıyor. Hamura dokun.} doughPick{Çikolatalı hamuru seç.} cream{Şimdi kremaya dokun.} creamPick{Çilekli kremayı seç.} decorTab{Süsler sekmesini aç.} cherry{Kirazı seç ya da tatlının üstüne sürükle.} cherryPlace{Kirazı koymak için kremanın tepesine dokun.} fridge{Tatlı hazır. Buzdolabına koy.} box{Bir kutu seç; bu siparişte renk farketmez.} boxIn{Tatlıyı raftan kutuya koy: dokun ya da sürükle.} lid{Kapağı kapat.} counter{Tezgâha dön.} pay{Kutuyu ver: Ödeme\'ye bas.} card{Müşteri kartla ödüyor. Kart okuyucuya dokun.} farewell{Müşteriyle vedalaş.} done{Hazırsın! Bundan sonrası sende. Öğreticiyi menüden yeniden açabilirsin.} other{?}}'**
  String tutorialText(String step);

  /// No description provided for @tutorialSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get tutorialSkip;

  /// No description provided for @tutorialNext.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get tutorialNext;

  /// No description provided for @tutorialFinish.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get tutorialFinish;

  /// No description provided for @tutorialAskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öğreticiyle başlayalım mı?'**
  String get tutorialAskTitle;

  /// No description provided for @tutorialAskBody.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir turla tarif tasarlamayı ve ilk siparişi birlikte yapalım. İstersen atlayabilir, sonra menüden açabilirsin.'**
  String get tutorialAskBody;

  /// No description provided for @tutorialAskYes.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get tutorialAskYes;

  /// No description provided for @tutorialAskNo.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get tutorialAskNo;

  /// No description provided for @menuTutorial.
  ///
  /// In tr, this message translates to:
  /// **'Öğreticiyi başlat'**
  String get menuTutorial;

  /// No description provided for @tutorialOnlyAtDayStart.
  ///
  /// In tr, this message translates to:
  /// **'Öğretici, gün başında (Başla\'ya basmadan önce) açılabilir.'**
  String get tutorialOnlyAtDayStart;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @languageName.
  ///
  /// In tr, this message translates to:
  /// **'{code, select, tr{Türkçe} en{English} other{?}}'**
  String languageName(String code);

  /// No description provided for @settingsSound.
  ///
  /// In tr, this message translates to:
  /// **'Ses'**
  String get settingsSound;

  /// No description provided for @musicVolume.
  ///
  /// In tr, this message translates to:
  /// **'Müzik'**
  String get musicVolume;

  /// No description provided for @sfxVolume.
  ///
  /// In tr, this message translates to:
  /// **'Efektler'**
  String get sfxVolume;

  /// No description provided for @settingsAccess.
  ///
  /// In tr, this message translates to:
  /// **'Erişilebilirlik'**
  String get settingsAccess;

  /// No description provided for @reduceMotion.
  ///
  /// In tr, this message translates to:
  /// **'Hareketi azalt'**
  String get reduceMotion;

  /// No description provided for @reduceMotionInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kayma ve zıplama animasyonları kapanır.'**
  String get reduceMotionInfo;

  /// No description provided for @untimedMode.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz mod'**
  String get untimedMode;

  /// No description provided for @untimedModeInfo.
  ///
  /// In tr, this message translates to:
  /// **'Sabır azalmaz; geri kalan her şey aynı.'**
  String get untimedModeInfo;

  /// No description provided for @settingsTutorial.
  ///
  /// In tr, this message translates to:
  /// **'Öğretici'**
  String get settingsTutorial;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
