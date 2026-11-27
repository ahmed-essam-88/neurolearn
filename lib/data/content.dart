import '../models.dart';

const subjects = {
  'math': ['Mathematics', 'الرياضيات'],
  'science': ['Science', 'العلوم'],
  'cs': ['Programming', 'البرمجة'],
};

const topics = <Topic>[
  Topic(
      'math_frac',
      'math',
      'Fractions',
      'الكسور',
      [],
      'A fraction a/b has a numerator (a) and a denominator (b). To add or subtract, first give both fractions the same denominator. To multiply, multiply tops and bottoms. To divide, flip the second fraction and multiply. Always simplify at the end by dividing top and bottom by their greatest common factor.\n\nExample: 1/2 + 1/4 = 2/4 + 1/4 = 3/4.',
      'الكسر a/b له بسط (a) ومقام (b). عند الجمع أو الطرح وحّد المقامين أولاً. في الضرب اضرب البسطين والمقامين. في القسمة اقلب الكسر الثاني واضرب. اختصر الناتج دائماً بالقسمة على القاسم المشترك الأكبر.\n\nمثال: 1/2 + 1/4 = 2/4 + 1/4 = 3/4.',
      [
        ['How do you add fractions?', 'Use a common denominator, then add the numerators.'],
        ['How do you divide by a fraction?', 'Multiply by its reciprocal (flip it).'],
      ]),
  Topic(
      'math_pct',
      'math',
      'Percentages',
      'النسب المئوية',
      ['math_frac'],
      'Percent means "out of 100". To find p% of N, compute N × p / 100. A discount of p% means you pay (100 − p)% of the price. Percentage change = (new − old) / old × 100.\n\nExample: 15% of 200 = 200 × 15 / 100 = 30.',
      'النسبة المئوية تعني "من كل 100". لإيجاد p% من العدد N احسب N × p / 100. الخصم p% يعني أنك تدفع (100 − p)% من السعر. نسبة التغير = (الجديد − القديم) ÷ القديم × 100.\n\nمثال: 15% من 200 = 200 × 15 ÷ 100 = 30.',
      [
        ['Percentage change formula?', '(new − old) / old × 100'],
        ['What does 25% equal as a fraction?', '1/4'],
      ]),
  Topic(
      'math_lin',
      'math',
      'Linear equations',
      'المعادلات الخطية',
      ['math_frac'],
      'To solve an equation, do the same operation to both sides until the unknown is alone. Undo addition or subtraction first, then undo multiplication or division. Check the answer by substituting it back.\n\nExample: 2x + 5 = 17 → 2x = 12 → x = 6.',
      'لحل المعادلة نجري العملية نفسها على الطرفين حتى يبقى المجهول وحده. نلغي الجمع والطرح أولاً ثم الضرب والقسمة. تحقق من الحل بالتعويض.\n\nمثال: 2x + 5 = 17 ← 2x = 12 ← x = 6.',
      [
        ['First step for 2x + 5 = 17?', 'Subtract 5 from both sides.'],
        ['How to check a solution?', 'Substitute it back into the equation.'],
      ]),
  Topic(
      'math_geo',
      'math',
      'Area and perimeter',
      'المساحة والمحيط',
      [],
      'Perimeter is the distance around a shape; area is the space inside it. Rectangle: perimeter = 2(l + w), area = l × w. Triangle: area = ½ × base × height. Circle: circumference = 2πr, area = πr².',
      'المحيط هو طول الحدود الخارجية للشكل، والمساحة هي المنطقة داخله. المستطيل: المحيط = 2(ل + ع)، المساحة = ل × ع. المثلث: المساحة = ½ × القاعدة × الارتفاع. الدائرة: المحيط = 2πنق، المساحة = πنق².',
      [
        ['Area of a triangle?', '½ × base × height'],
        ['Circumference of a circle?', '2πr'],
      ]),
  Topic(
      'sci_force',
      'science',
      'Forces and motion',
      'القوى والحركة',
      [],
      'A force is a push or a pull, measured in newtons (N). Newton\'s first law: an object keeps its state of motion unless a net force acts on it. Newton\'s second law: F = m × a. Speed = distance ÷ time.',
      'القوة دفع أو سحب وتقاس بالنيوتن (N). قانون نيوتن الأول: يبقى الجسم على حالته الحركية ما لم تؤثر عليه قوة محصلة. القانون الثاني: ق = ك × ع. السرعة = المسافة ÷ الزمن.',
      [
        ['Newton\'s second law?', 'F = m × a'],
        ['SI unit of force?', 'Newton (N)'],
      ]),
  Topic(
      'sci_cell',
      'science',
      'Cells',
      'الخلية',
      [],
      'The cell is the basic unit of life. The nucleus holds DNA and controls the cell. Mitochondria release energy. The cell membrane controls what enters and leaves. Plant cells also have a cell wall and chloroplasts, where photosynthesis happens.',
      'الخلية هي وحدة بناء الكائن الحي. النواة تحمل المادة الوراثية وتتحكم في الخلية. الميتوكوندريا تنتج الطاقة. الغشاء الخلوي ينظم دخول المواد وخروجها. الخلية النباتية لها أيضاً جدار خلوي وبلاستيدات خضراء يحدث فيها البناء الضوئي.',
      [
        ['Powerhouse of the cell?', 'Mitochondria'],
        ['Where does photosynthesis happen?', 'Chloroplasts'],
      ]),
  Topic(
      'sci_matter',
      'science',
      'States of matter',
      'حالات المادة',
      [],
      'Solids keep their shape and volume. Liquids keep their volume but take the shape of the container. Gases fill any container. Melting: solid to liquid. Freezing: liquid to solid. Evaporation: liquid to gas. Condensation: gas to liquid. Sublimation: solid straight to gas.',
      'الصلب له شكل وحجم ثابتان. السائل له حجم ثابت ويأخذ شكل الإناء. الغاز يملأ أي إناء. الانصهار: صلب إلى سائل. التجمد: سائل إلى صلب. التبخر: سائل إلى غاز. التكاثف: غاز إلى سائل. التسامي: صلب إلى غاز مباشرة.',
      [
        ['Gas to liquid is called?', 'Condensation'],
        ['Water boils at what temperature (sea level)?', '100 °C'],
      ]),
  Topic(
      'cs_var',
      'cs',
      'Variables and data types',
      'المتغيرات وأنواع البيانات',
      [],
      'A variable is a named place that stores a value, for example x = 5. Common types: int (whole numbers), float (decimals), str (text in quotes), bool (True or False). A variable\'s value can change: x = x + 2 reads the old x, adds 2 and stores the result.',
      'المتغير اسم يخزن قيمة مثل x = 5. الأنواع الشائعة: int (أعداد صحيحة)، float (أعداد عشرية)، str (نص بين علامتي اقتباس)، bool (صح أو خطأ). يمكن تغيير قيمة المتغير: x = x + 2 تقرأ القيمة القديمة وتضيف 2 وتخزن الناتج.',
      [
        ['What is a variable?', 'A named place that stores a value.'],
        ['Type of 3.14?', 'float'],
      ]),
  Topic(
      'cs_cond',
      'cs',
      'Conditions',
      'الجمل الشرطية',
      ['cs_var'],
      'An if statement runs code only when its condition is True. else runs when the condition is False. Compare with ==, !=, <, >, <=, >=. Combine conditions with and, or, not. The % operator gives a remainder: 17 % 5 = 2.',
      'جملة if تنفذ الكود فقط عندما يكون الشرط صحيحاً (True). وتنفذ else عندما يكون خطأ. نقارن بـ ==، !=، <، >، <=، >=. ونجمع الشروط بـ and و or و not. العامل % يعطي باقي القسمة: 17 % 5 = 2.',
      [
        ['Which operator tests equality?', '=='],
        ['What does 17 % 5 give?', '2'],
      ]),
  Topic(
      'cs_loop',
      'cs',
      'Loops',
      'الحلقات التكرارية',
      ['cs_cond'],
      'A loop repeats code. for i in range(3) runs 3 times with i = 0, 1, 2. range(1, 5) gives 1, 2, 3, 4 (the end is not included). A while loop repeats as long as its condition is True, so something inside must eventually make it False.',
      'الحلقة تكرر الكود. for i in range(3) تعمل 3 مرات وقيمة i هي 0 و1 و2. range(1, 5) تعطي 1 و2 و3 و4 (النهاية غير مشمولة). حلقة while تتكرر ما دام الشرط صحيحاً لذلك يجب أن يتغير شيء داخلها ليصبح الشرط خطأ.',
      [
        ['What does range(1, 5) produce?', '1, 2, 3, 4'],
        ['How to avoid an infinite while loop?', 'Make sure the condition eventually becomes False.'],
      ]),
  Topic(
      'math_ratio',
      'math',
      'Ratios and proportions',
      'النسبة والتناسب',
      ['math_frac'],
      'A ratio compares two quantities, for example 2:3. Two ratios are equal (a proportion) when their fractions are equal: a/b = c/d. To scale a ratio, multiply or divide both parts by the same number. To share an amount in ratio a:b, split it into a + b equal parts.\n\nExample: share 20 in the ratio 1:3. Parts = 4, one part = 5, so the shares are 5 and 15.',
      'النسبة تقارن كميتين مثل 2:3. تتناسب نسبتان إذا تساوى الكسران: أ/ب = جـ/د. لتكبير نسبة أو تصغيرها اضرب أو اقسم الحدين في العدد نفسه. لتقسيم كمية بنسبة أ:ب قسّمها إلى (أ + ب) جزءاً متساوياً.\n\nمثال: قسّم 20 بنسبة 1:3. عدد الأجزاء 4، الجزء 5، فالنصيبان 5 و15.',
      [
        ['How do you share an amount in the ratio a:b?', 'Split it into a + b equal parts.'],
        ['When are two ratios in proportion?', 'When their fractions are equal.'],
      ]),
  Topic(
      'sci_energy',
      'science',
      'Energy',
      'الطاقة',
      ['sci_force'],
      'Energy is the ability to do work, measured in joules (J). Kinetic energy is energy of motion: KE = ½ m v². Gravitational potential energy is stored by height: PE = m g h (g about 10 m/s²). Energy is never created or destroyed, it changes form (conservation of energy).',
      'الطاقة هي القدرة على بذل شغل وتقاس بالجول (J). طاقة الحركة = ½ ك ع². طاقة الوضع = ك × ج × ع (ج حوالي 10 م/ث²). الطاقة لا تفنى ولا تستحدث لكنها تتحول من شكل لآخر (قانون حفظ الطاقة).',
      [
        ['Unit of energy?', 'Joule (J)'],
        ['Kinetic energy formula?', 'KE = ½ m v²'],
      ]),
  Topic(
      'cs_list',
      'cs',
      'Lists',
      'القوائم',
      ['cs_var'],
      'A list stores several values in order: nums = [4, 8, 15]. Positions (indexes) start at 0, so nums[0] is 4. len(nums) gives the length. nums.append(16) adds to the end. A negative index counts from the end: nums[-1] is the last item.',
      'القائمة تخزن عدة قيم بترتيب: nums = [4, 8, 15]. الفهرس يبدأ من 0 لذلك nums[0] تساوي 4. len(nums) تعطي الطول. nums.append(16) تضيف في النهاية. الفهرس السالب يعد من النهاية: nums[-1] هو آخر عنصر.',
      [
        ['What is the first index of a list?', '0'],
        ['What does len(x) return?', 'The number of items.'],
      ]),
  Topic(
      'cs_func',
      'cs',
      'Functions',
      'الدوال',
      ['cs_loop'],
      'A function is a named block of code you can reuse. Define it with def, give it parameters, and send a value back with return: def add(a, b): return a + b. Calling add(2, 3) gives 5. Variables made inside a function are local to it.',
      'الدالة كتلة كود لها اسم يمكن إعادة استخدامها. نعرّفها بـ def ونعطيها مدخلات (parameters) ونعيد قيمة بـ return: def add(a, b): return a + b. استدعاء add(2, 3) يعطي 5. المتغيرات داخل الدالة محلية لها.',
      [
        ['Which keyword defines a function in Python?', 'def'],
        ['What does return do?', 'Sends a value back to the caller.'],
      ]),
];

