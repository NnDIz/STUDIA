import 'school_lesson_catalog.dart';

enum SchoolExerciseKind { calculation, wordProblem, reverseProblem, concept, multipleChoice, errorAnalysis, graphInterpretation }

class SchoolExercise {
  final String id;
  final SchoolExerciseKind kind;
  final String title;
  final String prompt;
  final String difficulty;
  final List<String> acceptedAnswers;
  final String hint;
  final List<String> solutionSteps;
  final String explanation;
  final List<String> options;

  const SchoolExercise({
    required this.id, required this.kind, required this.title,
    required this.prompt, required this.difficulty,
    required this.acceptedAnswers, required this.hint,
    required this.solutionSteps, required this.explanation,
    this.options = const [],
  });

  bool check(String answer) {
    final normalized = SchoolLessonCatalog.normalizeAnswer(answer);
    return normalized.isNotEmpty && acceptedAnswers.any((value) =>
      SchoolLessonCatalog.normalizeAnswer(value) == normalized);
  }
}

/// Curated offline tasks with different formats, difficulty and individual solutions.
class SchoolExerciseBank {
  static List<SchoolExercise> forLesson(SchoolLesson lesson) {
    final key = '${lesson.grade}|${lesson.subject}|${lesson.topic}';
    return _bank[key] ?? [
      SchoolExercise(
        id: '${lesson.grade}-${lesson.topic}-practice',
        kind: SchoolExerciseKind.calculation,
        title: 'Закрепление темы',
        prompt: lesson.practiceQuestion,
        difficulty: 'Базовый',
        acceptedAnswers: lesson.acceptedAnswers,
        hint: 'Вспомни правило из теории и повтори порядок действий из разобранного примера.',
        solutionSteps: lesson.exampleSteps,
        explanation: lesson.explanation,
      ),
    ];
  }

