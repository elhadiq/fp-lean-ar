module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"


#doc (Manual) "{term \"function\"}[الدوال] و{term \"definition\"}[التعريفات]" =>
%%%
tag := "functions-and-definitions"
file := "functions-and-definitions"
%%%

:::paragraph
في Lean، تُقدَّم {term "definition"}[التعريفات] باستعمال {term "keyword"}[الكلمة المفتاحية] {kw}`def`.
فمثلًا، لتعريف الاسم {anchorTerm helloNameVal}`hello` ليشير إلى {term "string"}[السلسلة النصية] {anchorTerm helloNameVal}`"Hello"`، اكتب:

```anchor hello
def hello := "Hello"
```

في Lean، تُعرَّف الأسماء الجديدة باستعمال {term "operator"}[مؤثّر] «النقطتين-يساوي» {anchorTerm hello}`:=` لا باستعمال {anchorTerm helloNameVal}`=`.
ذلك لأن {anchorTerm helloNameVal}`=` يُستعمل لوصف {term "equality"}[المساواة] بين {term "expression"}[تعابير] موجودة، واستعمال {term "operator"}[مؤثّرين] مختلفين يساعد على تجنّب الالتباس.
:::

:::paragraph
في {term "definition"}[تعريف] {anchorTerm helloNameVal}`hello`، {term "expression"}[التعبير] {anchorTerm helloNameVal}`"Hello"` بسيط بما يكفي ليتمكّن Lean من تحديد {term "type"}[نوع] {term "definition"}[التعريف] تلقائيًا.
غير أن معظم {term "definition"}[التعريفات] ليست بهذه البساطة، ولذلك يلزم عادةً إضافة {term "type"}[نوع].
ويكون ذلك بوضع {term "colon"}[نقطتين] بعد الاسم المراد تعريفه:

```anchor lean
def lean : String := "Lean"
```

:::

:::paragraph
والآن بعد أن عُرِّفت الأسماء، يمكن استعمالها، فإن

```anchor helloLean
#eval String.append hello (String.append " " lean)
```

يُخرج

```anchorInfo helloLean
"Hello Lean"
```

في Lean، لا يجوز استعمال الأسماء المعرَّفة إلا بعد {term "definition"}[تعريفاتها].
:::

في لغات كثيرة، تستعمل {term "definition"}[تعريفات] {term "function"}[الدوال] {term "syntax"}[صياغة نحوية] مختلفة عن {term "definition"}[تعريفات] {term "value"}[القيم] الأخرى.
فمثلًا، تبدأ {term "definition"}[تعريفات] {term "function"}[الدوال] في Python {term "keyword"}[بالكلمة المفتاحية] {kw}`def`، بينما تُعرَّف الأشياء الأخرى بعلامة المساواة.
أما في Lean، فتُعرَّف {term "function"}[الدوال] {term "keyword"}[بالكلمة المفتاحية] {kw}`def` نفسها التي تُعرَّف بها {term "value"}[القيم] الأخرى.
ومع ذلك، فإن {term "definition"}[تعريفات] مثل {anchorTerm helloNameVal}`hello` تقدّم أسماءً تشير إلى {term "value"}[قيمها] _مباشرةً_ ، لا إلى {term "function"}[دوال] بلا {term "argument"}[وسائط] تُرجع نتائج متكافئة في كل مرة {term "call"}[تُستدعى] فيها.

# تعريف {term "function"}[الدوال]
%%%
tag := "defining-functions"
file := "defining-functions"
%%%

:::paragraph
هناك طرق متنوّعة لتعريف {term "function"}[الدوال] في Lean. أبسطها أن توضع {term "argument"}[وسائط] {term "function"}[الدالة] قبل {term "type"}[نوع] {term "definition"}[التعريف]، تفصل بينها مسافات. فمثلًا، يمكن كتابة {term "function"}[دالة] تضيف واحدًا إلى {term "argument"}[وسيطها] هكذا:

```anchor add1
def add1 (n : Nat) : Nat := n + 1
```

{term "testing"}[اختبار] هذه {term "function"}[الدالة] باستعمال {kw}`#eval` يعطي {anchorInfo add1_7}`8`، كما هو متوقّع:

```anchor add1_7
#eval add1 7
```

:::

