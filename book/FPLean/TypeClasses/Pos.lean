module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "{term \"positive number\"}[الأعداد الموجبة]" =>
%%%
tag := "positive-numbers"
file := "positive-numbers"
%%%

في بعض التطبيقات، لا معنى إلا {term "positive number"}[للأعداد الموجبة].
فمثلًا، تستعمل {term "compiler"}[المترجمات] و{term "interpreter"}[المفسِّرات] عادةً أرقام أسطر وأعمدة تبدأ من الواحد لمواضع الشفرة المصدرية، و{term "datatype"}[نوع البيانات] الذي لا يمثّل إلا القوائم غير الفارغة لن يُبلغ أبدًا عن طول يساوي صفرًا.
وبدلًا من الاعتماد على {term "natural numbers"}[الأعداد الطبيعية] وملء الشفرة {term "assertion"}[بتوكيدات] أن العدد ليس صفرًا، قد يكون من المفيد تصميم نوع بيانات لا يمثّل إلا الأعداد الموجبة.

من طرق تمثيل الأعداد الموجبة طريقة شديدة الشبه بـ {anchorTerm chapterIntro}`Nat`، إلا أن {anchorTerm Pos}`one` هو {term "base case"}[الحالة القاعدية] بدلًا من {anchorTerm Nat.zero}`zero`:

```anchor Pos
inductive Pos : Type where
  | one : Pos
  | succ : Pos → Pos
```
يمثّل نوع البيانات هذا مجموعة القيم المقصودة تمامًا، لكنه ليس مريحًا جدًا في الاستعمال.
فمثلًا، تُرفض {term "literal"}[القيم الحرفية] العددية:
```anchor sevenOops
def seven : Pos := 7
```
```anchorError sevenOops
failed to synthesize instance of type class
  OfNat Pos 7
numerals are polymorphic in Lean, but the numeral `7` cannot be used in a context where the expected type is
  Pos
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
بل يجب استعمال {term "constructor"}[المُنشئات] مباشرةً:
```anchor seven
def seven : Pos :=
  Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ Pos.one)))))
```

وبالمثل، ليس استعمال {term "addition"}[الجمع] و{term "multiplication"}[الضرب] سهلًا:
```anchor fourteenOops
def fourteen : Pos := seven + seven
```
```anchorError fourteenOops
failed to synthesize instance of type class
  HAdd Pos Pos ?m.3

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
```anchor fortyNineOops
def fortyNine : Pos := seven * seven
```
```anchorError fortyNineOops
failed to synthesize instance of type class
  HMul Pos Pos ?m.3

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

تبدأ كل رسالة من رسائل الخطأ هذه بـ {lit}`failed to synthesize` (تعذّر تركيب).
وهذا يدلّ على أن الخطأ سببه عملية {term "overloading"}[محمّلة تحميلًا زائدًا] لم تُنفَّذ، ويصف {term "type class"}[فئة الأنواع] التي يجب تنفيذها.

# {term "type class"}[الفئات] و{term "instance"}[المثيلات]
%%%
tag := "classes-and-instances"
file := "classes-and-instances"
%%%

تتألّف فئة الأنواع من اسم، وبعض {term "parameter"}[المعاملات]، ومجموعة من {deftech (key := "methods")}_الطرائق_.
تصف المعاملات الأنواع التي تُعرَّف لها العمليات القابلة للتحميل الزائد، والطرائق هي أسماء العمليات القابلة للتحميل الزائد و{term "type signature"}[بصمات أنواعها].
ومرة أخرى، ثمة تعارض في المصطلحات مع اللغات {term "object-oriented programming"}[كائنية التوجه].
ففي البرمجة كائنية التوجه، {term "method"}[الطريقة] في جوهرها {term "function"}[دالة] مرتبطة {term "object (OOP)"}[بكائن] معيّن في {term "memory"}[الذاكرة]، ولها وصول خاص إلى الحالة الخاصة بالكائن.
ويُتفاعَل مع الكائنات عبر طرائقها.
أما في Lean، فمصطلح «طريقة» يشير إلى عملية صُرِّح بأنها قابلة للتحميل الزائد، دون أي ارتباط خاص بالكائنات أو القيم أو {term "field"}[الحقول] الخاصة.

من طرق التحميل الزائد للجمع تعريف فئة أنواع اسمها {anchorName Plus}`Plus`، فيها طريقة جمع اسمها {anchorName Plus}`plus`.
وبعد تعريف {term "instance"}[مثيل] لـ {anchorTerm Plus}`Plus` من أجل {anchorTerm chapterIntro}`Nat`، يصبح ممكنًا جمع عددين من النوع {anchorTerm chapterIntro}`Nat` باستعمال {anchorName plusNatFiveThree}`Plus.plus`:
```anchor plusNatFiveThree
#eval Plus.plus 5 3
```
```anchorInfo plusNatFiveThree
8
```
وإضافة مزيد من المثيلات تسمح لـ {anchorName plusNatFiveThree}`Plus.plus` بأن تأخذ {term "argument"}[وسائط] من أنواع أكثر.

في {term "declaration"}[تصريح] فئة الأنواع الآتي، {anchorName Plus}`Plus` اسم الفئة، و{anchorTerm Plus}`α : Type` هو الوسيط الوحيد، و{anchorTerm Plus}`plus : α → α → α` هي الطريقة الوحيدة:

```anchor Plus
class Plus (α : Type) where
  plus : α → α → α