  static const Map<String, List<SchoolExercise>> _bank = {
    '1|Математика|Сложение и вычитание до 10': [
      SchoolExercise(id:'g1-add-1',kind:SchoolExerciseKind.calculation,title:'Посчитай',prompt:'Вычисли: 6 + 3 − 2.',difficulty:'Базовый',acceptedAnswers:['7','семь'],hint:'Выполняй действия слева направо.',solutionSteps:['6 + 3 = 9.','9 − 2 = 7.'],explanation:'Сначала прибавили три, затем убрали два. Получилось 7.'),
      SchoolExercise(id:'g1-add-2',kind:SchoolExerciseKind.wordProblem,title:'Задача про карандаши',prompt:'У Пети было 8 карандашей. Два он отдал другу. Сколько осталось?',difficulty:'Базовый',acceptedAnswers:['6','шесть'],hint:'Если предметы отдают, их количество уменьшается.',solutionSteps:['Было 8 карандашей.','Отдали 2, значит считаем 8 − 2.','8 − 2 = 6.'],explanation:'Осталось 6 карандашей.'),
      SchoolExercise(id:'g1-add-3',kind:SchoolExerciseKind.reverseProblem,title:'Найди неизвестное',prompt:'□ + 4 = 9. Какое число стоит в окошке?',difficulty:'Средний',acceptedAnswers:['5','пять'],hint:'Подумай, сколько нужно прибавить к 4, чтобы получить 9.',solutionSteps:['Неизвестное слагаемое находим вычитанием.','9 − 4 = 5.'],explanation:'Проверка: 5 + 4 = 9.'),
    ],

    '2|Математика|Табличное умножение': [
      SchoolExercise(id:'g2-mul-1',kind:SchoolExerciseKind.calculation,title:'Умножение как сложение',prompt:'Вычисли: 7 × 4.',difficulty:'Базовый',acceptedAnswers:['28','двадцать восемь'],hint:'Сложи четыре семёрки или вспомни таблицу умножения.',solutionSteps:['7 × 4 = 7 + 7 + 7 + 7.','14 + 14 = 28.'],explanation:'Четыре группы по семь дают 28.'),
      SchoolExercise(id:'g2-mul-2',kind:SchoolExerciseKind.wordProblem,title:'Коробки с фломастерами',prompt:'В 5 коробках лежит по 8 фломастеров. Сколько фломастеров всего?',difficulty:'Средний',acceptedAnswers:['40','сорок'],hint:'Одинаковое количество в каждой коробке — умножение.',solutionSteps:['5 коробок по 8 штук: 5 × 8.','5 × 8 = 40.'],explanation:'Всего 40 фломастеров.'),
      SchoolExercise(id:'g2-mul-3',kind:SchoolExerciseKind.multipleChoice,title:'Выбери верное равенство',prompt:'Какое выражение равно 6 × 3?',difficulty:'Базовый',acceptedAnswers:['6 + 6 + 6'],options:['6 + 3','6 + 6 + 6','6 × 6'],hint:'Умножение 6 на 3 — это три группы по шесть.',solutionSteps:['6 × 3 = 6 + 6 + 6.','6 + 6 + 6 = 18.'],explanation:'Верный вариант — 6 + 6 + 6.'),
      SchoolExercise(id:'g2-mul-4',kind:SchoolExerciseKind.reverseProblem,title:'Найди число в группе',prompt:'Всего 36 конфет разложили поровну в 4 пакета. Сколько конфет в каждом?',difficulty:'Средний',acceptedAnswers:['9','девять'],hint:'Нужно разделить общее количество на число пакетов.',solutionSteps:['36 ÷ 4 = 9.','Проверка: 9 × 4 = 36.'],explanation:'В каждом пакете по 9 конфет.'),
    ],
    '3|Математика|Таблица умножения и деления': [
      SchoolExercise(id:'g3-mul-1',kind:SchoolExerciseKind.calculation,title:'Порядок действий',prompt:'Вычисли: 36 ÷ 4 + 7 × 3.',difficulty:'Средний',acceptedAnswers:['30','тридцать'],hint:'Сначала выполняются умножение и деление, затем сложение.',solutionSteps:['36 ÷ 4 = 9.','7 × 3 = 21.','9 + 21 = 30.'],explanation:'Ответ: 30.'),
      SchoolExercise(id:'g3-mul-2',kind:SchoolExerciseKind.wordProblem,title:'Места в рядах',prompt:'В зале 6 рядов по 9 мест. 7 мест свободны. Сколько зрителей сидит в зале?',difficulty:'Средний',acceptedAnswers:['47','сорок семь'],hint:'Сначала найди общее число мест, затем вычти свободные.',solutionSteps:['Всего мест: 6 × 9 = 54.','Занято: 54 − 7 = 47.'],explanation:'В зале сидят 47 зрителей.'),
      SchoolExercise(id:'g3-mul-3',kind:SchoolExerciseKind.errorAnalysis,title:'Найди ошибку',prompt:'Ученик решил: 48 ÷ 6 = 7. На сколько он ошибся в ответе?',difficulty:'Повышенный',acceptedAnswers:['1','один'],hint:'Проверь деление обратным действием.',solutionSteps:['48 ÷ 6 = 8, потому что 8 × 6 = 48.','Ученик написал 7.','8 − 7 = 1.'],explanation:'Правильный ответ 8; ошибка составляет 1.'),
    ],
    '4|Математика|Скорость, время и расстояние': [
      SchoolExercise(id:'g4-motion-1',kind:SchoolExerciseKind.calculation,title:'Найди время',prompt:'Путь 150 км пройден со скоростью 50 км/ч. Сколько часов заняла поездка?',difficulty:'Базовый',acceptedAnswers:['3','3 ч','3ч'],hint:'Время равно расстоянию, делённому на скорость.',solutionSteps:['t = S / v.','t = 150 / 50 = 3 ч.'],explanation:'Поездка длилась 3 часа.'),
      SchoolExercise(id:'g4-motion-2',kind:SchoolExerciseKind.wordProblem,title:'Два велосипедиста',prompt:'Первый велосипедист проехал 12 км, второй — 9 км. На сколько километров больше проехал первый?',difficulty:'Базовый',acceptedAnswers:['3','3 км','3км'],hint:'Найди разность расстояний.',solutionSteps:['12 − 9 = 3.'],explanation:'Первый проехал на 3 км больше.'),
      SchoolExercise(id:'g4-motion-3',kind:SchoolExerciseKind.multipleChoice,title:'Выбери формулу',prompt:'Как найти расстояние при известной скорости v и времени t?',difficulty:'Базовый',acceptedAnswers:['S=v×t'],options:['S=v+t','S=v×t','S=t/v'],hint:'Если скорость постоянна, за каждый час проходит одинаковое расстояние.',solutionSteps:['Расстояние равно скорости, умноженной на время.','S = v × t.'],explanation:'Правильная формула: S = v × t.'),
    ],
    '6|Математика|Отношения и пропорции': [
      SchoolExercise(id:'g6-ratio-1',kind:SchoolExerciseKind.calculation,title:'Сократи отношение',prompt:'Сократи отношение 18 : 24. Введи через двоеточие.',difficulty:'Базовый',acceptedAnswers:['3:4','3/4'],hint:'Раздели оба числа на их наибольший общий делитель.',solutionSteps:['НОД(18, 24) = 6.','18 ÷ 6 = 3.','24 ÷ 6 = 4.'],explanation:'Сокращённое отношение — 3 : 4.'),
      SchoolExercise(id:'g6-ratio-2',kind:SchoolExerciseKind.wordProblem,title:'Сок на компанию',prompt:'Для 4 стаканов нужно 600 мл сока. Сколько миллилитров нужно для 10 таких стаканов?',difficulty:'Средний',acceptedAnswers:['1500','1500 мл','1500мл'],hint:'Сначала найди расход на один стакан.',solutionSteps:['600 ÷ 4 = 150 мл на стакан.','150 × 10 = 1500 мл.'],explanation:'Для десяти стаканов нужно 1500 мл.'),
      SchoolExercise(id:'g6-ratio-3',kind:SchoolExerciseKind.reverseProblem,title:'Восстанови пропорцию',prompt:'В пропорции 3/5 = x/20 найди x.',difficulty:'Повышенный',acceptedAnswers:['12','двенадцать'],hint:'Во сколько раз 5 превратилось в 20? Во столько же раз увеличь 3.',solutionSteps:['20 ÷ 5 = 4.','x = 3 × 4 = 12.'],explanation:'x = 12.'),
    ],
    '9|Физика|Электрические цепи': [
      SchoolExercise(id:'g9-circuit-1',kind:SchoolExerciseKind.calculation,title:'Мощность прибора',prompt:'Прибор работает при напряжении 220 В и токе 0,5 А. Найди мощность в ваттах.',difficulty:'Базовый',acceptedAnswers:['110','110 вт','110вт'],hint:'Мощность электрического тока: P = U × I.',solutionSteps:['P = U × I.','P = 220 × 0,5 = 110 Вт.'],explanation:'Мощность прибора — 110 Вт.'),
      SchoolExercise(id:'g9-circuit-2',kind:SchoolExerciseKind.wordProblem,title:'Последовательное соединение',prompt:'Два резистора 4 Ом и 6 Ом соединены последовательно. Найди общее сопротивление.',difficulty:'Средний',acceptedAnswers:['10','10 ом','10ом'],hint:'При последовательном соединении сопротивления складываются.',solutionSteps:['Rобщ = R1 + R2.','Rобщ = 4 + 6 = 10 Ом.'],explanation:'Общее сопротивление равно 10 Ом.'),
      SchoolExercise(id:'g9-circuit-3',kind:SchoolExerciseKind.errorAnalysis,title:'Проверь рассуждение',prompt:'Ученик утверждает: при последовательном соединении ток через каждый резистор разный. Верно ли это? Ответь да или нет.',difficulty:'Повышенный',acceptedAnswers:['нет'],hint:'В последовательной цепи нет разветвлений.',solutionSteps:['В последовательной цепи заряд проходит через все элементы по одному пути.','Сила тока одинакова на каждом участке.'],explanation:'Нет. При последовательном соединении ток одинаков во всех элементах.'),
    ],
    '5|Математика|Сложение и вычитание дробей': [
      SchoolExercise(id:'g5-frac-1',kind:SchoolExerciseKind.calculation,title:'Общий знаменатель',prompt:'Вычисли: 2/5 + 1/5.',difficulty:'Базовый',acceptedAnswers:['3/5','0.6','0,6'],hint:'Знаменатели уже одинаковые.',solutionSteps:['Складываем числители: 2 + 1 = 3.','Знаменатель 5 оставляем.','Получаем 3/5.'],explanation:'Три пятых — это 0,6.'),
      SchoolExercise(id:'g5-frac-2',kind:SchoolExerciseKind.wordProblem,title:'Часть пиццы',prompt:'Пиццу разделили на 8 равных кусков. Съели 3 куска. Какая часть пиццы осталась? Ответ дробью.',difficulty:'Средний',acceptedAnswers:['5/8'],hint:'Из целой пиццы 8/8 вычти съеденные 3/8.',solutionSteps:['Вся пицца — 8/8.','Осталось 8/8 − 3/8.','Получаем 5/8.'],explanation:'Осталось пять из восьми равных частей.'),
      SchoolExercise(id:'g5-frac-3',kind:SchoolExerciseKind.reverseProblem,title:'Восстанови число',prompt:'Число x разделили на 4 и получили 3/4. Найди x.',difficulty:'Повышенный',acceptedAnswers:['3','три'],hint:'Умножь обе части равенства на 4.',solutionSteps:['x/4 = 3/4.','Умножаем обе части на 4.','x = 3.'],explanation:'Проверка: 3/4 = 3/4.'),
    ],
    '7|Алгебра|Линейные уравнения': [
      SchoolExercise(id:'g7-eq-1',kind:SchoolExerciseKind.calculation,title:'Уравнение со скобками',prompt:'Реши: 2(x + 3) = 14. Введи x.',difficulty:'Базовый',acceptedAnswers:['4','четыре'],hint:'Сначала раздели обе части на 2.',solutionSteps:['2(x + 3) = 14.','x + 3 = 7.','x = 7 − 3 = 4.','Проверка: 2 × (4 + 3) = 14.'],explanation:'Корень уравнения x = 4.'),
      SchoolExercise(id:'g7-eq-2',kind:SchoolExerciseKind.wordProblem,title:'Возраст',prompt:'Сестре x лет, брат на 5 лет старше. Вместе им 21 год. Сколько лет сестре?',difficulty:'Средний',acceptedAnswers:['8','восемь'],hint:'Запиши: x + (x + 5) = 21.',solutionSteps:['Составляем уравнение: x + x + 5 = 21.','2x = 16.','x = 8.'],explanation:'Сестре 8 лет, брату 13; вместе 21.'),
      SchoolExercise(id:'g7-eq-3',kind:SchoolExerciseKind.reverseProblem,title:'Найди коэффициент',prompt:'При каком значении a число x = 3 является корнем уравнения ax + 2 = 17?',difficulty:'Повышенный',acceptedAnswers:['5','пять'],hint:'Подставь x = 3 в уравнение.',solutionSteps:['3a + 2 = 17.','3a = 15.','a = 5.'],explanation:'При a = 5 получаем 5 × 3 + 2 = 17.'),
    ],
    '8|Геометрия|Теорема Пифагора': [
      SchoolExercise(id:'g8-pyth-1',kind:SchoolExerciseKind.calculation,title:'Найди гипотенузу',prompt:'Катеты равны 6 см и 8 см. Найди гипотенузу в сантиметрах.',difficulty:'Базовый',acceptedAnswers:['10','10 см','10см'],hint:'Используй c² = a² + b².',solutionSteps:['c² = 6² + 8².','c² = 36 + 64 = 100.','c = √100 = 10.'],explanation:'Гипотенуза равна 10 см.'),
      SchoolExercise(id:'g8-pyth-2',kind:SchoolExerciseKind.wordProblem,title:'Лестница у стены',prompt:'Лестница длиной 13 м стоит у стены. Нижний конец отстоит от стены на 5 м. На какой высоте находится верхний конец?',difficulty:'Средний',acceptedAnswers:['12','12 м','12м'],hint:'Лестница — гипотенуза прямоугольного треугольника.',solutionSteps:['h² + 5² = 13².','h² = 169 − 25 = 144.','h = 12 м.'],explanation:'Верх лестницы находится на высоте 12 м.'),
      SchoolExercise(id:'g8-pyth-3',kind:SchoolExerciseKind.reverseProblem,title:'Проверь треугольник',prompt:'Стороны треугольника 7, 24 и 25. Является ли он прямоугольным? Ответь да или нет.',difficulty:'Повышенный',acceptedAnswers:['да','yes'],hint:'Проверь равенство 7² + 24² = 25².',solutionSteps:['7² = 49, 24² = 576.','49 + 576 = 625.','25² = 625.','Равенство выполняется.'],explanation:'Да, по обратной теореме Пифагора треугольник прямоугольный.'),
    ],
    '8|Физика|Закон Ома': [
      SchoolExercise(id:'g8-ohm-1',kind:SchoolExerciseKind.calculation,title:'Найди напряжение',prompt:'Через резистор 6 Ом течёт ток 2 А. Найди напряжение в вольтах.',difficulty:'Базовый',acceptedAnswers:['12','12 в','12в'],hint:'Вырази напряжение из закона Ома: U = I × R.',solutionSteps:['U = I × R.','U = 2 × 6 = 12 В.'],explanation:'Напряжение равно 12 В.'),
      SchoolExercise(id:'g8-ohm-2',kind:SchoolExerciseKind.wordProblem,title:'Лампа в цепи',prompt:'На лампе напряжение 12 В, сопротивление 24 Ом. Какой ток течёт через неё?',difficulty:'Средний',acceptedAnswers:['0.5','0,5','0.5 а','0,5а'],hint:'Ток равен напряжению, делённому на сопротивление.',solutionSteps:['I = U/R.','I = 12/24 = 0,5 А.'],explanation:'Сила тока составляет 0,5 А.'),
      SchoolExercise(id:'g8-ohm-3',kind:SchoolExerciseKind.reverseProblem,title:'Как изменится ток?',prompt:'Сопротивление не меняется. Напряжение увеличили в 2 раза. Во сколько раз увеличится ток?',difficulty:'Повышенный',acceptedAnswers:['2','в 2 раза','в2раза'],hint:'I = U/R: сопротивление остаётся постоянным.',solutionSteps:['По закону Ома I пропорционален U при постоянном R.','Если U выросло в 2 раза, I также вырастет в 2 раза.'],explanation:'Ток увеличится в 2 раза.'),
    ],
    '9|Алгебра|Квадратные уравнения': [
      SchoolExercise(id:'g9-quad-1',kind:SchoolExerciseKind.calculation,title:'Найди дискриминант',prompt:'Вычисли дискриминант уравнения x² − 4x + 1 = 0.',difficulty:'Базовый',acceptedAnswers:['12'],hint:'D = b² − 4ac.',solutionSteps:['a = 1, b = −4, c = 1.','D = (−4)² − 4 × 1 × 1.','D = 16 − 4 = 12.'],explanation:'Дискриминант равен 12.'),
      SchoolExercise(id:'g9-quad-2',kind:SchoolExerciseKind.wordProblem,title:'Площадь прямоугольника',prompt:'Ширина прямоугольника на 2 см меньше длины. Площадь 24 см². Найди длину.',difficulty:'Средний',acceptedAnswers:['6','6 см','6см'],hint:'Пусть длина x, тогда ширина x − 2; x(x − 2) = 24.',solutionSteps:['x² − 2x − 24 = 0.','(x − 6)(x + 4) = 0.','x = 6 или x = −4.','Длина положительна, поэтому x = 6 см.'],explanation:'Длина равна 6 см, ширина — 4 см.'),
      SchoolExercise(id:'g9-quad-3',kind:SchoolExerciseKind.reverseProblem,title:'Теорема Виета',prompt:'Один корень уравнения x² − 9x + 20 = 0 равен 4. Найди второй корень.',difficulty:'Повышенный',acceptedAnswers:['5','пять'],hint:'Сумма корней равна 9.',solutionSteps:['x₁ + x₂ = 9.','4 + x₂ = 9.','x₂ = 5.'],explanation:'Второй корень равен 5.'),
    ],
    '10|Алгебра и начала математического анализа|Производная и её геометрический смысл': [
      SchoolExercise(id:'g10-der-1',kind:SchoolExerciseKind.calculation,title:'Производная многочлена',prompt:'Найди f′(x), если f(x) = 3x² + 2x − 7. Введи выражение без пробелов.',difficulty:'Базовый',acceptedAnswers:['6x+2','2+6x'],hint:'Производная x² равна 2x, производная x равна 1.',solutionSteps:['(3x²)′ = 6x.','(2x)′ = 2.','(−7)′ = 0.','f′(x) = 6x + 2.'],explanation:'Производная суммы равна сумме производных.'),
      SchoolExercise(id:'g10-der-2',kind:SchoolExerciseKind.wordProblem,title:'Мгновенная скорость',prompt:'Координата тела s(t) = t² + 3t. Найди скорость при t = 2.',difficulty:'Средний',acceptedAnswers:['7','7 м/с','7м/с'],hint:'Скорость — производная координаты: v(t) = s′(t).',solutionSteps:['s′(t) = 2t + 3.','v(2) = 2 × 2 + 3 = 7.'],explanation:'Мгновенная скорость при t = 2 равна 7 единицам длины в секунду.'),
      SchoolExercise(id:'g10-der-3',kind:SchoolExerciseKind.reverseProblem,title:'Подстановка в производную',prompt:'Для f(x) = x² найди f′(3).',difficulty:'Повышенный',acceptedAnswers:['6','шесть'],hint:'Сначала найди общую производную, затем подставь 3.',solutionSteps:['f′(x) = 2x.','f′(3) = 2 × 3 = 6.'],explanation:'Значение производной равно 6, касательная имеет такой угловой коэффициент.'),
    ],
    '11|Алгебра и начала математического анализа|Первообразная и интеграл': [
      SchoolExercise(id:'g11-int-1',kind:SchoolExerciseKind.calculation,title:'Найди первообразную',prompt:'Найди одну первообразную для f(x) = 4x³. Введи выражение без пробелов.',difficulty:'Базовый',acceptedAnswers:['x^4','x⁴','x4'],hint:'При интегрировании степень увеличивается на 1, затем делим на новую степень.',solutionSteps:['Увеличиваем степень 3 до 4.','Делим коэффициент 4 на 4.','F(x) = x⁴ + C.'],explanation:'Любая функция x⁴ + C является первообразной 4x³.'),
      SchoolExercise(id:'g11-int-2',kind:SchoolExerciseKind.wordProblem,title:'Площадь под графиком',prompt:'Вычисли площадь под графиком y = 2x на отрезке от 0 до 3.',difficulty:'Средний',acceptedAnswers:['9','9 кв. ед.','9кв.ед.'],hint:'Площадь здесь равна определённому интегралу от 0 до 3 функции 2x.',solutionSteps:['Первообразная: F(x) = x².','F(3) − F(0) = 9 − 0.','Площадь равна 9.'],explanation:'Определённый интеграл равен 9 квадратным единицам.'),
      SchoolExercise(id:'g11-int-3',kind:SchoolExerciseKind.reverseProblem,title:'Восстанови предел',prompt:'Интеграл от 0 до b функции 2x равен 16. Найди положительное b.',difficulty:'Повышенный',acceptedAnswers:['4','четыре'],hint:'Первообразная — x², поэтому b² = 16.',solutionSteps:['Интеграл от 0 до b равен b² − 0.','b² = 16.','Положительное решение: b = 4.'],explanation:'Положительный верхний предел равен 4.'),
    ],
  };
}