:::paragraph
وكما تُطبَّق {term "function"}[الدوال] على عدّة {term "argument"}[وسائط] بكتابة مسافات بين كل {term "argument"}[وسيط] وآخر، تُعرَّف {term "function"}[الدوال] التي تقبل عدّة {term "argument"}[وسائط] بمسافات بين أسماء {term "argument"}[الوسائط] و{term "type"}[أنواعها]. {term "function"}[فالدالة] {anchorName maximum}`maximum`، التي تساوي نتيجتها أكبر {term "argument"}[وسيطيها]، تأخذ {term "argument"}[وسيطين] من {term "type"}[النوع] {anchorName maximum}`Nat` هما {anchorName Nat}`n` و {anchorName maximum}`k` وتُرجع {anchorName maximum}`Nat`.

```anchor maximum
def maximum (n : Nat) (k : Nat) : Nat :=
  if n < k then
    k
  else n
```

وبالمثل، تصل {term "function"}[الدالة] {anchorName spaceBetween}`spaceBetween` بين {term "string"}[سلسلتين نصيتين] وتضع بينهما مسافة.

```anchor spaceBetween
def spaceBetween (before : String) (after : String) : String :=
  String.append before (String.append " " after)
```

:::

:::paragraph
حين تُعطى {term "function"}[دالة] معرَّفة مثل {anchorName maximum_eval}`maximum` {term "argument"}[وسائطها]، تُحدَّد النتيجة باستبدال {term "value"}[القيم] المعطاة أولًا بأسماء {term "argument"}[الوسائط] في {term "function body"}[المتن]، ثم {term "evaluation"}[تقييم] {term "function body"}[المتن] الناتج. فمثلًا:

```anchorEvalSteps maximum_eval
maximum (5 + 8) (2 * 7)
===>
maximum 13 14
===>
if 13 < 14 then 14 else 13
===>
14
```

:::

{term "expression"}[للتعابير] التي تُقيَّم إلى {term "natural numbers"}[أعداد طبيعية] و{term "integer"}[أعداد صحيحة] و{term "string"}[سلاسل نصية] {term "type"}[أنواع] تدلّ على ذلك ({anchorName Nat}`Nat` و {anchorName Positivity}`Int` و {anchorName Book}`String`، على الترتيب).
وهذا يصدق أيضًا على {term "function"}[الدوال].
{term "function"}[فالدالة] التي تقبل {anchorName Nat}`Nat` وتُرجع {anchorName Bool}`Bool` {term "type"}[نوعها] {anchorTerm evenFancy}`Nat → Bool`، و{term "function"}[الدالة] التي تقبل اثنين من {anchorName Nat}`Nat` وتُرجع {anchorName Nat}`Nat` {term "type"}[نوعها] {anchorTerm currying}`Nat → Nat → Nat`.

وفي حالة خاصة، يُرجع Lean {term "signature"}[توقيع] {term "function"}[الدالة] حين يُستعمل اسمها مباشرةً مع {kw}`#check`.
فإدخال {anchorTerm add1sig}`#check add1` يعطي {anchorInfo add1sig}`add1 (n : Nat) : Nat`.
غير أنه يمكن «خداع» Lean ليعرض {term "type"}[نوع] {term "function"}[الدالة] بكتابة اسمها بين {term "parentheses"}[قوسين]، مما يجعل {term "function"}[الدالة] تُعامَل {term "expression"}[كتعبير] عادي، فيعطي {anchorTerm add1type}`#check (add1)` النتيجة {anchorInfo add1type}`add1 : Nat → Nat` ويعطي {anchorTerm maximumType}`#check (maximum)` النتيجة {anchorInfo maximumType}`maximum : Nat → Nat → Nat`.
ويمكن أيضًا كتابة هذا السهم بسهم بديل من {term "ASCII"}[أسكي] هو {anchorTerm add1typeASCII}`->`، فيمكن كتابة {term "function type"}[أنواع الدوال] السابقة {anchorTerm add1typeASCII}`example : Nat -> Nat := add1` و {anchorTerm maximumTypeASCII}`example : Nat -> Nat -> Nat := maximum`، على الترتيب.

