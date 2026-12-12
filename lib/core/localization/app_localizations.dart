import 'package:flutter/material.dart';
import '../../features/auth/providers/settings_provider.dart';

class AppLocalizations {
  final AppLanguage currentLanguage;

  const AppLocalizations(this.currentLanguage);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  String _text(String en, String hy, String ru) {
    return switch (currentLanguage) {
      AppLanguage.english => en,
      AppLanguage.armenian => hy,
      AppLanguage.russian => ru,
    };
  }

  // Navigation
  String get home => _text('Home', 'Գլխավոր', 'Главная');
  String get explore => _text('Explore', 'Բացահայտել', 'Обзор');
  String get create => _text('Create', 'Ստեղծել', 'Создать');
  String get messages => _text('Messages', 'Հաղորդագրություններ', 'Сообщения');
  String get profile => _text('Profile', 'Իմ էջը', 'Профиль');
  String get settings => _text('Settings', 'Կարգավորումներ', 'Настройки');

  // Settings
  String get language => _text('Language', 'Լեզու', 'Язык');
  String get appearance => _text('Appearance', 'Արտաքին տեսք', 'Внешний вид');
  String get notifications =>
      _text('Notifications', 'Ծանուցումներ', 'Уведомления');
  String get darkMode => _text('Dark mode', 'Մուգ ռեժիմ', 'Тёмная тема');
  String get lightMode => _text('Light mode', 'Բաց ռեժիմ', 'Светлая тема');
  String get logout => _text('Log out', 'Դուրս գալ', 'Выйти');
  String get save => _text('Save', 'Պահպանել', 'Сохранить');
  String get cancel => _text('Cancel', 'Չեղարկել', 'Отмена');

  // General
  String get search => _text('Search', 'Որոնել', 'Поиск');
  String get edit => _text('Edit', 'Խմբագրել', 'Изменить');
  String get delete => _text('Delete', 'Ջնջել', 'Удалить');
  String get loading => _text('Loading...', 'Բեռնվում է...', 'Загрузка...');
  String get error => _text(
    'Something went wrong',
    'Ինչ-որ բան սխալ է տեղի ունեցել',
    'Что-то пошло не так',
  );
  String get retry => _text('Retry', 'Կրկին փորձել', 'Повторить');

  // Profile
  String get followers => _text('Followers', 'Հետևորդներ', 'Подписчики');
  String get following => _text('Following', 'Հետևում է', 'Подписки');
  String get posts => _text('Posts', 'Գրառումներ', 'Публикации');
  String get bio => _text('Bio', 'Իմ մասին', 'О себе');

  // Creator Profile
  String get creatorProfile =>
      _text('Creator Profile', 'Ստեղծողի էջ', 'Профиль автора');

  String get about => _text('About', 'Իմ մասին', 'О себе');

  String get portfolio => _text('Portfolio', 'Պորտֆոլիո', 'Портфолио');

  String get noProjectsPublished => _text(
    'No projects published yet.',
    'Դեռևս նախագծեր չեն հրապարակվել։',
    'Пока нет опубликованных проектов.',
  );

  String creatorAbout(String name, String profession, String category) {
    return _text(
      '$name is a creative $profession interested in $category.',
      '$name-ը ստեղծագործող է, մասնագիտանում է «$profession» ոլորտում և հետաքրքրված է «$category»-ով։',
      '$name — творческий человек, $profession, интересующийся направлением «$category».',
    );
  }

  // Following
  String get myFollowing =>
      _text('My Following', 'Իմ հետևածները', 'Мои подписки');

  String get noCreatorsYet =>
      _text('No creators yet', 'Դեռ ստեղծագործողներ չկան', 'Пока нет авторов');

  String get discoverAndFollow => _text(
    'Discover creative people and follow their journey.',
    'Բացահայտիր ստեղծագործող մարդկանց և հետևիր նրանց գործունեությանը։',
    'Открывай творческих людей и следи за их работами.',
  );

  String get exploreCreators => _text(
    'Explore creators',
    'Բացահայտել ստեղծագործողներին',
    'Найти авторов',
  );

  String followingCreatorsCount(int count) {
    return _text(
      '$count creators you follow',
      'Դու հետևում ես $count ստեղծագործողի',
      'Вы подписаны на авторов: $count',
    );
  }

  String get unfollow => _text('Unfollow', 'Չհետևել', 'Отписаться');

  // Home
  String get welcome => _text(
    'Create. Connect. Inspire.',
    'Ստեղծիր։ Միացիր։ Ոգեշնչիր։',
    'Создавай. Общайся. Вдохновляй.',
  );

  String get welcomeSubtitle => _text(
    'Discover creativity and connect with artists.',
    'Բացահայտիր ստեղծագործական աշխարհը և միացիր արվեստագետներին։',
    'Открой мир творчества и общайся с художниками.',
  );

