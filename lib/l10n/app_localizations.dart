import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // Categories
  String get categoryOther => _getString('categoryOther');
  String get categoryBread => _getString('categoryBread');
  String get categoryFruits => _getString('categoryFruits');
  String get categoryVegetables => _getString('categoryVegetables');
  String get categoryCansJars => _getString('categoryCansJars');
  String get categorySpices => _getString('categorySpices');
  String get categoryOil => _getString('categoryOil');
  String get categoryReadyMeals => _getString('categoryReadyMeals');
  String get categorySweets => _getString('categorySweets');
  String get categoryCheeseMeat => _getString('categoryCheeseMeat');
  String get categoryDairy => _getString('categoryDairy');
  String get categoryMeatFish => _getString('categoryMeatFish');
  String get categoryPastaGrains => _getString('categoryPastaGrains');
  String get categoryFrozen => _getString('categoryFrozen');
  String get categoryNutsDriedFruits => _getString('categoryNutsDriedFruits');
  String get categorySalty => _getString('categorySalty');
  String get categoryAlcohol => _getString('categoryAlcohol');
  String get categoryDrinks => _getString('categoryDrinks');
  String get categoryChemicals => _getString('categoryChemicals');

  // Screens
  String get shoppingLists => _getString('shoppingLists');
  String get createShoppingList => _getString('createShoppingList');
  String get shoppingList => _getString('shoppingList');
  String get statisticsInsights => _getString('statisticsInsights');
  String get newList => _getString('newList');
  String get noShoppingListsYet => _getString('noShoppingListsYet');
  String get createYourFirstList => _getString('createYourFirstList');

  // List Details
  String get editListName => _getString('editListName');
  String get deleteList => _getString('deleteList');
  String get autoMoveCheckedItems => _getString('autoMoveCheckedItems');
  String get duplicateList => _getString('duplicateList');
  String get completed => _getString('completed');
  String get items => _getString('items');
  String get remaining => _getString('remaining');
  String get created => _getString('created');
  String get scheduled => _getString('scheduled');
  String get at => _getString('at');

  // Shopping Summary
  String get totalProducts => _getString('totalProducts');
  String get productsInCart => _getString('productsInCart');
  String get remainingToBuy => _getString('remainingToBuy');

  // Create List
  String get listName => _getString('listName');
  String get enterListName => _getString('enterListName');
  String get scheduleForLater => _getString('scheduleForLater');
  String get selectDate => _getString('selectDate');
  String get selectTime => _getString('selectTime');
  String get createList => _getString('createList');
  String get creating => _getString('creating');
  String get pleaseSelectBothDateAndTime => _getString('pleaseSelectBothDateAndTime');
  String get errorCreatingList => _getString('errorCreatingList');

  // Fast Add Item
  String get category => _getString('category');
  String get addItem => _getString('addItem');
  String get adding => _getString('adding');
  String get itemName => _getString('itemName');
  String get enterItemName => _getString('enterItemName');
  String get suggestions => _getString('suggestions');

  // Dialogs
  String get cancel => _getString('cancel');
  String get save => _getString('save');
  String get delete => _getString('delete');
  String get areYouSureDeleteList => _getString('areYouSureDeleteList');
  String get thisActionCannotBeUndone => _getString('thisActionCannotBeUndone');
  String get allItemsWillBeDeleted => _getString('allItemsWillBeDeleted');
  String get listDeleted => _getString('listDeleted');
  String get listCreated => _getString('listCreated');
  String get errorDuplicatingList => _getString('errorDuplicatingList');

  // Statistics
  String get totalLists => _getString('totalLists');
  String get totalItems => _getString('totalItems');
  String get averageListSize => _getString('averageListSize');
  String get mostBoughtItems => _getString('mostBoughtItems');
  String get shoppingFrequency => _getString('shoppingFrequency');
  String get last30Days => _getString('last30Days');
  String get noItemsYet => _getString('noItemsYet');
  String get noDataYet => _getString('noDataYet');
  String get addedTimes => _getString('addedTimes');
  String get totalQuantity => _getString('totalQuantity');

  // Theme
  String get switchToLightMode => _getString('switchToLightMode');
  String get switchToDarkMode => _getString('switchToDarkMode');

  // Language
  String get switchLanguage => _getString('switchLanguage');
  String get polish => _getString('polish');
  String get english => _getString('english');

  // Manual
  String get manual => _getString('manual');
  String get manualWelcome => _getString('manualWelcome');
  String get manualWelcomeDescription => _getString('manualWelcomeDescription');
  String get manualGettingStarted => _getString('manualGettingStarted');
  String get manualCreateList => _getString('manualCreateList');
  String get manualCreateListDescription => _getString('manualCreateListDescription');
  String get manualAddItems => _getString('manualAddItems');
  String get manualAddItemsDescription => _getString('manualAddItemsDescription');
  String get manualCheckItems => _getString('manualCheckItems');
  String get manualCheckItemsDescription => _getString('manualCheckItemsDescription');
  String get manualCategories => _getString('manualCategories');
  String get manualCategorySelection => _getString('manualCategorySelection');
  String get manualCategorySelectionDescription => _getString('manualCategorySelectionDescription');
  String get manualManageCategories => _getString('manualManageCategories');
  String get manualManageCategoriesDescription => _getString('manualManageCategoriesDescription');
  String get manualReorderCategories => _getString('manualReorderCategories');
  String get manualReorderCategoriesDescription => _getString('manualReorderCategoriesDescription');
  String get manualAdvancedFeatures => _getString('manualAdvancedFeatures');
  String get manualReorderItems => _getString('manualReorderItems');
  String get manualReorderItemsDescription => _getString('manualReorderItemsDescription');
  String get manualFavorites => _getString('manualFavorites');
  String get manualFavoritesDescription => _getString('manualFavoritesDescription');
  String get manualVoiceInput => _getString('manualVoiceInput');
  String get manualVoiceInputDescription => _getString('manualVoiceInputDescription');
  String get manualScheduledLists => _getString('manualScheduledLists');
  String get manualScheduledListsDescription => _getString('manualScheduledListsDescription');
  String get manualStatistics => _getString('manualStatistics');
  String get manualStatisticsDescription => _getString('manualStatisticsDescription');
  String get manualDuplicateList => _getString('manualDuplicateList');
  String get manualDuplicateListDescription => _getString('manualDuplicateListDescription');
  String get manualSettings => _getString('manualSettings');
  String get manualDarkMode => _getString('manualDarkMode');
  String get manualDarkModeDescription => _getString('manualDarkModeDescription');
  String get manualLanguage => _getString('manualLanguage');
  String get manualLanguageDescription => _getString('manualLanguageDescription');
  String get manualAutoMove => _getString('manualAutoMove');
  String get manualAutoMoveDescription => _getString('manualAutoMoveDescription');
  String get manualTips => _getString('manualTips');
  String get manualTip1 => _getString('manualTip1');
  String get manualTip2 => _getString('manualTip2');
  String get manualTip3 => _getString('manualTip3');
  String get manualTip4 => _getString('manualTip4');
  String get manualTip5 => _getString('manualTip5');

  // Category Management
  String get manageCategories => _getString('manageCategories');
  String get addCategory => _getString('addCategory');
  String get editCategory => _getString('editCategory');
  String get deleteCategory => _getString('deleteCategory');
  String get categoryName => _getString('categoryName');
  String get enterCategoryName => _getString('enterCategoryName');
  String get predefinedCategory => _getString('predefinedCategory');
  String get customCategory => _getString('customCategory');
  String get areYouSureDeleteCategory => _getString('areYouSureDeleteCategory');
  String get itemsWillBeMovedToOther => _getString('itemsWillBeMovedToOther');
  String get categoryNameAlreadyExists => _getString('categoryNameAlreadyExists');
  String get cannotEditPredefinedCategory => _getString('cannotEditPredefinedCategory');
  String get cannotDeletePredefinedCategory => _getString('cannotDeletePredefinedCategory');
  String get dragToReorder => _getString('dragToReorder');

  String _getString(String key) {
    switch (locale.languageCode) {
      case 'pl':
        return _polishStrings[key] ?? key;
      case 'en':
        return _englishStrings[key] ?? key;
      default:
        return _polishStrings[key] ?? key;
    }
  }

  static const Map<String, String> _polishStrings = {
    // Categories
    'categoryOther': 'INNE',
    'categoryBread': 'PIECZYWO',
    'categoryFruits': 'OWOCE',
    'categoryVegetables': 'WARZYWA',
    'categoryCansJars': 'PUSZKI / SLOIKI',
    'categorySpices': 'PRZYPRAWY',
    'categoryOil': 'OLEJ / OLIWA',
    'categoryReadyMeals': 'DANIA GOTOWE',
    'categorySweets': 'SLODYCZE',
    'categoryCheeseMeat': 'SERY / WEDLINY',
    'categoryDairy': 'NABIAL',
    'categoryMeatFish': 'MIESO / RYBY',
    'categoryPastaGrains': 'MAKARONY / KASZE / RYZE',
    'categoryFrozen': 'MROZONKI',
    'categoryNutsDriedFruits': 'ORZECHY / SUSZONE OWOCE',
    'categorySalty': 'SLONE',
    'categoryAlcohol': 'ALKOHOLE',
    'categoryDrinks': 'NAPOJE',
    'categoryChemicals': 'CHEMIA',

    // Screens
    'shoppingLists': 'Listy Zakupów',
    'createShoppingList': 'Utwórz Listę Zakupów',
    'shoppingList': 'Lista Zakupów',
    'statisticsInsights': 'Statystyki i Wglądy',
    'newList': 'Nowa Lista',
    'noShoppingListsYet': 'Brak list zakupów',
    'createYourFirstList': 'Utwórz swoją pierwszą listę',

    // List Details
    'editListName': 'Edytuj Nazwę Listy',
    'deleteList': 'Usuń Listę',
    'autoMoveCheckedItems': 'Automatycznie przenieś zaznaczone produkty',
    'duplicateList': 'Duplikuj Listę',
    'completed': 'Zakończona',
    'items': 'produktów',
    'remaining': 'pozostało',
    'created': 'Utworzono',
    'scheduled': 'Zaplanowano',
    'at': 'o',

    // Shopping Summary
    'totalProducts': 'ILOSC PRODUKTOW',
    'productsInCart': 'PRODUKTY W KOSZYKU',
    'remainingToBuy': 'POZOSTALE DO KUPIENIA',

    // Create List
    'listName': 'Nazwa Listy',
    'enterListName': 'Wprowadź nazwę listy',
    'scheduleForLater': 'Zaplanuj na później',
    'selectDate': 'Wybierz datę',
    'selectTime': 'Wybierz godzinę',
    'createList': 'Utwórz Listę',
    'creating': 'Tworzenie...',
    'pleaseSelectBothDateAndTime': 'Proszę wybrać zarówno datę, jak i godzinę',
    'errorCreatingList': 'Błąd podczas tworzenia listy',

    // Fast Add Item
    'category': 'Kategoria',
    'addItem': 'Dodaj Produkt',
    'adding': 'Dodawanie...',
    'itemName': 'Nazwa Produktu',
    'enterItemName': 'Wprowadź nazwę produktu',
    'suggestions': 'Sugestie',

    // Dialogs
    'cancel': 'Anuluj',
    'save': 'Zapisz',
    'delete': 'Usuń',
    'areYouSureDeleteList': 'Czy na pewno chcesz usunąć',
    'thisActionCannotBeUndone': 'Tej operacji nie można cofnąć.',
    'allItemsWillBeDeleted': 'Wszystkie produkty na tej liście zostaną trwale usunięte.',
    'listDeleted': 'Lista została usunięta',
    'listCreated': 'Lista została utworzona',
    'errorDuplicatingList': 'Błąd podczas duplikowania listy',

    // Statistics
    'totalLists': 'Wszystkie Listy',
    'totalItems': 'Wszystkie Produkty',
    'averageListSize': 'Średnia Wielkość Listy',
    'mostBoughtItems': 'Najczęściej Kupowane Produkty',
    'shoppingFrequency': 'Częstotliwość Zakupów',
    'last30Days': 'Ostatnie 30 Dni',
    'noItemsYet': 'Brak produktów',
    'noDataYet': 'Brak danych',
    'addedTimes': 'Dodano',
    'totalQuantity': 'Całkowita ilość',

    // Theme
    'switchToLightMode': 'Przełącz na Tryb Jasny',
    'switchToDarkMode': 'Przełącz na Tryb Ciemny',

    // Language
    'switchLanguage': 'Przełącz Język',
    'polish': 'Polski',
    'english': 'English',

    // Category Management
    'manageCategories': 'Zarządzaj Kategoriami',
    'addCategory': 'Dodaj Kategorię',
    'editCategory': 'Edytuj Kategorię',
    'deleteCategory': 'Usuń Kategorię',
    'categoryName': 'Nazwa Kategorii',
    'enterCategoryName': 'Wprowadź nazwę kategorii',
    'predefinedCategory': 'Kategoria Predefiniowana',
    'customCategory': 'Kategoria Własna',
    'areYouSureDeleteCategory': 'Czy na pewno chcesz usunąć tę kategorię?',
    'itemsWillBeMovedToOther': 'Wszystkie produkty w tej kategorii zostaną przeniesione do kategorii "INNE".',
    'categoryNameAlreadyExists': 'Kategoria o tej nazwie już istnieje',
    'cannotEditPredefinedCategory': 'Nie można edytować kategorii predefiniowanej',
    'cannotDeletePredefinedCategory': 'Nie można usunąć kategorii predefiniowanej',
    'dragToReorder': 'Przeciągnij, aby zmienić kolejność',

    // Manual
    'manual': 'Instrukcja',
    'manualWelcome': 'Witamy w aplikacji!',
    'manualWelcomeDescription': 'Ta aplikacja pomoże Ci zarządzać listami zakupów w prosty i efektywny sposób. Poniżej znajdziesz wszystkie funkcje i wskazówki, jak z nich korzystać.',
    'manualGettingStarted': 'Rozpocznij',
    'manualCreateList': 'Tworzenie listy',
    'manualCreateListDescription': 'Naciśnij przycisk "+" na ekranie głównym, aby utworzyć nową listę zakupów. Możesz nadać jej dowolną nazwę i opcjonalnie zaplanować ją na później z powiadomieniem.',
    'manualAddItems': 'Dodawanie produktów',
    'manualAddItemsDescription': 'Otwórz listę i naciśnij przycisk "+", aby dodać produkty. Możesz wybrać kategorię, użyć głosu lub wybrać z sugestii. Domyślnie wybrana jest kategoria "INNE" dla szybkiego dodawania.',
    'manualCheckItems': 'Oznaczanie produktów',
    'manualCheckItemsDescription': 'Naciśnij na produkt, aby oznaczyć go jako kupiony. Zaznaczone produkty są przekreślone i przenoszone na dół (jeśli włączono auto-przenoszenie).',
    'manualCategories': 'Kategorie',
    'manualCategorySelection': 'Wybór kategorii',
    'manualCategorySelectionDescription': 'Podczas dodawania produktu możesz wybrać kategorię z poziomej listy. Kategoria "INNE" jest domyślnie wybrana i znajduje się na początku listy.',
    'manualManageCategories': 'Zarządzanie kategoriami',
    'manualManageCategoriesDescription': 'Naciśnij ikonę kategorii w pasku aplikacji, aby zarządzać kategoriami. Możesz dodawać własne kategorie, edytować je i usuwać. Kategorie predefiniowane nie mogą być usunięte.',
    'manualReorderCategories': 'Zmiana kolejności kategorii',
    'manualReorderCategoriesDescription': 'W ekranie zarządzania kategoriami możesz przeciągnąć kategorię, aby zmienić jej kolejność. Kolejność jest zapisywana i używana w całej aplikacji.',
    'manualAdvancedFeatures': 'Zaawansowane funkcje',
    'manualReorderItems': 'Przenoszenie produktów',
    'manualReorderItemsDescription': 'Przytrzymaj produkt i przeciągnij go, aby zmienić kolejność w kategorii lub przenieść do innej kategorii. Możesz również przenosić produkty między kategoriami.',
    'manualFavorites': 'Ulubione produkty',
    'manualFavoritesDescription': 'Naciśnij ikonę gwiazdki przy produkcie, aby oznaczyć go jako ulubiony. Ulubione produkty są wyróżnione i łatwiej je znaleźć.',
    'manualVoiceInput': 'Wprowadzanie głosowe',
    'manualVoiceInputDescription': 'Naciśnij ikonę mikrofonu podczas dodawania produktu, aby użyć wprowadzania głosowego. Aplikacja rozpozna Twoje słowa i automatycznie wypełni nazwę produktu.',
    'manualScheduledLists': 'Zaplanowane listy',
    'manualScheduledListsDescription': 'Podczas tworzenia listy możesz wybrać datę i godzinę, aby otrzymać powiadomienie. Przydatne, gdy wiesz, że w określonym czasie będą promocje.',
    'manualStatistics': 'Statystyki',
    'manualStatisticsDescription': 'Naciśnij ikonę wykresu w pasku aplikacji, aby zobaczyć statystyki: najczęściej kupowane produkty, częstotliwość zakupów i średnią wielkość listy.',
    'manualDuplicateList': 'Duplikowanie listy',
    'manualDuplicateListDescription': 'Naciśnij menu (trzy kropki) przy liście i wybierz "Duplikuj listę", aby szybko utworzyć kopię istniejącej listy. Przydatne dla regularnych zakupów.',
    'manualSettings': 'Ustawienia i personalizacja',
    'manualDarkMode': 'Tryb ciemny',
    'manualDarkModeDescription': 'Naciśnij ikonę słońca/księżyca w pasku aplikacji, aby przełączyć między trybem jasnym a ciemnym. Ustawienie jest zapisywane automatycznie.',
    'manualLanguage': 'Zmiana języka',
    'manualLanguageDescription': 'Naciśnij ikonę globu w pasku aplikacji, aby przełączyć między językiem polskim a angielskim. Wszystkie kategorie i teksty interfejsu są tłumaczone.',
    'manualAutoMove': 'Auto-przenoszenie',
    'manualAutoMoveDescription': 'W menu listy możesz włączyć opcję "Auto-przenoszenie zaznaczonych produktów". Zaznaczone produkty będą automatycznie przenoszone na dół listy.',
    'manualTips': 'Wskazówki i porady',
    'manualTip1': 'Używaj kategorii "INNE" do szybkiego dodawania wielu produktów bez zmiany kategorii.',
    'manualTip2': 'Twórz własne kategorie dostosowane do Twoich potrzeb zakupowych.',
    'manualTip3': 'Używaj głosu podczas gotowania, gdy ręce są brudne.',
    'manualTip4': 'Duplikuj regularne listy zakupów, aby zaoszczędzić czas.',
    'manualTip5': 'Sprawdzaj statystyki, aby zobaczyć, które produkty kupujesz najczęściej.',
  };

  static const Map<String, String> _englishStrings = {
    // Categories
    'categoryOther': 'OTHER',
    'categoryBread': 'BREAD',
    'categoryFruits': 'FRUITS',
    'categoryVegetables': 'VEGETABLES',
    'categoryCansJars': 'CANS / JARS',
    'categorySpices': 'SPICES',
    'categoryOil': 'OIL / OLIVE OIL',
    'categoryReadyMeals': 'READY MEALS',
    'categorySweets': 'SWEETS',
    'categoryCheeseMeat': 'CHEESE / DELI',
    'categoryDairy': 'DAIRY',
    'categoryMeatFish': 'MEAT / FISH',
    'categoryPastaGrains': 'PASTA / GRAINS / RICE',
    'categoryFrozen': 'FROZEN',
    'categoryNutsDriedFruits': 'NUTS / DRIED FRUITS',
    'categorySalty': 'SALTY',
    'categoryAlcohol': 'ALCOHOL',
    'categoryDrinks': 'DRINKS',
    'categoryChemicals': 'CHEMICALS',

    // Screens
    'shoppingLists': 'Shopping Lists',
    'createShoppingList': 'Create Shopping List',
    'shoppingList': 'Shopping List',
    'statisticsInsights': 'Statistics & Insights',
    'newList': 'New List',
    'noShoppingListsYet': 'No shopping lists yet',
    'createYourFirstList': 'Create your first list',

    // List Details
    'editListName': 'Edit List Name',
    'deleteList': 'Delete List',
    'autoMoveCheckedItems': 'Auto-move checked items',
    'duplicateList': 'Duplicate List',
    'completed': 'Completed',
    'items': 'items',
    'remaining': 'remaining',
    'created': 'Created',
    'scheduled': 'Scheduled',
    'at': 'at',

    // Shopping Summary
    'totalProducts': 'TOTAL PRODUCTS',
    'productsInCart': 'PRODUCTS IN CART',
    'remainingToBuy': 'REMAINING TO BUY',

    // Create List
    'listName': 'List Name',
    'enterListName': 'Enter list name',
    'scheduleForLater': 'Schedule for later',
    'selectDate': 'Select Date',
    'selectTime': 'Select Time',
    'createList': 'Create List',
    'creating': 'Creating...',
    'pleaseSelectBothDateAndTime': 'Please select both date and time for the schedule',
    'errorCreatingList': 'Error creating list',

    // Fast Add Item
    'category': 'Category',
    'addItem': 'Add Item',
    'adding': 'Adding...',
    'itemName': 'Item Name',
    'enterItemName': 'Enter item name',
    'suggestions': 'Suggestions',

    // Dialogs
    'cancel': 'Cancel',
    'save': 'Save',
    'delete': 'Delete',
    'areYouSureDeleteList': 'Are you sure you want to delete',
    'thisActionCannotBeUndone': 'This action cannot be undone.',
    'allItemsWillBeDeleted': 'All items in this list will be permanently deleted.',
    'listDeleted': 'List deleted',
    'listCreated': 'List created',
    'errorDuplicatingList': 'Error duplicating list',

    // Statistics
    'totalLists': 'Total Lists',
    'totalItems': 'Total Items',
    'averageListSize': 'Average List Size',
    'mostBoughtItems': 'Most Bought Items',
    'shoppingFrequency': 'Shopping Frequency',
    'last30Days': 'Last 30 Days',
    'noItemsYet': 'No items yet',
    'noDataYet': 'No data yet',
    'addedTimes': 'Added',
    'totalQuantity': 'Total quantity',

    // Theme
    'switchToLightMode': 'Switch to Light Mode',
    'switchToDarkMode': 'Switch to Dark Mode',

    // Language
    'switchLanguage': 'Switch Language',
    'polish': 'Polski',
    'english': 'English',

    // Manual
    'manual': 'Manual',
    'manualWelcome': 'Welcome!',
    'manualWelcomeDescription': 'This app helps you manage your shopping lists in a simple and efficient way. Below you will find all features and tips on how to use them.',
    'manualGettingStarted': 'Getting Started',
    'manualCreateList': 'Creating a List',
    'manualCreateListDescription': 'Press the "+" button on the home screen to create a new shopping list. You can give it any name and optionally schedule it for later with a notification.',
    'manualAddItems': 'Adding Items',
    'manualAddItemsDescription': 'Open a list and press the "+" button to add items. You can select a category, use voice input, or choose from suggestions. "OTHER" category is selected by default for quick adding.',
    'manualCheckItems': 'Checking Items',
    'manualCheckItemsDescription': 'Tap on an item to mark it as purchased. Checked items are crossed out and moved to the bottom (if auto-move is enabled).',
    'manualCategories': 'Categories',
    'manualCategorySelection': 'Category Selection',
    'manualCategorySelectionDescription': 'When adding an item, you can select a category from the horizontal list. "OTHER" category is selected by default and appears first in the list.',
    'manualManageCategories': 'Managing Categories',
    'manualManageCategoriesDescription': 'Press the category icon in the app bar to manage categories. You can add your own categories, edit them, and delete them. Predefined categories cannot be deleted.',
    'manualReorderCategories': 'Reordering Categories',
    'manualReorderCategoriesDescription': 'In the category management screen, you can drag a category to change its order. The order is saved and used throughout the app.',
    'manualAdvancedFeatures': 'Advanced Features',
    'manualReorderItems': 'Reordering Items',
    'manualReorderItemsDescription': 'Long-press and drag an item to change its order within a category or move it to another category. You can also move items between categories.',
    'manualFavorites': 'Favorites',
    'manualFavoritesDescription': 'Press the star icon next to an item to mark it as favorite. Favorite items are highlighted and easier to find.',
    'manualVoiceInput': 'Voice Input',
    'manualVoiceInputDescription': 'Press the microphone icon when adding an item to use voice input. The app will recognize your words and automatically fill in the item name.',
    'manualScheduledLists': 'Scheduled Lists',
    'manualScheduledListsDescription': 'When creating a list, you can select a date and time to receive a notification. Useful when you know there will be sales at a specific time.',
    'manualStatistics': 'Statistics',
    'manualStatisticsDescription': 'Press the chart icon in the app bar to see statistics: most bought items, shopping frequency, and average list size.',
    'manualDuplicateList': 'Duplicating Lists',
    'manualDuplicateListDescription': 'Press the menu (three dots) next to a list and select "Duplicate List" to quickly create a copy of an existing list. Useful for regular shopping.',
    'manualSettings': 'Settings & Customization',
    'manualDarkMode': 'Dark Mode',
    'manualDarkModeDescription': 'Press the sun/moon icon in the app bar to switch between light and dark mode. The setting is saved automatically.',
    'manualLanguage': 'Language',
    'manualLanguageDescription': 'Press the globe icon in the app bar to switch between Polish and English. All categories and interface texts are translated.',
    'manualAutoMove': 'Auto-Move',
    'manualAutoMoveDescription': 'In the list menu, you can enable "Auto-move checked items". Checked items will be automatically moved to the bottom of the list.',
    'manualTips': 'Tips & Tricks',
    'manualTip1': 'Use the "OTHER" category for quickly adding many items without changing categories.',
    'manualTip2': 'Create your own categories tailored to your shopping needs.',
    'manualTip3': 'Use voice input while cooking when your hands are dirty.',
    'manualTip4': 'Duplicate regular shopping lists to save time.',
    'manualTip5': 'Check statistics to see which items you buy most frequently.',
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['pl', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