في الواقع، تتوقّع كل {term "function"}[الدوال] {term "argument"}[وسيطًا] واحدًا بالضبط.
{term "function"}[فالدوال] مثل {anchorName maximum3Type}`maximum` التي تبدو كأنها تأخذ أكثر من {term "argument"}[وسيط] هي في الحقيقة {term "function"}[دوال] تأخذ {term "argument"}[وسيطًا] واحدًا ثم تُرجع {term "function"}[دالة] جديدة.
وتأخذ هذه {term "function"}[الدالة] الجديدة {term "argument"}[الوسيط] التالي، وتستمر العملية حتى لا يُنتظَر مزيد من {term "argument"}[الوسائط].
ويمكن رؤية ذلك بإعطاء {term "argument"}[وسيط] واحد {term "function"}[لدالة] متعدّدة {term "argument"}[الوسائط]: يعطي {anchorTerm maximum3Type}`#check maximum 3` النتيجة {anchorInfo maximum3Type}`maximum 3 : Nat → Nat` ويعطي {anchorTerm stringAppendHelloType}`#check spaceBetween "Hello "` النتيجة {anchorInfo stringAppendHelloType}`spaceBetween "Hello " : String → String`.
ويُسمّى استعمال {term "function"}[دالة] تُرجع {term "function"}[دالة] لتنفيذ {term "function"}[الدوال] متعدّدة {term "argument"}[الوسائط] _{term "currying"}[التكرية]_ (currying)، نسبةً إلى عالم الرياضيات Haskell Curry.
وأسهم {term "function"}[الدوال] تتجمّع من اليمين، أي إن {anchorTerm currying}`Nat → Nat → Nat` تُقرأ بالأقواس هكذا {anchorTerm currying}`Nat → (Nat → Nat)`.

## تمارين
%%%
tag := "function-definition-exercises"
file := "function-definition-exercises"
%%%

 * عرّف {term "function"}[الدالة] {anchorName joinStringsWithEx}`joinStringsWith` ذات {term "type"}[النوع] {anchorTerm joinStringsWith}`String → String → String → String` التي تُنشئ {term "string"}[سلسلة نصية] جديدة بوضع {term "argument"}[وسيطها] الأول بين {term "argument"}[وسيطيها] الثاني والثالث. يجب أن تُقيَّم {anchorEvalStep joinStringsWithEx 0}`joinStringsWith ", " "one" "and another"` إلى {anchorEvalStep joinStringsWithEx 1}`"one, and another"`.
 * ما {term "type"}[نوع] {anchorTerm joinStringsWith}`joinStringsWith ": "`؟ تحقّق من إجابتك باستعمال Lean.
 * عرّف {term "function"}[دالة] {anchorName volume}`volume` ذات {term "type"}[النوع] {anchorTerm volume}`Nat → Nat → Nat → Nat` تحسب حجم متوازي مستطيلات بالارتفاع والعرض والعمق المعطاة.

# تعريف {term "type"}[الأنواع]
%%%
tag := "defining-types"
file := "defining-types"
%%%

لمعظم {term "programming language"}[لغات البرمجة] ذات {term "type"}[الأنواع] وسيلة ما لتعريف {term "type alias"}[أسماء بديلة للأنواع]، مثل {c}`typedef` في C.
أما في Lean، {term "type"}[فالأنواع] جزء {term "first-class"}[من الدرجة الأولى] في اللغة، فهي {term "expression"}[تعابير] كغيرها.
وهذا يعني أن {term "definition"}[التعريفات] يمكن أن تشير إلى {term "type"}[الأنواع] كما تشير إلى {term "value"}[القيم] الأخرى.

:::paragraph
فمثلًا، إذا كانت كتابة {anchorName StringTypeDef}`String` طويلة، يمكن تعريف اختصار أقصر هو {anchorName StringTypeDef}`Str`:

```anchor StringTypeDef
def Str : Type := String
```

ثم يمكن استعمال {anchorName aStr}`Str` {term "type"}[نوعًا] {term "definition"}[للتعريف] بدلًا من {anchorName StringTypeDef}`String`:

```anchor aStr
def aStr : Str := "This is a string."
```

:::

وسبب نجاح هذا أن {term "type"}[الأنواع] تتبع القواعد نفسها التي يتبعها سائر Lean.
{term "type"}[فالأنواع] {term "expression"}[تعابير]، وفي {term "expression"}[التعبير] يمكن استبدال الاسم المعرَّف {term "definition"}[بتعريفه].
ولأن {anchorName aStr}`Str` عُرِّف ليعني {anchorName Book}`String`، فإن {term "definition"}[تعريف] {anchorName aStr}`aStr` له معنى.

## رسائل قد تصادفها
%%%
tag := "abbrev-vs-def"
file := "abbrev-vs-def"
%%%

:::paragraph
تزداد تجربة استعمال {term "definition"}[التعريفات] {term "type"}[للأنواع] تعقيدًا بسبب الطريقة التي يدعم بها Lean {term "overloading"}[التحميل الزائد] {term "literal"}[للقيم الحرفية] الصحيحة.
إذا كان {anchorName NaturalNumberTypeDef}`Nat` قصيرًا جدًا، يمكن تعريف اسم أطول هو {anchorName NaturalNumberTypeDef}`NaturalNumber`:

```anchor NaturalNumberTypeDef
def NaturalNumber : Type := Nat
```