```
يقول هذا التصريح إن هناك فئة أنواع {anchorName Plus}`Plus` تحمّل العمليات تحميلًا زائدًا بالنسبة إلى نوع {anchorName Plus}`α`.
وعلى وجه التحديد، هناك عملية واحدة محمّلة تحميلًا زائدًا اسمها {anchorName Plus}`plus` تأخذ قيمتين من النوع {anchorName Plus}`α` وتُرجع قيمة من النوع {anchorName Plus}`α`.

فئات الأنواع {term "first-class"}[من الدرجة الأولى]، كما أن الأنواع من الدرجة الأولى.
وعلى وجه التحديد، فئة الأنواع صنف آخر من الأنواع.
ونوع {anchorTerm PlusType}`Plus` هو {anchorTerm PlusType}`Type → Type`، لأنها تأخذ نوعًا وسيطًا ({anchorName Plus}`α`) وتنتج نوعًا جديدًا يصف التحميل الزائد لعملية {anchorName Plus}`Plus` من أجل {anchorName Plus}`α`.


لتحميل {anchorName PlusNat}`plus` تحميلًا زائدًا لنوع معيّن، اكتب مثيلًا:

```anchor PlusNat
instance : Plus Nat where
  plus := Nat.add
```
تدلّ النقطتان بعد {anchorTerm PlusNat}`instance` على أن {anchorTerm PlusNat}`Plus Nat` نوع فعلًا.
وينبغي أن تُسنَد إلى كل طريقة من طرائق الفئة {anchorName Plus}`Plus` قيمةٌ باستعمال {anchorTerm PlusNat}`:=`.
وفي هذه الحالة، ليس هناك إلا طريقة واحدة: {anchorName PlusNat}`plus`.

افتراضيًا، تُعرَّف طرائق فئات الأنواع في {term "namespace"}[فضاء أسماء] يحمل اسم فئة الأنواع نفسه.
وقد يكون من المريح فتح فضاء الأسماء بـ {anchorTerm openPlus}`open` حتى لا يحتاج المستعملون إلى كتابة اسم الفئة أولًا.
ويدلّ {term "parentheses"}[القوسان] في أمر {kw}`open` على أنه لن يُتاح من فضاء الأسماء إلا الأسماء المذكورة:

```anchor openPlus
open Plus (plus)
```
```anchor plusNatFiveThreeAgain
#eval plus 5 3
```
```anchorInfo plusNatFiveThreeAgain
8
```

وتعريف دالة جمع لـ {anchorName PlusPos}`Pos` ومثيل لـ {anchorTerm PlusPos}`Plus Pos` يسمح باستعمال {anchorName PlusPos}`plus` لجمع قيم من النوعين {anchorName PlusPos}`Pos` و{anchorTerm chapterIntro}`Nat` كليهما:

```anchor PlusPos
def Pos.plus : Pos → Pos → Pos
  | Pos.one, k => Pos.succ k
  | Pos.succ n, k => Pos.succ (n.plus k)

instance : Plus Pos where
  plus := Pos.plus

def fourteen : Pos := plus seven seven
```

ولأنه لا يوجد بعدُ مثيل لـ {anchorTerm PlusFloat}`Plus Float`، فإن محاولة جمع {term "floating-point number"}[عددين بفاصلة عائمة] باستعمال {anchorName plusFloatFail}`plus` تفشل برسالة مألوفة:
```anchor plusFloatFail
#eval plus 5.2 917.25861
```
```anchorError plusFloatFail
failed to synthesize instance of type class
  Plus Float

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
وتعني هذه الأخطاء أن Lean لم يتمكّن من إيجاد مثيل لفئة أنواع معطاة.

