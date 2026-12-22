// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sweet Stop';

  @override
  String get fridgeDesserts => 'Desserts';

  @override
  String get fridgeBoxing => 'Boxing';

  @override
  String get fridgeShowBoxing => 'Boxing rack';

  @override
  String get fridgeShowDesserts => 'Dessert bases';

  @override
  String get dessertEclair => 'Eclair';

  @override
  String get dessertCupcake => 'Cupcake';

  @override
  String get cupboardDoughCream => 'Dough and cream';

  @override
  String get cupboardDecor => 'Toppings';

  @override
  String get cupboardStrokes => 'Sprinkles and syrups';

  @override
  String get headingDough => 'Dough';

  @override
  String get headingCream => 'Cream';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get trash => 'Bin';

  @override
  String get toFridge => 'Put in fridge';

  @override
  String get openFridge => 'Open or close the fridge';

  @override
  String get openCupboard => 'Open or close the cupboard';

  @override
  String get hintEmptyGrill => 'Drag a base from the fridge';

  @override
  String get hintTapDessert => 'Tap the dough or cream, drag toppings on';

  @override
  String get hintNoDessertShelf => 'Put a base on the grill first';

  @override
  String get rackEmpty => 'The rack is empty';

  @override
  String get noticeOutsideMask => 'Drop toppings on the dessert';

  @override
  String get noticeDecorRemoved => 'Topping removed';

  @override
  String get noticeDecorLimit => 'You can place at most 12 of this topping';

  @override
  String get noticeStrokeTooShort => 'Spread it a little longer';

  @override
  String get noticeGrillBusy => 'The grill is busy';

  @override
  String get noticeNoDessert => 'Put a base on the grill first';

  @override
  String get noticeRackFull => 'The rack is full';

  @override
  String get noticeNotAllowed => 'That does not go on this dessert';

  @override
  String ingredientName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'eclair_dough_vanilla': 'Vanilla dough',
      'eclair_glaze_dark': 'Dark glaze',
      'eclair_glaze_white': 'White glaze',
      'eclair_powdered_sugar': 'Powdered sugar',
      'eclair_cream_blueberry': 'Blueberry cream',
      'eclair_cream_pistachio': 'Pistachio cream',
      'cupcake_dough_vanilla': 'Vanilla sponge',
      'cupcake_dough_chocolate': 'Chocolate sponge',
      'cupcake_dough_matcha': 'Matcha sponge',
      'cupcake_cream_vanilla': 'Vanilla frosting',
      'cupcake_cream_strawberry': 'Strawberry frosting',
      'cupcake_cream_chocolate': 'Chocolate frosting',
      'decor_cherry': 'Cherry',
      'decor_orange': 'Orange slice',
      'decor_banana': 'Banana slice',
      'decor_blueberry': 'Blueberry',
      'decor_hazelnut': 'Hazelnut',
      'decor_gummy': 'Gummy',
      'decor_strawberry': 'Strawberry',
      'decor_mint': 'Mint leaf',
      'sprinkle_rainbow': 'Rainbow sprinkles',
      'sprinkle_chocolate': 'Chocolate sprinkles',
      'syrup_chocolate': 'Chocolate syrup',
      'syrup_caramel': 'Caramel syrup',
      'syrup_strawberry': 'Strawberry syrup',
      'syrup_lemon': 'Lemon syrup',
      'syrup_orange': 'Orange syrup',
      'syrup_coconut': 'Coconut syrup',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String customerName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'nehir': 'Nehir',
      'tuna': 'Tuna',
      'safiye': 'Mrs. Safiye',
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
      'classic_eclair': 'Classic Eclair',
      'classic_cupcake': 'Classic Cupcake',
      'special_nehir': 'Museum Stop',
      'special_tuna': 'Night Shift',
      'special_safiye': 'Tailor\'s Button',
      'special_aras': 'Orange Melody',
      'special_defne': 'Greenhouse Cupcake',
      'special_kerem': 'Clock Tower',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String boxColorName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'pink': 'Pink',
      'blue': 'Blue',
      'white': 'White',
      'yellow': 'Yellow',
      'green': 'Green',
      'teal': 'Teal',
      'lavender': 'Lavender',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String familyName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'Berry': 'berry',
      'Candy': 'candy',
      'Caramel': 'caramel',
      'Chocolate': 'chocolate',
      'Citrus': 'citrus',
      'Coconut': 'coconut',
      'Fruit': 'fruit',
      'Matcha': 'matcha',
      'Mint': 'mint',
      'Nut': 'nuts',
      'Vanilla': 'vanilla',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String dayLabel(int day) {
    return 'Day $day';
  }

  @override
  String levelLabel(int level) {
    return 'Lv $level';
  }

  @override
  String get menuButton => 'Menu';

  @override
  String get goKitchen => 'To the kitchen';

  @override
  String get goCounter => 'To the counter';

  @override
  String get registerStart => 'Start';

  @override
  String get registerNext => 'Next customer';

  @override
  String get registerPay => 'Payment';

  @override
  String get registerEndDay => 'End the day';

  @override
  String get registerBusy => 'Order in progress';

  @override
  String get cardReader => 'Card reader';

  @override
  String get cardTapHint => 'Tap the card reader';

  @override
  String get orderGreeting => 'Hello! Could I get this?';

  @override
  String get orderReply => 'Coming right up!';

  @override
  String get orderWaiting => 'I\'ll wait…';

  @override
  String get orderTypeMenu => 'From the menu';

  @override
  String get orderTypeExact => 'My own recipe';

  @override
  String get orderTypeCreative => 'Surprise me';

  @override
  String orderBox(String color) {
    return 'Box: $color';
  }

  @override
  String get orderBoxAny => 'Box: any colour';

  @override
  String orderWanted(String family) {
    return 'something $family';
  }

  @override
  String orderBanned(String family) {
    return 'no $family';
  }

  @override
  String quantity(int n) {
    return '×$n';
  }

  @override
  String get payCard => 'I\'ll pay by card.';

  @override
  String payCash(String amount) {
    return 'Here you go, $amount.';
  }

  @override
  String get resultPerfect => 'Perfect! Just what I wanted.';

  @override
  String get resultGood => 'Lovely, thank you.';

  @override
  String get resultOk => 'Not bad.';

  @override
  String get resultSpoiled => 'That is not what I asked for…';

  @override
  String get resultTitlePerfect => 'Perfect';

  @override
  String get resultTitleGood => 'Good';

  @override
  String get resultTitleOk => 'Okay';

  @override
  String get resultTitleSpoiled => 'Spoiled';

  @override
  String get farewell => 'Goodbye!';

  @override
  String get earnPrice => 'Sale';

  @override
  String get earnQuality => 'Quality bonus';

  @override
  String get earnTip => 'Tip';

  @override
  String get earnExact => 'Request bonus';

  @override
  String get earnLost => 'Extra change given';

  @override
  String get earnTotal => 'Total';

  @override
  String earnXp(int xp) {
    return '+$xp XP';
  }

  @override
  String earnFriendship(String delta) {
    return 'Friendship $delta';
  }

  @override
  String earnStreak(int n) {
    return 'Streak: $n';
  }

  @override
  String get tipLostWrongChange => 'No tip: the change was wrong';

  @override
  String get cashTitle => 'Change';

  @override
  String get cashPaid => 'Customer paid';

  @override
  String get cashDue => 'Order total';

  @override
  String get cashChangeNeeded => 'Change to give';

  @override
  String get cashTray => 'Change so far';

  @override
  String get cashReset => 'Reset';

  @override
  String get cashConfirm => 'Confirm';

  @override
  String cashShortWarning(String amount) {
    return 'Wait, my change is short! ($amount)';
  }

  @override
  String get cashHardHint => 'Work out the change yourself';

  @override
  String get boxesTab => 'Boxes';

  @override
  String get boxSize => 'Size';

  @override
  String get boxPickHint => 'Pick a box from the cupboard';

  @override
  String get boxDropHint => 'Drag desserts from the rack into the box';

  @override
  String get boxClose => 'Close the lid';

  @override
  String get boxClosed => 'The box is ready! Take payment at the counter.';

  @override
  String get noticeBoxNoRoom =>
      'No room in the box; the dessert went back to the rack';

  @override
  String get noticeBoxMissing =>
      'Desserts are missing. Press again to close anyway.';

  @override
  String get noticeNoBox => 'Pick a box first';

  @override
  String get noticeNoOrder => 'There is no order right now';

  @override
  String get settingsTitle => 'Menu';

  @override
  String get settingsContinue => 'Continue';

  @override
  String get settingsChange => 'Change';

  @override
  String get changeAuto => 'I do not want to count';

  @override
  String get changeEasy => 'Easy';

  @override
  String get changeNormal => 'Normal';

  @override
  String get changeHard => 'Hard';

  @override
  String get changeAutoInfo => 'Change is given automatically';

  @override
  String get changeEasyInfo => 'Amount shown, whole-number change';

  @override
  String get changeNormalInfo => 'Amount hidden, multiples of 0.50';

  @override
  String get changeHardInfo => 'Amount hidden, multiples of 0.05';

  @override
  String get patience => 'Patience';

  @override
  String get orderSlip => 'Order slip';

  @override
  String get cashShortWarningPlain => 'Wait, my change is short!';

  @override
  String seasonName(String season) {
    String _temp0 = intl.Intl.selectLogic(season, {
      's0': 'Spring',
      's1': 'Summer',
      's2': 'Autumn',
      's3': 'Winter',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String yearLabel(int year) {
    return 'Year $year';
  }

  @override
  String get clockClosed => 'Closed';

  @override
  String get shopClosedForCustomers =>
      'The shop has closed. You can end the day.';

  @override
  String summaryTitle(int day) {
    return 'Day $day summary';
  }

  @override
  String get summaryCustomers => 'Customers';

  @override
  String get summarySales => 'Sales';

  @override
  String get summaryTips => 'Tips and bonuses';

  @override
  String get summaryCost => 'Ingredient costs';

  @override
  String get summaryNet => 'Net earnings';

  @override
  String get summaryXp => 'XP earned';

  @override
  String get summaryStreak => 'Longest streak';

  @override
  String summaryLevelUp(int level) {
    return 'Level $level! You can now buy new items in the shop.';
  }

  @override
  String get summarySaved => 'Progress saved.';

  @override
  String get copyCode => 'Copy save code';

  @override
  String get codeCopied => 'Save code copied';

  @override
  String get newDay => 'New day';

  @override
  String get settingsSaveCode => 'Save code';

  @override
  String get saveCodeInfo =>
      'The code holds your progress as of the last day end. Paste it in another browser to continue there.';

  @override
  String get pasteCodeHint => 'Paste a code here';

  @override
  String get loadCode => 'Load';

  @override
  String get loadCodeConfirmTitle => 'Load this save?';

  @override
  String loadCodeConfirmBody(int day, String money) {
    return 'Day $day, $money money. It will replace your current progress.';
  }

  @override
  String get codeLoaded => 'Save loaded';

  @override
  String codeError(String reason) {
    return 'This code could not be read ($reason). Your current save is unchanged.';
  }

  @override
  String codeErrorReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'empty': 'empty',
      'prefix': 'wrong start',
      'shape': 'bad format',
      'encoding': 'damaged data',
      'checksum': 'checksum mismatch',
      'content': 'invalid game data',
      'other': 'unknown',
    });
    return '$_temp0';
  }

  @override
  String get newGame => 'New game';

  @override
  String get newGameConfirmTitle => 'Start a new game?';

  @override
  String get newGameConfirmBody =>
      'All progress will be deleted. You may want to copy your save code first.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Yes';

  @override
  String furnitureName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wall_mint': 'Mint stripe wallpaper',
      'wall_peach': 'Peach wallpaper',
      'wall_lilac': 'Lilac pattern wallpaper',
      'wall_sky': 'Sky blue wallpaper',
      'tile_cream': 'Cream tiles',
      'tile_checker': 'Checker tiles',
      'tile_sage': 'Sage tiles',
      'table_white': 'White bistro table',
      'table_red': 'Red bistro table',
      'table_walnut': 'Walnut table',
      'awning_peach': 'Peach awning',
      'awning_mint': 'Mint awning',
      'awning_night': 'Night awning',
      'counter_oak': 'Oak counter',
      'counter_rose': 'Rose counter',
      'counter_marble': 'Marble counter',
      'cloth_linen': 'Linen cloth',
      'cloth_gingham': 'Gingham cloth',
      'cloth_lace': 'Lace cloth',
      'reader_navy': 'Navy card reader',
      'reader_coral': 'Coral card reader',
      'till_slate': 'Slate till',
      'till_mint': 'Mint till',
      'till_brass': 'Brass till',
      'garland_none': 'No garland',
      'garland_flags': 'Flag garland',
      'garland_lights': 'Fairy lights',
      'stand_slate': 'Slate chalkboard',
      'stand_green': 'Green chalkboard',
      'stand_white': 'White board',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String furnitureCategory(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'wallpaper': 'Wallpaper',
      'kitchen_tile': 'Kitchen tiles',
      'tables': 'Tables',
      'awning': 'Awning',
      'counter': 'Counter',
      'cloth': 'Cloth',
      'card_reader': 'Card reader',
      'till': 'Till',
      'garland': 'Garland',
      'menu_stand': 'Menu stand',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String tagName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'Vanilla': 'Vanilla',
      'Chocolate': 'Chocolate',
      'Sugar': 'Sugar',
      'Blueberry': 'Blueberry',
      'Pistachio': 'Pistachio',
      'Matcha': 'Matcha',
      'Strawberry': 'Strawberry',
      'Cherry': 'Cherry',
      'Orange': 'Orange',
      'Banana': 'Banana',
      'Hazelnut': 'Hazelnut',
      'Gummy': 'Gummy',
      'Mint': 'Mint',
      'Caramel': 'Caramel',
      'Lemon': 'Lemon',
      'Coconut': 'Coconut',
      'Candy': 'Candy',
      'Berry': 'Berry',
      'Fruit': 'Fruit',
      'Nut': 'Nut',
      'Citrus': 'Citrus',
      'Brown': 'Brown',
      'White': 'White',
      'Purple': 'Purple',
      'Green': 'Green',
      'Pink': 'Pink',
      'Red': 'Red',
      'Yellow': 'Yellow',
      'Blue': 'Blue',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String customerRole(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'nehir': 'Tram museum guide',
      'tuna': 'Night-shift baker',
      'safiye': 'Retired tailor',
      'aras': 'Street musician',
      'defne': 'Botany student',
      'kerem': 'Clock repairer',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get bookButton => 'Book';

  @override
  String get bookTabMenu => 'Menu';

  @override
  String get bookTabCustomers => 'Customers';

  @override
  String get bookTabGifts => 'Gifts';

  @override
  String get bookTabInfo => 'Info';

  @override
  String get filterAll => 'All';

  @override
  String get bookPrice => 'Menu price';

  @override
  String get bookProfit => 'Profit on a perfect order';

  @override
  String get bookSpace => 'Space in a box';

  @override
  String bookSpaceValue(int n) {
    return '$n slots';
  }

  @override
  String get bookEffort => 'Effort';

  @override
  String get bookIngredients => 'Ingredients';

  @override
  String get bookTotalCost => 'Total cost';

  @override
  String get rename => 'Rename';

  @override
  String get delete => 'Delete';

  @override
  String get deleteRecipeTitle => 'Delete this recipe?';

  @override
  String deleteRecipeBody(String name) {
    return '\"$name\" will be removed from the menu.';
  }

  @override
  String get lastRecipeNotice => 'The menu needs at least one recipe.';

  @override
  String get unknownCustomer => '???';

  @override
  String friendshipValue(int n) {
    return 'Friendship $n/100';
  }

  @override
  String likesLabel(String what) {
    return 'Likes: $what';
  }

  @override
  String dislikesLabel(String what) {
    return 'Dislikes: $what';
  }

  @override
  String get tasteHidden => 'Tastes show at friendship 40';

  @override
  String get noGifts => 'No gifts yet';

  @override
  String get infoOrdersTitle => 'Orders';

  @override
  String get infoOrders =>
      'Menu: a recipe from your menu. My recipe: the dessert the customer describes. Surprise me: include the wanted flavours, leave out the unwanted ones. The right dessert, filling, decorations and box all count.';

  @override
  String get infoTimeTitle => 'Time';

  @override
  String get infoTime =>
      'The shop is open 08:00–20:00. After 20:00 no one new comes; finish the order in hand and end the day. Time and patience stop while the book or menu is open.';

  @override
  String get infoMoneyTitle => 'Money';

  @override
  String get infoMoney =>
      'A price is twice the ingredient cost. Ingredient costs are paid together at the end of the day. A spoiled order only pays its ingredients; missing decorations are not paid for.';

  @override
  String get infoTipsTitle => 'Tips';

  @override
  String get infoTips =>
      'Perfect, quick orders with the right change earn a tip. Perfect orders in a row make tips bigger.';

  @override
  String get infoCustomersTitle => 'Customers';

  @override
  String get infoCustomers =>
      'Good service raises friendship, a spoiled order lowers it. Every customer has flavours they love and dislike.';

  @override
  String get chalkboardLabel => 'Menu chalkboard: design a recipe';

  @override
  String get chalkboardText => 'New\nrecipe';

  @override
  String get cargoBikeLabel => 'Cargo bike: go to the shop street';

  @override
  String get noticeStreetClosed =>
      'You can only go shopping while the shop is closed.';

  @override
  String get noticeDesignBusy => 'Finish the order in hand first.';

  @override
  String get designTips => 'Tips';

  @override
  String get designTipsBody =>
      'Drag a base from the fridge, choose dough and cream, decorate. When done, press \"Save recipe\" and name it. Customers can order saved recipes from the menu. Designing is free; ingredients are only spent on sales.';

  @override
  String get exitDesign => 'Exit';

  @override
  String get saveRecipe => 'Save recipe';

  @override
  String get recipeNameTitle => 'Name your recipe';

  @override
  String recipeDefaultName(String type, int n) {
    return '$type $n';
  }

  @override
  String recipeSaved(String name) {
    return '\"$name\" was added to the menu.';
  }

  @override
  String get recipeNameEmpty => 'Type a name.';

  @override
  String get save => 'Save';

  @override
  String get streetTitle => 'Shop street';

  @override
  String get shopPastry => 'Pastry supplies';

  @override
  String get shopFurniture => 'Furniture';

  @override
  String get catIngredients => 'Ingredients';

  @override
  String get catDecor => 'Decorations';

  @override
  String get catStrokes => 'Sprinkles & Syrups';

  @override
  String get catBoxes => 'Boxes';

  @override
  String get statusOwned => 'Owned';

  @override
  String get statusInUse => 'In use';

  @override
  String statusLevel(int n) {
    return 'Lv $n';
  }

  @override
  String get perUseCost => 'Cost per use';

  @override
  String get tagFlavor => 'Flavour';

  @override
  String get tagFamily => 'Family';

  @override
  String get tagColor => 'Colour';

  @override
  String buyFor(String price) {
    return 'Buy · $price';
  }

  @override
  String get useItem => 'Use';

  @override
  String boughtItem(String name) {
    return 'Bought $name.';
  }

  @override
  String get buyNoMoney => 'Not enough money.';

  @override
  String buyLocked(int n) {
    return 'Needs level $n.';
  }

  @override
  String boxItemName(String color) {
    return '$color box';
  }

  @override
  String get pickAnItem => 'Tap an item for details';

  @override
  String levelUpTitle(int n) {
    return 'Level $n!';
  }

  @override
  String get levelUpBody => 'You can now buy these in the shop:';

  @override
  String get levelUpNothing =>
      'No new items at this level; your shop keeps growing.';

  @override
  String get ok => 'OK';

  @override
  String get dessertBase => 'Base';

  @override
  String sceneTitle(String unlock) {
    String _temp0 = intl.Intl.selectLogic(unlock, {
      'info': 'Getting to know each other',
      'taste': 'A confession of taste',
      'gift': 'A gift for you',
      'story': 'A special story',
      'recipe': 'A special recipe',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String sceneFriendship(int n) {
    return 'Friendship $n';
  }

  @override
  String sceneGiftReward(String name) {
    return 'Gift added to the book: $name';
  }

  @override
  String sceneRecipeReward(String name) {
    return 'New recipe on your menu: $name';
  }

  @override
  String get sceneInfoReward => 'A new fact opened in the book.';

  @override
  String get sceneTasteReward => 'Their tastes now show in the book.';

  @override
  String get sceneStoryReward => 'Only friends get to hear this story.';

  @override
  String infoLocked(int n) {
    return 'Opens at friendship $n';
  }

  @override
  String get customerFacts => 'Facts';

  @override
  String get customerTastes => 'Tastes';

  @override
  String nextMilestone(int n) {
    return 'Next: friendship $n';
  }

  @override
  String giftFrom(String name) {
    return 'From $name';
  }

  @override
  String get pickACustomer => 'Tap a customer';

  @override
  String get tutorialTitle => 'Tutorial';

  @override
  String tutorialText(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'welcome':
          'Welcome to Tatlı Durağı! First let\'s add your own recipe to the menu, then serve your first customer.',
      'board': 'Tap the menu board: new recipes are designed here.',
      'designBase': 'Drag the cupcake onto the grill (or just tap it).',
      'designCream': 'Tap the cream; the cupboard shows only creams.',
      'designPick': 'Pick the strawberry cream from the cupboard.',
      'closeCupboard': 'Close the cupboard: tap the handle on its edge.',
      'saveRecipe': 'Save the recipe and give it a name.',
      'exitDesign': 'Tap Exit to go back to the counter.',
      'book':
          'The book holds your menu, customers, gifts and the rules. Open it any time.',
      'street':
          'While the shop is closed, the cargo bike takes you shopping: ingredients, boxes and furniture.',
      'start': 'Press Start; your first customer is coming.',
      'accept':
          'Listen to the order and accept it. Patience starts now, but not during the tutorial.',
      'slip':
          'The order slip stays at the top: read what was asked here. Tap it to enlarge.',
      'kitchen': 'Go to the kitchen.',
      'base': 'Put a cupcake on the grill.',
      'dough': 'The slip says chocolate dough. Tap the dough.',
      'doughPick': 'Pick the chocolate dough.',
      'cream': 'Now tap the cream.',
      'creamPick': 'Pick the strawberry cream.',
      'decorTab': 'Open the Toppings tab.',
      'cherry': 'Pick the cherry, or drag it onto the dessert.',
      'cherryPlace': 'Tap the top of the cream to place the cherry.',
      'fridge': 'The dessert is ready. Put it in the fridge.',
      'box': 'Choose a box; any colour will do for this order.',
      'boxIn': 'Put the dessert from the rack into the box: tap or drag it.',
      'lid': 'Close the lid.',
      'counter': 'Go back to the counter.',
      'pay': 'Hand over the box: press Payment.',
      'card': 'The customer pays by card. Tap the card reader.',
      'farewell': 'Say goodbye to the customer.',
      'done':
          'You\'re ready! The rest is up to you. You can replay the tutorial from the menu.',
      'other': '?',
    });
    return '$_temp0';
  }

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialFinish => 'Finish';

  @override
  String get tutorialAskTitle => 'Start with the tutorial?';

  @override
  String get tutorialAskBody =>
      'A short tour: we design a recipe and serve the first order together. You can skip it and open it later from the menu.';

  @override
  String get tutorialAskYes => 'Let\'s go';

  @override
  String get tutorialAskNo => 'Skip';

  @override
  String get menuTutorial => 'Start the tutorial';

  @override
  String get tutorialOnlyAtDayStart =>
      'The tutorial opens at the start of a day (before pressing Start).';

  @override
  String get settingsLanguage => 'Language';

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
  String get settingsSound => 'Sound';

  @override
  String get musicVolume => 'Music';

  @override
  String get sfxVolume => 'Effects';

  @override
  String get settingsAccess => 'Accessibility';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reduceMotionInfo =>
      'Sliding and bouncing animations are turned off.';

  @override
  String get untimedMode => 'Untimed mode';

  @override
  String get untimedModeInfo =>
      'Patience never runs down; everything else is the same.';

  @override
  String get settingsTutorial => 'Tutorial';
}