const _t = ['True', 'False'];

const baseQuestions = <Question>[
  // Fractions
  Question('mf1', 'math_frac', 1, 'What is 1/2 + 1/4?', ['3/4', '2/6', '1/6', '2/4'], '3/4', 'Common denominator 4: 2/4 + 1/4 = 3/4.'),
  Question('mf2', 'math_frac', 1, 'Which fraction equals 2/4?', ['1/2', '1/3', '2/3', '3/4'], '1/2', 'Divide top and bottom by 2.'),
  Question('mf3', 'math_frac', 1, 'True or false: 3/5 is greater than 2/3.', _t, 'False', '3/5 = 9/15 and 2/3 = 10/15, so 3/5 is smaller.'),
  Question('mf4', 'math_frac', 2, 'What is 2/3 × 3/5?', ['2/5', '5/8', '6/8', '1/5'], '2/5', '(2×3)/(3×5) = 6/15 = 2/5.'),
  Question('mf5', 'math_frac', 2, 'Simplify 12/18 to its simplest form.', ['2/3', '3/4', '4/6', '6/9'], '2/3', 'The greatest common factor of 12 and 18 is 6: 12÷6 = 2, 18÷6 = 3.'),
  Question('mf6', 'math_frac', 3, 'What is 3/4 ÷ 3/8?', ['2', '1/2', '9/32', '4'], '2', '3/4 × 8/3 = 24/12 = 2.'),
  // Percentages
  Question('mp1', 'math_pct', 1, 'What is 50% of 80?', ['40', '50', '30', '45'], '40', '80 × 50 / 100 = 40.'),
  Question('mp2', 'math_pct', 1, 'What is 10% of 250?', ['25', '2.5', '10', '50'], '25', '250 ÷ 10 = 25.'),
  Question('mp3', 'math_pct', 2, 'A 200-pound shirt gets a 15% discount. What is the sale price?', ['170', '185', '30', '215'], '170', '15% of 200 = 30, so 200 − 30 = 170.'),
  Question('mp4', 'math_pct', 2, 'What percent of 72 is 18?', ['25%', '20%', '40%', '18%'], '25%', '18 / 72 = 1/4 = 25%.'),
  Question('mp5', 'math_pct', 3, 'A price rises from 80 to 100. What is the percentage increase?', ['25%', '20%', '80%', '125%'], '25%', 'Change 20 divided by the old value 80 = 0.25 = 25%.'),
  Question('mp6', 'math_pct', 3, 'True or false: a 20% increase followed by a 20% decrease returns to the original value.', _t, 'False', '1.2 × 0.8 = 0.96, which is 4% below the original.'),
  // Linear equations
  Question('ml1', 'math_lin', 1, 'Solve: x + 7 = 12', ['5', '19', '7', '4'], '5', 'Subtract 7 from both sides.'),
  Question('ml2', 'math_lin', 1, 'Solve: 3x = 18', ['6', '15', '54', '21'], '6', 'Divide both sides by 3.'),
  Question('ml3', 'math_lin', 2, 'Solve: 2x + 5 = 17', ['6', '11', '5', '7'], '6', '2x = 12, so x = 6.'),
  Question('ml4', 'math_lin', 2, 'Solve: 5x − 4 = 21', ['5', '3.4', '4', '25'], '5', '5x = 25, so x = 5.'),
  Question('ml5', 'math_lin', 3, 'Solve: 3(x − 2) = 2x + 4', ['10', '2', '6', '-2'], '10', '3x − 6 = 2x + 4, so x = 10.'),
  Question('ml6', 'math_lin', 3, 'Solve: 4x + 3 = 2x − 9', ['-6', '6', '-3', '3'], '-6', '2x = −12, so x = −6.'),
  // Geometry
  Question('mg1', 'math_geo', 1, 'What is the perimeter of a rectangle 8 by 3?', ['22', '24', '11', '16'], '22', '2 × (8 + 3) = 22.'),
  Question('mg2', 'math_geo', 1, 'What is the area of a rectangle 8 by 3?', ['24', '22', '11', '48'], '24', '8 × 3 = 24.'),
  Question('mg3', 'math_geo', 2, 'What is the area of a triangle with base 10 and height 6?', ['30', '60', '16', '32'], '30', '½ × 10 × 6 = 30.'),
  Question('mg4', 'math_geo', 2, 'A square has perimeter 20. What is its area?', ['25', '20', '100', '16'], '25', 'Side = 5, area = 5 × 5 = 25.'),
  Question('mg5', 'math_geo', 3, 'A circle has radius 7. Using π ≈ 22/7, what is its circumference?', ['44', '154', '22', '49'], '44', '2 × 22/7 × 7 = 44.'),
  Question('mg6', 'math_geo', 3, 'A rectangle has area 48 and width 6. What is its perimeter?', ['28', '14', '54', '24'], '28', 'Length = 48/6 = 8, perimeter = 2 × (8 + 6) = 28.'),
  // Forces
  Question('sf1', 'sci_force', 1, 'What is the SI unit of force?', ['Newton', 'Joule', 'Watt', 'Pascal'], 'Newton', 'Force is measured in newtons (N).'),
  Question('sf2', 'sci_force', 1, 'Which law says an object stays at rest unless a net force acts on it?', ['Newton\'s first law', 'Newton\'s second law', 'Newton\'s third law', 'Law of gravitation'], 'Newton\'s first law', 'This is the law of inertia.'),
  Question('sf3', 'sci_force', 2, 'A 5 kg mass accelerates at 3 m/s². What is the net force?', ['15 N', '8 N', '1.7 N', '0.6 N'], '15 N', 'F = m × a = 5 × 3 = 15 N.'),
  Question('sf4', 'sci_force', 2, 'A car travels 150 km in 2 hours. What is its average speed?', ['75 km/h', '300 km/h', '152 km/h', '50 km/h'], '75 km/h', '150 ÷ 2 = 75.'),
  Question('sf5', 'sci_force', 3, 'A 20 N net force acts on a 4 kg mass starting at rest. What is its acceleration?', ['5 m/s²', '80 m/s²', '0.2 m/s²', '24 m/s²'], '5 m/s²', 'a = F / m = 20 / 4 = 5.'),
  Question('sf6', 'sci_force', 3, 'True or false: in a vacuum, heavier objects always fall faster than lighter ones.', _t, 'False', 'Without air resistance all objects fall with the same acceleration.'),
  // Cells
  Question('sc1', 'sci_cell', 1, 'Which organelle holds the cell\'s DNA?', ['Nucleus', 'Ribosome', 'Vacuole', 'Cell wall'], 'Nucleus', 'The nucleus holds DNA and controls the cell.'),
  Question('sc2', 'sci_cell', 1, 'Which organelle is called the powerhouse of the cell?', ['Mitochondria', 'Nucleus', 'Chloroplast', 'Membrane'], 'Mitochondria', 'Mitochondria release energy from food.'),
  Question('sc3', 'sci_cell', 2, 'Which structure is found in plant cells but not animal cells?', ['Cell wall', 'Nucleus', 'Mitochondria', 'Cell membrane'], 'Cell wall', 'Plant cells have a rigid cell wall.'),
  Question('sc4', 'sci_cell', 2, 'Where does photosynthesis happen?', ['Chloroplasts', 'Mitochondria', 'Nucleus', 'Ribosomes'], 'Chloroplasts', 'Chloroplasts contain chlorophyll.'),
  Question('sc5', 'sci_cell', 3, 'Which part controls what enters and leaves the cell?', ['Cell membrane', 'Nucleus', 'Cytoplasm', 'Chloroplast'], 'Cell membrane', 'The membrane is selectively permeable.'),
  Question('sc6', 'sci_cell', 3, 'True or false: bacterial cells have a nucleus.', _t, 'False', 'Bacteria are prokaryotes: their DNA is not inside a nucleus.'),
  // Matter
  Question('ss1', 'sci_matter', 1, 'Which state of matter has a definite volume but no definite shape?', ['Liquid', 'Solid', 'Gas', 'Plasma'], 'Liquid', 'A liquid takes the shape of its container.'),
  Question('ss2', 'sci_matter', 1, 'What is the change from solid to liquid called?', ['Melting', 'Freezing', 'Evaporation', 'Condensation'], 'Melting', 'Heating a solid past its melting point melts it.'),
  Question('ss3', 'sci_matter', 2, 'At sea level, at what temperature does pure water boil?', ['100 °C', '0 °C', '50 °C', '212 °C'], '100 °C', 'Water boils at 100 °C (212 °F).'),
  Question('ss4', 'sci_matter', 2, 'What is the change from gas to liquid called?', ['Condensation', 'Evaporation', 'Sublimation', 'Melting'], 'Condensation', 'Cooling a gas makes it condense.'),
  Question('ss5', 'sci_matter', 3, 'Why does a gas expand to fill its container?', ['Its particles are far apart and move freely', 'Its particles are fixed in place', 'Its particles are heavier', 'Its particles attract strongly'], 'Its particles are far apart and move freely', 'Weak forces between particles let gas spread.'),
  Question('ss6', 'sci_matter', 3, 'True or false: sublimation is a change from solid directly to gas.', _t, 'True', 'For example dry ice turns directly into carbon dioxide gas.'),
  // Variables
  Question('cv1', 'cs_var', 1, 'What does a variable do in a program?', ['Stores a value', 'Draws a shape', 'Deletes a file', 'Runs a loop'], 'Stores a value', 'A variable is a named place holding a value.'),
  Question('cv2', 'cs_var', 1, 'What is the data type of 3.14?', ['float', 'int', 'str', 'bool'], 'float', 'Numbers with a decimal part are floats.'),
  Question('cv3', 'cs_var', 2, 'x = 5, then x = x + 2, then print(x). What is printed?', ['7', '5', '2', 'x + 2'], '7', 'x becomes 5 + 2 = 7.'),
  Question('cv4', 'cs_var', 2, 'Which of these is a string in Python?', ['"hello"', '42', '3.5', 'True'], '"hello"', 'Text in quotes is a string.'),
  Question('cv5', 'cs_var', 3, 'In Python 3, what does print(7 / 2) show?', ['3.5', '3', '4', '3.0'], '3.5', 'The / operator always gives a float result.'),
  Question('cv6', 'cs_var', 3, 'True or false: the value of a variable can never change after it is set.', _t, 'False', 'Variables can be reassigned.'),
  // Conditions
  Question('cc1', 'cs_cond', 1, 'Which keyword starts a condition in Python?', ['if', 'for', 'def', 'while'], 'if', 'if runs code when a condition is True.'),
  Question('cc2', 'cs_cond', 1, 'True or false: the else block runs when the if condition is True.', _t, 'False', 'else runs when the condition is False.'),
  Question('cc3', 'cs_cond', 2, 'Which operator tests whether two values are equal?', ['==', '=', '!=', '=>'], '==', '= assigns, == compares.'),
  Question('cc4', 'cs_cond', 2, 'x = 10. if x > 5 and x < 8: print("A") else: print("B"). What prints?', ['B', 'A', 'AB', 'Nothing'], 'B', 'x < 8 is False, so "and" is False and else runs.'),
  Question('cc5', 'cs_cond', 3, 'What does 17 % 5 equal?', ['2', '3', '3.4', '12'], '2', '17 = 3 × 5 + 2, so the remainder is 2.'),
  Question('cc6', 'cs_cond', 3, 'What does not (3 > 2) evaluate to?', ['False', 'True', '3', 'Error'], 'False', '3 > 2 is True, and not True is False.'),
  // Loops
  Question('cl1', 'cs_loop', 1, 'What does for i in range(3): print(i) print?', ['0 1 2', '1 2 3', '0 1 2 3', '3'], '0 1 2', 'range(3) gives 0, 1, 2.'),
  Question('cl2', 'cs_loop', 1, 'What is the main purpose of a loop?', ['Repeat code', 'Store text', 'Name a file', 'Compare types'], 'Repeat code', 'Loops repeat a block of code.'),
  Question('cl3', 'cs_loop', 2, 'How many times does for i in range(1, 5) run?', ['4', '5', '1', '3'], '4', 'It runs for 1, 2, 3, 4. The end value is not included.'),
  Question('cl4', 'cs_loop', 2, 'total = 0; for i in range(1, 4): total += i. What is total?', ['6', '10', '3', '4'], '6', '1 + 2 + 3 = 6.'),
  Question('cl5', 'cs_loop', 3, 'i = 0; while i < 3: i += 1. What is i after the loop?', ['3', '2', '0', 'Infinite loop'], '3', 'The loop stops as soon as i reaches 3.'),
  Question('cl6', 'cs_loop', 3, 'What prevents an infinite while loop?', ['The condition eventually becomes False', 'Using a bigger number', 'Adding a comment', 'Using a string'], 'The condition eventually becomes False', 'Something in the loop must change the condition.'),
  // Ratios
  Question('mr1', 'math_ratio', 1, 'Simplify the ratio 6:9.', ['2:3', '3:2', '1:3', '6:3'], '2:3', 'Divide both parts by 3.'),
  Question('mr2', 'math_ratio', 1, 'True or false: 2:5 and 4:10 are in proportion.', _t, 'True', '4:10 simplifies to 2:5.'),
  Question('mr3', 'math_ratio', 2, 'Share 40 in the ratio 3:5. What is the larger share?', ['25', '15', '24', '20'], '25', '8 parts, one part = 5, so 5 × 5 = 25.'),
  Question('mr4', 'math_ratio', 2, 'If 3 pens cost 12, how much do 7 pens cost at the same price?', ['28', '21', '36', '84'], '28', 'One pen costs 4, so 7 pens cost 28.'),
  Question('mr5', 'math_ratio', 3, 'A map scale is 1:50000. Two towns are 4 cm apart on the map. What is the real distance?', ['2 km', '20 km', '200 m', '0.2 km'], '2 km', '4 × 50000 = 200000 cm = 2000 m = 2 km.'),
  Question('mr6', 'math_ratio', 3, 'Paint is mixed red:white = 2:7. How much white is needed for 10 litres of red?', ['35 litres', '14 litres', '70 litres', '5 litres'], '35 litres', '10 is 5 times 2, so white = 5 × 7 = 35.'),
  // Energy
  Question('se1', 'sci_energy', 1, 'What is the unit of energy?', ['Joule', 'Newton', 'Watt', 'Volt'], 'Joule', 'Energy is measured in joules.'),
  Question('se2', 'sci_energy', 1, 'True or false: energy can be created from nothing.', _t, 'False', 'Energy is conserved: it only changes form.'),
  Question('se3', 'sci_energy', 2, 'A 2 kg object moves at 3 m/s. What is its kinetic energy?', ['9 J', '6 J', '18 J', '4.5 J'], '9 J', '½ × 2 × 3² = 9.'),
  Question('se4', 'sci_energy', 2, 'A 5 kg object is lifted 2 m (g = 10 m/s²). What potential energy does it gain?', ['100 J', '10 J', '50 J', '7 J'], '100 J', 'PE = m g h = 5 × 10 × 2 = 100.'),
  Question('se5', 'sci_energy', 3, 'A ball falls and loses 40 J of potential energy. Ignoring air resistance, how much kinetic energy does it gain?', ['40 J', '0 J', '80 J', '20 J'], '40 J', 'Energy is conserved: lost potential becomes kinetic.'),
  Question('se6', 'sci_energy', 3, 'If the speed of an object doubles, its kinetic energy becomes...', ['4 times larger', '2 times larger', 'the same', '8 times larger'], '4 times larger', 'KE depends on v squared, and 2² = 4.'),
  // Lists
  Question('cn1', 'cs_list', 1, 'nums = [4, 8, 15]. What is nums[0]?', ['4', '8', '15', '0'], '4', 'Indexes start at 0.'),
  Question('cn2', 'cs_list', 1, 'What does len([5, 6, 7, 8]) return?', ['4', '3', '8', '26'], '4', 'It counts the items.'),
  Question('cn3', 'cs_list', 2, 'nums = [4, 8, 15]. What is nums[-1]?', ['15', '4', '8', 'Error'], '15', 'A negative index counts from the end.'),
  Question('cn4', 'cs_list', 2, 'x = [1, 2]; x.append(3). What is x now?', ['[1, 2, 3]', '[3, 1, 2]', '[1, 2]', '[4]'], '[1, 2, 3]', 'append adds to the end.'),
  Question('cn5', 'cs_list', 3, 'a = [2, 4, 6]; total = 0; for n in a: total += n. What is total?', ['12', '6', '24', '9'], '12', '2 + 4 + 6 = 12.'),
  Question('cn6', 'cs_list', 3, 'a = [1, 2, 3]. What does a[3] do?', ['Raises an IndexError', 'Returns 3', 'Returns 0', 'Returns None'], 'Raises an IndexError', 'Valid indexes are 0, 1, 2.'),
  // Functions
  Question('cf1', 'cs_func', 1, 'Which keyword defines a function in Python?', ['def', 'func', 'return', 'class'], 'def', 'Functions start with def.'),
  Question('cf2', 'cs_func', 1, 'What does return do?', ['Sends a value back to the caller', 'Repeats the code', 'Deletes the function', 'Prints text'], 'Sends a value back to the caller', 'return ends the function and gives back a value.'),
  Question('cf3', 'cs_func', 2, 'def add(a, b): return a + b. What is add(2, 3)?', ['5', '23', '6', 'None'], '5', '2 + 3 = 5.'),
  Question('cf4', 'cs_func', 2, 'def f(x): return x * 2. What is f(f(3))?', ['12', '6', '9', '36'], '12', 'f(3) = 6 and f(6) = 12.'),
  Question('cf5', 'cs_func', 3, 'def f(): x = 5; f(); then print(x) at top level (x not defined elsewhere). What happens?', ['NameError', 'Prints 5', 'Prints None', 'Prints 0'], 'NameError', 'x is local to the function.'),
  Question('cf6', 'cs_func', 3, 'A function has no return statement. What does it return?', ['None', '0', 'An empty string', 'An error'], 'None', 'Python returns None by default.'),
];

Topic topicById(String id) => topics.firstWhere((t) => t.id == id);