# {term "addition"}[الجمع] {term "overloading"}[المحمَّل تحميلًا زائدًا]
%%%
tag := "overloaded-addition"
file := "overloaded-addition"
%%%

مؤثِّر الجمع المدمج في Lean {term "syntactic sugar"}[سكر نحوي] لفئة أنواع اسمها {anchorName chapterIntro}`HAdd`، تسمح بمرونة بأن تكون وسائط الجمع من أنواع مختلفة.
و{anchorName chapterIntro}`HAdd` اختصار لـ _الجمع غير المتجانس_ (heterogeneous addition).
فمثلًا، يمكن كتابة مثيل لـ {anchorName chapterIntro}`HAdd` يسمح بجمع {anchorName chapterIntro}`Nat` مع {anchorName fiveZeros}`Float`، فتكون النتيجة {anchorName fiveZeros}`Float` جديدًا.
وحين يكتب المبرمج {anchorTerm plusDesugar}`x + y`، يُفسَّر ذلك بمعنى {anchorTerm plusDesugar}`HAdd.hAdd x y`.

ومع أن فهم {anchorName chapterIntro}`HAdd` بكامل عموميتها يعتمد على ميزات تُناقَش في {ref "out-params"}[قسم آخر من هذا الفصل]، فهناك فئة أنواع أبسط اسمها {anchorName AddPos}`Add` لا تسمح بخلط أنواع الوسائط.
وقد هُيّئت مكتبات Lean بحيث يُعثَر على مثيل لـ {anchorName AddPos}`Add` عند البحث عن مثيل لـ {anchorName chapterIntro}`HAdd` يكون فيه الوسيطان من النوع نفسه.

وتعريف مثيل لـ {anchorTerm AddPos}`Add Pos` يسمح لقيم {anchorTerm AddPos}`Pos` باستعمال صياغة الجمع العادية:

```anchor AddPos
instance : Add Pos where
  add := Pos.plus
```
```anchor betterFourteen
def fourteen : Pos := seven + seven
```

# التحويل إلى {term "string"}[سلاسل نصية]
%%%
tag := "conversion-to-strings"
file := "conversion-to-strings"
%%%

ومن الفئات المدمجة المفيدة الأخرى فئة اسمها {anchorName UglyToStringPos}`ToString`.
توفّر مثيلات {anchorName UglyToStringPos}`ToString` طريقة معيارية لتحويل قيم نوع معطى إلى {term "string"}[سلاسل نصية].
فمثلًا، يُستعمل مثيل {anchorName UglyToStringPos}`ToString` حين تقع قيمة داخل سلسلة نصية مُقحَمة، وهو يحدّد كيف ستعرض الدالة {anchorName printlnType}`IO.println`، المستعملة في {ref "running-a-program"}[بداية وصف {anchorName readFile}`IO`]، قيمةً ما.

فمثلًا، من طرق تحويل {anchorName Pos}`Pos` إلى {anchorName readFile}`String` إظهار بنيتها الداخلية.
تأخذ الدالة {anchorName posToStringStructure}`posToString` قيمة {anchorName posToStringStructure}`Bool` تحدّد هل تُحاط استعمالات {anchorName posToStringStructure}`Pos.succ` بقوسين، وينبغي أن تكون {anchorName CoeBoolProp}`true` في الاستدعاء الأول للدالة و{anchorName posToStringStructure}`false` في كل الاستدعاءات العودية.

```anchor posToStringStructure
def posToString (atTop : Bool) (p : Pos) : String :=
  let paren s := if atTop then s else "(" ++ s ++ ")"
  match p with
  | Pos.one => "Pos.one"
  | Pos.succ n => paren s!"Pos.succ {posToString false n}"
```
واستعمال هذه الدالة لمثيل {anchorName UglyToStringPos}`ToString`:

```anchor UglyToStringPos
instance : ToString Pos where
  toString := posToString true
```
ينتج خرجًا مفيدًا، لكنه مُرهِق:
```anchor sevenLong
#eval s!"There are {seven}"
```
```anchorInfo sevenLong
"There are Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ (Pos.succ Pos.one)))))"
```

