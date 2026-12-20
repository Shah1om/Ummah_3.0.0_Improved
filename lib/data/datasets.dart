import 'models.dart';

/// Статические данные. ВАЖНО: тексты хадисов, сунн и событий должны быть сверены
/// с первоисточниками (sunnah.com) и учёным перед публикацией.

/// Хадисы: только те, чьи источники и рассказчики известны и проверяемы.
const hadiths = <Hadith>[
  Hadith(
      text:
          'Поистине, дела оцениваются по намерениям, и каждому человеку воздастся за то, что он намеревался.',
      narrator: 'Умар ибн аль-Хаттаб',
      source: 'Бухари 1; Муслим 1907'),
  Hadith(
      text: 'Лучший из вас тот, кто изучает Коран и обучает ему других.',
      narrator: 'Усман ибн Аффан',
      source: 'Бухари 5027'),
  Hadith(
      text: 'Чистота — половина веры.',
      narrator: 'Абу Малик аль-Аш‘ари',
      source: 'Муслим 223'),
  Hadith(
      text:
          'Сильный — не тот, кто побеждает в борьбе, а тот, кто сдерживает себя в гневе.',
      narrator: 'Абу Хурайра',
      source: 'Бухари 6114'),
  Hadith(
      text: 'Улыбка в лицо брату твоему — садака.',
      narrator: 'Абу Зарр аль-Гифари',
      source: 'Тирмизи 1956'),
  Hadith(
      text: 'Рай находится под ногами матерей.',
      narrator: 'Му‘авия ибн Джахима',
      source: 'Насаи 3104'),
  Hadith(
      text: 'Облегчайте, а не затрудняйте; радуйте, а не отталкивайте.',
      narrator: 'Анас ибн Малик',
      source: 'Бухари 69'),
  Hadith(
      text: 'Не войдёт в Рай тот, чей сосед не в безопасности от его зла.',
      narrator: 'Абу Хурайра',
      source: 'Муслим 46'),
  Hadith(
      text: 'Верующий не будет ужален из одной и той же норы дважды.',
      narrator: 'Абу Хурайра',
      source: 'Бухари 6133'),
  Hadith(
      text: 'Лучший из вас тот, кто лучше всех относится к своей семье.',
      narrator: 'Аиша',
      source: 'Тирмизи 3895'),
  Hadith(
      text:
          'Кто верует в Аллаха и в Последний день, пусть говорит доброе или молчит.',
      narrator: 'Абу Хурайра',
      source: 'Бухари 6018'),
  Hadith(
      text: 'Самое любимое для Аллаха дело — молитва, совершённая вовремя.',
      narrator: 'Абдуллах ибн Масуд',
      source: 'Бухари 527'),
  Hadith(
      text:
          'Аллах не смотрит на ваши облики и имущество, но смотрит на ваши сердца и дела.',
      narrator: 'Абу Хурайра',
      source: 'Муслим 2564'),
  Hadith(
      text: 'Пост — это щит.', narrator: 'Абу Хурайра', source: 'Бухари 1894'),
  Hadith(
      text:
          'Мусульманин — брат мусульманина: он не притесняет его и не предаёт.',
      narrator: 'Абдуллах ибн Умар',
      source: 'Бухари 2442'),
  Hadith(
      text: 'Не угодил Аллаху тот, кто не благодарит людей.',
      narrator: 'Абу Хурайра',
      source: 'Тирмизи 1954'),
  Hadith(
      text:
          'Ближе всего раб к своему Господу во время земного поклона (суджуд).',
      narrator: 'Абу Хурайра',
      source: 'Муслим 482'),
  Hadith(
      text: 'Дуа, совершаемое между азаном и икамой, не отвергается.',
      narrator: 'Анас ибн Малик',
      source: 'Тирмизи 212'),
  Hadith(
      text: 'Лучшие из вас — те, у кого лучший нрав.',
      narrator: 'Абдуллах ибн Амр',
      source: 'Бухари 3559'),
  Hadith(
      text:
          'Кто облегчит трудности верующего, тому Аллах облегчит трудности в этом мире и в Последнем.',
      narrator: 'Абу Хурайра',
      source: 'Муслим 2699'),
];