غير أن استعمال {anchorName NaturalNumberTypeDef}`NaturalNumber` {term "type"}[نوعًا] {term "definition"}[للتعريف] بدلًا من {anchorName NaturalNumberTypeDef}`Nat` لا يعطي الأثر المتوقّع.
وعلى وجه الخصوص، {term "definition"}[التعريف]:

```anchor thirtyEight
def thirtyEight : NaturalNumber := 38
```

يؤدّي إلى {term "error"}[الخطأ] الآتي:

```anchorError thirtyEight
failed to synthesize instance of type class
  OfNat NaturalNumber 38
numerals are polymorphic in Lean, but the numeral `38` cannot be used in a context where the expected type is
  NaturalNumber
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

:::

يقع هذا {term "error"}[الخطأ] لأن Lean يسمح بأن تكون {term "literal"}[القيم الحرفية] العددية _{term "overloading"}[محمَّلة تحميلًا زائدًا]_.
فحين يكون لذلك معنى، يمكن استعمال {term "literal"}[القيم الحرفية] للأعداد الطبيعية مع {term "type"}[أنواع] جديدة، كما لو كانت هذه {term "type"}[الأنواع] مدمجة في النظام.
وهذا جزء من غاية Lean في تيسير تمثيل الرياضيات، إذ تستعمل فروع الرياضيات المختلفة {term "notation"}[الترميز] العددي لأغراض متباينة جدًا.
والميزة المحدّدة التي تتيح هذا {term "overloading"}[التحميل الزائد] لا تستبدل كل الأسماء المعرَّفة {term "definition"}[بتعريفاتها] قبل البحث عن {term "overloading"}[التحميل الزائد]، وهذا ما يؤدّي إلى {term "error message"}[رسالة الخطأ] السابقة.

:::paragraph
إحدى طرق الالتفاف على هذا القيد هي تحديد {term "type"}[النوع] {anchorName thirtyEightFixed}`Nat` في الطرف الأيمن من {term "definition"}[التعريف]، فتُستعمل قواعد {term "overloading"}[التحميل الزائد] الخاصة بـ {anchorName thirtyEightFixed}`Nat` مع {anchorTerm thirtyEightFixed}`38`:

```anchor thirtyEightFixed
def thirtyEight : NaturalNumber := (38 : Nat)
```

ويبقى {term "definition"}[التعريف] صحيح {term "type"}[النوع] لأن {anchorEvalStep NaturalNumberDef 0}`NaturalNumber` هو {term "type"}[النوع] نفسه {anchorEvalStep NaturalNumberDef 1}`Nat`، بحكم {term "definition"}[التعريف]!
:::

وثمة حلّ آخر هو تعريف {term "overloading"}[تحميل زائد] لـ {anchorName NaturalNumberDef}`NaturalNumber` يعمل على نحو مكافئ لذلك الخاص بـ {anchorName NaturalNumberDef}`Nat`.
غير أن هذا يتطلّب ميزات أكثر تقدّمًا في Lean.

:::paragraph
وأخيرًا، فإن تعريف الاسم الجديد لـ {anchorName NaturalNumberDef}`Nat` باستعمال {kw}`abbrev` بدلًا من {kw}`def` يتيح {term "overload resolution"}[لحلّ التحميل الزائد] أن يستبدل الاسم المعرَّف {term "definition"}[بتعريفه].
{term "definition"}[فالتعريفات] المكتوبة باستعمال {kw}`abbrev` تُبسَط دائمًا.
فمثلًا،

```anchor NTypeDef
abbrev N : Type := Nat
```

و

```anchor thirtyNine
def thirtyNine : N := 39
```

مقبولان دون مشكلة.
:::

في الواقع، تُعلَّم بعض {term "definition"}[التعريفات] داخليًا بأنها قابلة {term "unfolding"}[للبسط] في أثناء {term "overload resolution"}[حلّ التحميل الزائد]، بينما لا تُعلَّم أخرى.
وتُسمّى {term "definition"}[التعريفات] التي يجب {term "unfolding"}[بسطها] _{term "reducible"}[قابلة للاختزال]_ (reducible).
والتحكّم في {term "reducible"}[قابلية الاختزال] ضروري ليتمكّن Lean من التوسّع: فبسط كل {term "definition"}[التعريفات] بسطًا كاملًا قد يؤدّي إلى {term "type"}[أنواع] كبيرة جدًا تبطؤ الآلة في معالجتها ويصعب على المستخدمين فهمها.
و{term "definition"}[التعريفات] المنتَجة باستعمال {kw}`abbrev` تُعلَّم بأنها {term "reducible"}[قابلة للاختزال].