ومن جهة أخرى، لكل عدد موجب {anchorTerm chapterIntro}`Nat` مقابل.
وتحويله إلى {anchorTerm chapterIntro}`Nat` ثم استعمال المثيل {anchorTerm chapterIntro}`ToString Nat` (أي التحميل الزائد لـ {anchorName UglyToStringPos}`ToString` من أجل {anchorTerm chapterIntro}`Nat`) طريقة سريعة لتوليد خرج أقصر بكثير:

```anchor posToNat
def Pos.toNat : Pos → Nat
  | Pos.one => 1
  | Pos.succ n => n.toNat + 1
```
```anchor PosToStringNat
instance : ToString Pos where
  toString x := toString (x.toNat)
```
```anchor sevenShort
#eval s!"There are {seven}"
```
```anchorInfo sevenShort
"There are 7"
```
وحين يُعرَّف أكثر من مثيل واحد، تكون {term "precedence"}[الأسبقية] للأحدث.
وفوق ذلك، إذا كان لنوع مثيل {anchorName UglyToStringPos}`ToString`، فيمكن استعماله لعرض نتيجة {kw}`#eval`، فيُخرج {anchorTerm sevenEvalStr}`#eval seven` القيمة {anchorInfo sevenEvalStr}`7`.

# {term "multiplication"}[الضرب] {term "overloading"}[المحمَّل تحميلًا زائدًا]
%%%
tag := "overloaded-multiplication"
file := "overloaded-multiplication"
%%%

للضرب، هناك فئة أنواع اسمها {anchorName MulPPoint}`HMul` تسمح بخلط أنواع الوسائط، تمامًا مثل {anchorName chapterIntro}`HAdd`.
وكما يُفسَّر {anchorTerm plusDesugar}`x + y` على أنه {anchorTerm plusDesugar}[`HAdd.hAdd x y`]، يُفسَّر {anchorTerm timesDesugar}`x * y` على أنه {anchorTerm timesDesugar}`HMul.hMul x y`.
وفي الحالة الشائعة لضرب وسيطين من النوع نفسه، يكفي مثيل لـ {anchorName PosMul}`Mul`.

ويسمح مثيل لـ {anchorTerm PosMul}`Mul` باستعمال صياغة الضرب العادية مع {anchorName PosMul}`Pos`:

```anchor PosMul
def Pos.mul : Pos → Pos → Pos
  | Pos.one, k => k
  | Pos.succ n, k => n.mul k + k

instance : Mul Pos where
  mul := Pos.mul
```
وبهذا المثيل، يعمل الضرب كما هو متوقَّع:
```anchor muls
#eval [seven * Pos.one,
       seven * seven,
       Pos.succ Pos.one * seven]
```
```anchorInfo muls
[7, 49, 14]
```

# {term "literal"}[الأعداد الحرفية]
%%%
tag := "literal-numbers"
file := "literal-numbers"
%%%

من المزعج جدًا كتابة سلسلة من المُنشئات للأعداد الموجبة.
ومن طرق الالتفاف على المشكلة توفير دالة تحوّل {anchorTerm chapterIntro}`Nat` إلى {anchorName Pos}`Pos`.
لكن لهذا النهج عيوبًا.
أولًا، لأن {anchorName PosMul}`Pos` لا يستطيع تمثيل {anchorTerm nats}`0`، فإن الدالة الناتجة إما أن تحوّل {anchorTerm chapterIntro}`Nat` إلى عدد أكبر، وإما أن تُرجع {anchorTerm PosStuff}`Option Pos`.
ولا شيء من الخيارين مريح للمستعملين.
ثانيًا، الحاجة إلى استدعاء الدالة صراحةً ستجعل كتابة البرامج التي تستعمل الأعداد الموجبة أقل راحة بكثير من كتابة البرامج التي تستعمل {anchorTerm chapterIntro}`Nat`.
والمفاضلة بين الأنواع الدقيقة و{term "API"}[واجهات البرمجة] المريحة تعني أن الأنواع الدقيقة تصبح أقل فائدة.

هناك ثلاث فئات أنواع تُستعمل للتحميل الزائد للقيم الحرفية العددية: {anchorName Zero}`Zero` و{anchorName One}`One` و{anchorName OfNat}`OfNat`.
ولأن لكثير من الأنواع قيمًا تُكتب طبيعيًا بـ {anchorTerm nats}`0`، تسمح الفئة {anchorName Zero}`Zero` بإعادة تعريف هذه القيم المحدّدة.
وهي معرَّفة كما يأتي:

```anchor Zero
class Zero (α : Type) where
  zero : α
```
ولأن {anchorTerm nats}`0` ليس عددًا موجبًا، ينبغي ألّا يوجد مثيل لـ {anchorTerm PosStuff}`Zero Pos`.

وبالمثل، لكثير من الأنواع قيم تُكتب طبيعيًا بـ {anchorTerm nats}`1`.
وتسمح الفئة {anchorName One}`One` بإعادة تعريفها:
```anchor One
class One (α : Type) where
  one : α
```
ومثيل لـ {anchorTerm OnePos}`One Pos` منطقي تمامًا:
```anchor OnePos
instance : One Pos where
  one := Pos.one
```
وبهذا المثيل، يمكن استعمال {anchorTerm onePos}`1` بدلًا من {anchorTerm OnePos}`Pos.one`:
```anchor onePos
#eval (1 : Pos)
```
```anchorInfo onePos
1
```

في Lean، تُفسَّر القيم الحرفية للأعداد الطبيعية باستعمال فئة أنواع اسمها {anchorName OfNat}`OfNat`:

```anchor OfNat
class OfNat (α : Type) (_ : Nat) where
  ofNat : α
```
تأخذ فئة الأنواع هذه وسيطين: {anchorTerm OfNat}`α` هو النوع الذي يُحمَّل له العدد الطبيعي تحميلًا زائدًا، والوسيط {anchorTerm chapterIntro}`Nat` غير المسمّى هو العدد الحرفي الفعلي الذي ورد في البرنامج.
ثم تُستعمل الطريقة {anchorName OfNat}`ofNat` قيمةً للقيمة الحرفية العددية.
ولأن الفئة تحتوي على الوسيط {anchorTerm chapterIntro}`Nat`، يصبح ممكنًا تعريف مثيلات لتلك القيم التي يكون للعدد فيها معنى فقط.

تُبيّن {anchorTerm OfNat}`OfNat` أن وسائط فئات الأنواع لا يُشترط أن تكون أنواعًا.
فلأن الأنواع في Lean مشاركون من الدرجة الأولى في اللغة، يمكن تمريرها وسائط إلى الدوال وإعطاؤها تعريفات بـ {kw}`def` و{kw}`abbrev`، فلا يوجد حاجز يمنع الوسائط غير النوعية في مواضع لا تستطيع لغة أقل مرونة أن تسمح بها فيها.
وهذه المرونة تسمح بتوفير عمليات محمّلة تحميلًا زائدًا لقيم معيّنة ولأنواع معيّنة على السواء.
وفوق ذلك، تسمح للمكتبة المعيارية في Lean بترتيب وجود مثيل {anchorTerm ListSumZ}`Zero α` كلما وُجد مثيل {anchorTerm ListSum}`OfNat α 0`، والعكس بالعكس.
وبالمثل، وجود مثيل لـ {anchorTerm OneExamples}`One α` يستلزم وجود مثيل لـ {anchorTerm OneExamples}`OfNat α 1`، كما أن وجود مثيل لـ {anchorTerm OneExamples}`OfNat α 1` يستلزم وجود مثيل لـ {anchorTerm OneExamples}`One α`.

ويمكن تعريف {term "sum type"}[نوع مجموع] يمثّل الأعداد الطبيعية الأصغر من أربعة كما يأتي:

```anchor LT4
inductive LT4 where
  | zero
  | one
  | two
  | three
```
ومع أنه لا معنى للسماح باستعمال _أي_ عدد حرفي لهذا النوع، فللأعداد الأصغر من أربعة معنى واضح:

```anchor LT4ofNat
instance : OfNat LT4 0 where
  ofNat := LT4.zero

instance : OfNat LT4 1 where
  ofNat := LT4.one

instance : OfNat LT4 2 where
  ofNat := LT4.two

instance : OfNat LT4 3 where
  ofNat := LT4.three
```
وبهذه المثيلات، تعمل الأمثلة الآتية:
```anchor LT4three
#eval (3 : LT4)
```
```anchorInfo LT4three
LT4.three
```
```anchor LT4zero
#eval (0 : LT4)
```
```anchorInfo LT4zero
LT4.zero
```
ومن جهة أخرى، لا تزال القيم الحرفية الخارجة عن الحدود غير مسموح بها:
```anchor LT4four
#eval (4 : LT4)
```
```anchorError LT4four
failed to synthesize instance of type class
  OfNat LT4 4
numerals are polymorphic in Lean, but the numeral `4` cannot be used in a context where the expected type is
  LT4
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

بالنسبة إلى {anchorName PosMul}`Pos`، ينبغي أن يعمل مثيل {anchorTerm OfNat}`OfNat` من أجل _أي_ {anchorTerm chapterIntro}`Nat` غير {anchorName PosStuff}`Nat.zero`.
وصياغة أخرى لهذا أن نقول إنه من أجل كل الأعداد الطبيعية {anchorTerm posrec}`n`، ينبغي أن يعمل المثيل من أجل {anchorTerm posrec}`n + 1`.
وكما أن أسماءً مثل {anchorTerm posrec}`α` تصبح تلقائيًا {term "implicit argument"}[وسائط ضمنية] للدوال يملؤها Lean بنفسه، يمكن للمثيلات أن تأخذ وسائط ضمنية تلقائية.
وفي هذا المثيل، يمثّل الوسيط {anchorTerm OfNatPos}`n` أي {anchorTerm chapterIntro}`Nat`، والمثيل معرَّف من أجل {anchorTerm chapterIntro}`Nat` أكبر منه بواحد:

```anchor OfNatPos
instance : OfNat Pos (n + 1) where
  ofNat :=
    let rec natPlusOne : Nat → Pos
      | 0 => Pos.one
      | k + 1 => Pos.succ (natPlusOne k)
    natPlusOne n
```
ولأن {anchorTerm OfNatPos}`n` يمثّل {anchorTerm chapterIntro}`Nat` أصغر بواحد مما كتبه المستعمل، فإن الدالة المساعدة {anchorName OfNatPos}`natPlusOne` تُرجع {anchorName OfNatPos}`Pos` أكبر بواحد من وسيطها.
وهذا يجعل ممكنًا استعمال القيم الحرفية للأعداد الطبيعية من أجل الأعداد الموجبة، لكن ليس من أجل الصفر:

```anchor eight
def eight : Pos := 8
```
```anchor zeroBad
def zero : Pos := 0
```
```anchorError zeroBad
failed to synthesize instance of type class
  OfNat Pos 0
numerals are polymorphic in Lean, but the numeral `0` cannot be used in a context where the expected type is
  Pos
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

# تمارين
%%%
tag := "positive-numbers-exercises"
file := "positive-numbers-exercises"
%%%

## تمثيل آخر
%%%
tag := "positive-numbers-another-representation"
file := "positive-numbers-another-representation"
%%%

من الطرق البديلة لتمثيل العدد الموجب تمثيله بوصفه تالي {anchorTerm chapterIntro}`Nat` ما.
استبدل بتعريف {anchorName PosStuff}`Pos` بنيةً مُنشئها اسمه {anchorName AltPos}`succ` وتحتوي على {anchorTerm chapterIntro}`Nat`:

```anchor AltPos
structure Pos where
  succ ::
  pred : Nat
```
عرّف مثيلات لـ {moduleName}`Add` و{moduleName}`Mul` و{anchorName UglyToStringPos}`ToString` و{moduleName}`OfNat` تسمح باستعمال هذه النسخة من {anchorName AltPos}`Pos` بسهولة.

## الأعداد الزوجية
%%%
tag := "even-numbers-ex"
file := "even-numbers-ex"
%%%

عرّف نوع بيانات لا يمثّل إلا الأعداد الزوجية. وعرّف مثيلات لـ {moduleName}`Add` و{moduleName}`Mul` و{anchorName UglyToStringPos}`ToString` تسمح باستعماله بسهولة.
تتطلّب {moduleName}`OfNat` ميزة تُقدَّم في {ref "tc-polymorphism"}[القسم التالي].

## طلبات HTTP
%%%
tag := "http-request-ex"
file := "http-request-ex"
%%%

يبدأ طلب HTTP بتعيين طريقة HTTP، مثل {lit}`GET` أو {lit}`POST`، مع URI وإصدار HTTP.
عرّف نوعًا استقرائيًا يمثّل مجموعة جزئية مثيرة للاهتمام من طرائق HTTP، وبنيةً تمثّل استجابات HTTP.
ينبغي أن يكون للاستجابات مثيل {anchorName UglyToStringPos}`ToString` يجعل {term "debugging"}[تنقيحها] ممكنًا.
استعمل فئة أنواع لربط إجراءات {moduleName}`IO` مختلفة بكل طريقة HTTP، واكتب أداة اختبار على شكل إجراء {moduleName}`IO` يستدعي كل طريقة ويطبع النتيجة.