/// Сунна-советы. Выбираются по дню хиджры, без случайности.
const sunnahTips = <SunnahTip>[
  SunnahTip(
      title: 'Бисмиллях перед едой',
      text: 'Начинать еду с имени Аллаха и есть правой рукой, а то, что ближе.',
      source: 'Бухари, Муслим'),
  SunnahTip(
      title: 'Мисвак',
      text:
          'Очищать зубы мисваком (сивваком) — это очищает рот и доставляет удовольствие Аллаху.',
      source: 'Бухари, Муслим'),
  SunnahTip(
      title: 'Приветствие',
      text: 'Первым приветствовать мусульманина словами «Ас-саляму алейкум».',
      source: 'Бухари, Муслим'),
  SunnahTip(
      title: 'Дуа при выходе из дома',
      text: '«Бисмиллях, таваккальту ‘алаллах» — при выходе из дома.',
      source: 'Абу Дауд, Тирмизи'),
  SunnahTip(
      title: 'Зикр после намаза',
      text:
          'После каждого фарда произносить «Субханаллах» 33 раза, «Альхамдулиллях» 33 и «Аллаху акбар» 33 раза.',
      source: 'Муслим'),
  SunnahTip(
      title: 'Аят аль-Курси',
      text: 'Читать аят аль-Курси после обязательных молитв.',
      source: 'Насаи'),
  SunnahTip(
      title: 'Ранний сон и ранний подъём',
      text:
          'Не спать до ночной молитвы без необходимости и вставать до рассвета.',
      source: 'Бухари'),
  SunnahTip(
      title: 'Ответ на чихание',
      text:
          'Чихнувший говорит «Альхамдулиллях», а слышащий отвечает «Йархамукаллах».',
      source: 'Бухари'),
  SunnahTip(
      title: 'Пить сидя',
      text: 'Пить воду небольшими глотками, сидя.',
      source: 'Бухари, Муслим'),
  SunnahTip(
      title: 'Улыбка', text: 'Улыбка брату — это садака.', source: 'Тирмизи'),
];

/// Исторические события, привязанные к конкретным датам хиджры.
const historicalEvents = <HistoricalEvent>[
  HistoricalEvent(
      hijriMonth: 1,
      hijriDay: 10,
      title: 'День Ашура',
      text:
          'День, в который Аллах спас пророка Мусу (мир ему) и его народ. Постятся 9-го и 10-го Мухаррама.'),
  HistoricalEvent(
      hijriMonth: 2,
      hijriDay: 1,
      title: 'Начало месяца Сафар',
      text:
          'Один из месяцев исламского календаря, названный в честь состояния земли в древности.'),
  HistoricalEvent(
      hijriMonth: 3,
      hijriDay: 12,
      title: 'Мавлид',
      text:
          'По традиции — день рождения Пророка Мухаммада ﷺ. Мнения учёных о праздновании различаются.'),
  HistoricalEvent(
      hijriMonth: 7,
      hijriDay: 27,
      title: 'Исра и Мирадж',
      text:
          'Ночное путешествие Пророка ﷺ в Иерусалим и вознесение на небеса, во время которого были предписаны пять намазов.'),
  HistoricalEvent(
      hijriMonth: 8,
      hijriDay: 15,
      title: 'Ночь середины Шаабана',
      text:
          'Ночь, которую многие мусульмане проводят в поклонении и мольбах. Мнения учёных о её особом статусе различаются.'),
  HistoricalEvent(
      hijriMonth: 9,
      hijriDay: 1,
      title: 'Начало Рамадана',
      text: 'Месяц поста, в котором был ниспослан Коран (Коран 2:185).'),
  HistoricalEvent(
      hijriMonth: 9,
      hijriDay: 17,
      title: 'Битва при Бадре',
      text: 'Первая крупная битва мусульман, произошла во 2-м году хиджры.'),
  HistoricalEvent(
      hijriMonth: 10,
      hijriDay: 1,
      title: 'Праздник Ураза-байрам',
      text: 'День разговения после Рамадана. Нельзя поститься в этот день.'),
  HistoricalEvent(
      hijriMonth: 10,
      hijriDay: 7,
      title: 'Битва при Ухуде',
      text:
          'Сражение в 3-м году хиджры, в котором погибли многие сподвижники.'),
  HistoricalEvent(
      hijriMonth: 12,
      hijriDay: 9,
      title: 'День Арафа',
      text:
          'День пребывания паломников на горе Арафат. Пост в этот день рекомендован тем, кто не совершает хадж.'),
  HistoricalEvent(
      hijriMonth: 12,
      hijriDay: 10,
      title: 'Курбан-байрам',
      text: 'Праздник жертвоприношения в память о пророке Ибрахиме (мир ему).'),
];