  String get creativeCircle =>
      _text('Creative circle', 'Ստեղծագործական շրջան', 'Творческий круг');

  String get inspirationFeed => _text(
    'Your inspiration feed',
    'Քո ոգեշնչման ժապավենը',
    'Лента вдохновения',
  );

  String get latest => _text('Latest', 'Վերջինները', 'Последние');

  String get yourStory =>
      _text('Your story', 'Քո պատմությունը', 'Ваша история');

  String get storiesUnavailable => _text(
    'Stories are unavailable',
    'Պատմությունները հասանելի չեն',
    'Истории недоступны',
  );

  String get shareFirstStory => _text(
    'Share your first story',
    'Կիսվիր քո առաջին պատմությամբ',
    'Поделитесь своей первой историей',
  );

  String get digitalArtist =>
      _text('Digital Artist', 'Թվային նկարիչ', 'Цифровой художник');

  String get annaDescription => _text(
    'Creating colorful digital worlds.',
    'Ստեղծում է գունեղ թվային աշխարհներ։',
    'Создаёт красочные цифровые миры.',
  );

  String get digitalArt =>
      _text('Digital Art', 'Թվային արվեստ', 'Цифровое искусство');

  String get graphicDesigner =>
      _text('Graphic Designer', 'Գրաֆիկ դիզայներ', 'Графический дизайнер');

  String get mikaDescription => _text(
    'Designing ideas into reality.',
    'Գաղափարները վերածում է իրականության։',
    'Воплощает идеи в реальность.',
  );

  String get design => _text('Design', 'Դիզայն', 'Дизайн');

  // Posts
  String get createPost =>
      _text('Create post', 'Ստեղծել գրառում', 'Создать публикацию');

  // Explore
  String get exploreSubtitle => _text(
    'Discover people, ideas and creative work.',
    'Բացահայտիր մարդկանց, գաղափարներն ու ստեղծագործությունները։',
    'Открывай людей, идеи и творческие работы.',
  );

  String get searchCreatorsHint => _text(
    'Search creators or professions',
    'Որոնել ստեղծագործողների կամ մասնագիտությունների',
    'Поиск авторов или профессий',
  );

  String get categories => _text('Categories', 'Կատեգորիաներ', 'Категории');

  String get allCategory => _text('All', 'Բոլորը', 'Все');
  String get artCategory => _text('Art', 'Արվեստ', 'Искусство');
  String get designCategory => _text('Design', 'Դիզայն', 'Дизайн');

  String get photographyCategory =>
      _text('Photography', 'Լուսանկարչություն', 'Фотография');

  String get musicCategory => _text('Music', 'Երաժշտություն', 'Музыка');

  String get writingCategory =>
      _text('Writing', 'Գրականություն', 'Писательство');

  String get technologyCategory =>
      _text('Technology', 'Տեխնոլոգիա', 'Технологии');

  String get findCreativeCommunity => _text(
    'Find your creative community',
    'Գտիր քո ստեղծագործական համայնքը',
    'Найди своё творческое сообщество',
  );

  String get meetCreatorsDescription => _text(
    'Meet creators, share ideas and discover new collaborations.',
    'Ծանոթացիր ստեղծագործողների հետ, կիսվիր գաղափարներով և գտիր համագործակցության նոր հնարավորություններ։',
    'Знакомься с авторами, делись идеями и находи новые возможности для сотрудничества.',
  );

  String get creatorsToDiscover =>
      _text('Creators to discover', 'Ստեղծագործողներ', 'Авторы');

  String get creators => _text('creators', 'ստեղծագործող', 'авторов');

  String get noCreatorsFound => _text(
    'No creators found.',
    'Ստեղծագործողներ չեն գտնվել։',
    'Авторы не найдены.',
  );

  String get tryAnotherSearch => _text(
    'Try another search or category.',
    'Փորձիր այլ որոնում կամ կատեգորիա։',
    'Попробуй другой запрос или категорию.',
  );

  String get photographer => _text('Photographer', 'Լուսանկարիչ', 'Фотограф');

  String get musicProducer =>
      _text('Music producer', 'Երաժշտական պրոդյուսեր', 'Музыкальный продюсер');

  String get developer => _text('Developer', 'Ծրագրավորող', 'Разработчик');

  String get creativeWriter =>
      _text('Creative writer', 'Ստեղծագործ գրող', 'Писатель');

  String get follow => _text('Follow', 'Հետևել', 'Подписаться');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'hy', 'ru'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final selectedLanguage = switch (locale.languageCode) {
      'hy' => AppLanguage.armenian,
      'ru' => AppLanguage.russian,
      _ => AppLanguage.english,
    };

    return AppLocalizations(selectedLanguage);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