/// Видеоуроки. Ссылки на сторонние каналы — проверяйте доступность регулярно.
const videoLessons = <VideoLesson>[
  VideoLesson(
      category: 'Омовение',
      title: 'Как правильно делать гусль (полное омовение)',
      url: 'https://www.youtube.com/watch?v=kuVCBqyVyhA'),
  VideoLesson(
      category: 'Омовение',
      title: 'Как делать тахарат (омовение)',
      url: 'https://www.youtube.com/watch?v=ebsyCAlibuk'),
  VideoLesson(
      category: 'Намаз',
      title: 'Намаз по сунне — подробное описание молитвы Пророка ﷺ',
      url: 'https://www.youtube.com/watch?v=DzcnTP7cmgc',
      author: 'Шейх Халид аль-Фулейдж'),
  VideoLesson(
      category: 'Намаз',
      title: 'Утренний намаз (Фаджр)',
      url: 'https://www.youtube.com/watch?v=3F38GOAfvBU'),
  VideoLesson(
      category: 'Намаз',
      title: 'Полуденный намаз (Зухр)',
      url: 'https://www.youtube.com/watch?v=XJa9pM0JijE'),
  VideoLesson(
      category: 'Намаз',
      title: 'Послеполуденный намаз (Аср)',
      url: 'https://www.youtube.com/watch?v=TnkpwOCz90A'),
  VideoLesson(
      category: 'Намаз',
      title: 'Вечерний намаз (Магриб)',
      url: 'https://www.youtube.com/watch?v=qNPbtFXKuqQ'),
  VideoLesson(
      category: 'Намаз',
      title: 'Ночной намаз (Иша)',
      url: 'https://www.youtube.com/watch?v=NqCYp0U8h7M'),
  VideoLesson(
      category: 'Намаз',
      title: 'Нечётный намаз (Витр)',
      url: 'https://www.youtube.com/watch?v=krvBkfW3VoI'),
  VideoLesson(
      category: 'Намаз',
      title: 'Пятничная молитва (Джума), подробно',
      url: 'https://www.youtube.com/watch?v=BR74Di9agCg',
      author: 'Шейх Халид аль-Фулейдж'),
  VideoLesson(
      category: 'Коран',
      title: 'Как правильно читать суру аль-Фатиха',
      url: 'https://www.youtube.com/watch?v=1_5nuChi9qE'),
  VideoLesson(
      category: 'Коран',
      title: 'Правильное чтение суры аль-Ихлас',
      url: 'https://www.youtube.com/watch?v=OpRhvgg1-7M'),
  VideoLesson(
      category: 'Коран',
      title: 'Как правильно читать суру аль-Каусар',
      url: 'https://www.youtube.com/watch?v=noKCcbDHKVc'),
  VideoLesson(
      category: 'Основы',
      title: 'С чего начать изучение ислама',
      url: 'https://www.youtube.com/watch?v=jKVYaggCm80',
      author: 'Шейх Абдуррахман ас-Сугди'),
  VideoLesson(
      category: 'Основы',
      title: 'Что такое иман и ислам',
      url: 'https://www.youtube.com/watch?v=ZY46Rb5DGN0',
      author: 'Шейх Абдур-Раззак аль-Бадр'),
  VideoLesson(
      category: 'Основы',
      title: 'Столпы имана — вера в Аллаха',
      url: 'https://www.youtube.com/watch?v=A79jhQc33os'),
  VideoLesson(
      category: 'Основы',
      title: '5 столпов ислама',
      url: 'https://www.youtube.com/watch?v=L8Vo-iadQ3Y',
      author: 'Ильшат Абу Сальман'),
  VideoLesson(
      category: 'Дуа и зикры',
      title: 'Как делать дуа по сунне',
      url: 'https://www.youtube.com/watch?v=2or89d5_-dc',
      author: 'Шейх Халид аль-Фулейдж'),
  VideoLesson(
      category: 'Дуа и зикры',
      title: 'Какие зикры произносить после молитвы',
      url: 'https://www.youtube.com/watch?v=ko3t9FANx34',
      author: 'Шейх Халид аль-Мушейкъих'),
];

const videoCategories = [
  'Все',
  'Омовение',
  'Намаз',
  'Коран',
  'Основы',
  'Дуа и зикры'
];

/// Проверенный запасной список мечетей Стерлитамака. Используется, если OpenStreetMap недоступен.
/// Часы работы и время джумы НЕ хранятся здесь: их лучше уточнять у мечети.
const curatedMosquesSterlitamak = <Mosque>[
  Mosque(
      id: 'c1',
      name: 'Мечеть Халид бин Валид',
      address: 'ул. Мира, 15',
      lat: 53.6350,
      lon: 55.9485,
      hazrat: 'Ришат хазрат',
      isCurated: true),
  Mosque(
      id: 'c2',
      name: 'Мечеть Мухаммадсалим',
      address: 'ул. Караная Муратова, 13, мкр. Солнечный',
      lat: 53.6415,
      lon: 55.9610,
      hazrat: 'Рустам хазрат',
      isCurated: true),
  Mosque(
      id: 'c3',
      name: 'Мечеть Марьям',
      address: 'ул. Гоголя, 94',
      lat: 53.6150,
      lon: 55.9370,
      hazrat: 'Али хазрат',
      isCurated: true),
  Mosque(
      id: 'c4',
      name: 'Старая мечеть (Первая соборная)',
      address: 'ул. Латыпова, 47',
      lat: 53.6282,
      lon: 55.9521,
      hazrat: 'Мухаммед-хазрат',
      isCurated: true),
];
