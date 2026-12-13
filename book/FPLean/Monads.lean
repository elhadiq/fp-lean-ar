module
public import VersoManual
import FPLean.Examples

import FPLean.Monads.Class
import FPLean.Monads.Arithmetic
import FPLean.Monads.Do
import FPLean.Monads.IO
import FPLean.Monads.Conveniences
import FPLean.Monads.Summary


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads"

#doc (Manual) "{term \"monad\"}[المونادات]" =>
%%%
tag := "monads"
file := "monads"
%%%

في C# و Kotlin، {term "operator"}[المؤثِّر] {CSharp}`?.` طريقة للبحث عن {term "property"}[خاصية] أو لاستدعاء {term "method"}[طريقة] على {term "value"}[قيمة] قد تكون فارغة (null).
فإذا كان المُستقبِل {CSharp}`null`، كان {term "expression"}[التعبير] كله فارغًا.
وإلا فإن {term "value"}[القيمة] الأصلية غير الفارغة (non-{CSharp}`null`) هي التي تتلقّى الاستدعاء.
ويمكن تسلسل استعمالات {CSharp}`?.`، وفي هذه الحالة تُنهي أول نتيجة {Kotlin}`null` سلسلةَ عمليات البحث.
وتسلسل فحوص القيمة الفارغة على هذا النحو أيسر بكثير من كتابة جمل {kw}`if` متداخلة تداخلًا عميقًا وصيانتها.

وبالمثل، فإن {term "exception"}[الاستثناءات] أيسر بكثير من فحص رموز الخطأ ونشرها يدويًا.
وفي الوقت نفسه، أسهل طريقة {term "logging"}[للتسجيل] هي اعتماد إطار عمل مخصَّص له، بدلًا من أن تعيد كل {term "function"}[دالة] نتائج سجلّها و{term "return value"}[قيمة إرجاعها] معًا.
وتتطلّب فحوص القيمة الفارغة المتسلسلة و{term "exception"}[الاستثناءات] في العادة أن يتوقّع مصمّمو اللغة حالة الاستعمال هذه، في حين تستعمل أُطر {term "logging"}[التسجيل] عادةً {term "side effect"}[الآثار الجانبية] لفصل الشفرة التي تسجّل عن عملية تجميع السجلات.

# {term "API"}[واجهة برمجة] واحدة، وتطبيقات كثيرة
%%%
tag := "monad-api-examples"
file := "monad-api-examples"
%%%

يمكن تنفيذ كل هذه الميزات وغيرها في شفرة {term "library"}[المكتبات] على أنها {term "instance"}[مثيلات] لواجهة برمجة مشتركة اسمها {moduleName}`Monad`.
ويوفّر Lean صياغة مخصَّصة تجعل واجهة البرمجة هذه مريحة الاستعمال، لكنها قد تحول أيضًا دون فهم ما يجري خلف الكواليس.
يبدأ هذا الفصل بعرض تفصيلي دقيق لتداخل فحوص القيمة الفارغة يدويًا، ثم يبني من هناك وصولًا إلى واجهة البرمجة العامة المريحة.
فأرجو أن تؤجّل شكوكك في الأثناء.

## الفحص عن {lit}`none`: لا تكرّر نفسك
%%%
tag := "example-option-monad"
file := "example-option-monad"
%%%

:::paragraph
في Lean، يمكن استعمال {term "pattern matching"}[مطابقة الأنماط] لتسلسل فحوص القيمة الفارغة.
ويمكن لجلب العنصر الأول من قائمة أن يستعمل ببساطة ترميز {term "indexing"}[الفهرسة] الاختياري:

```anchor first
def first (xs : List α) : Option α :=
  xs[0]?
```
:::

:::paragraph
يجب أن تكون النتيجة {anchorName first}`Option` لأن القوائم الفارغة ليس لها عنصر أول.
واستخراج العنصرين الأول والثالث يتطلّب فحص أن كلًّا منهما ليس {moduleName}`none`:

```anchor firstThird
def firstThird (xs : List α) : Option (α × α) :=
  match xs[0]? with
  | none => none
  | some first =>
    match xs[2]? with
    | none => none
    | some third =>
      some (first, third)
```
وبالمثل، استخراج العناصر الأول والثالث والخامس يتطلّب مزيدًا من الفحوص أن القيم ليست {moduleName}`none`:

```anchor firstThirdFifth
def firstThirdFifth (xs : List α) : Option (α × α × α) :=
  match xs[0]? with
  | none => none
  | some first =>
    match xs[2]? with
    | none => none
    | some third =>
      match xs[4]? with
      | none => none
      | some fifth =>
        some (first, third, fifth)
```
وإضافة العنصر السابع إلى هذا التسلسل تبدأ في جعله عسير الإدارة جدًا:

```anchor firstThirdFifthSeventh
def firstThirdFifthSeventh (xs : List α) : Option (α × α × α × α) :=
  match xs[0]? with
  | none => none
  | some first =>
    match xs[2]? with
    | none => none
    | some third =>
      match xs[4]? with
      | none => none
      | some fifth =>
        match xs[6]? with
        | none => none
        | some seventh =>
          some (first, third, fifth, seventh)
```
:::

:::paragraph
المشكلة الأساسية في هذه الشفرة أنها تعالج أمرين: استخراج الأعداد، والتحقّق من وجودها كلها.
ويُعالَج الأمر الثاني بنسخ الشفرة التي تعالج حالة {moduleName}`none` ولصقها.
ومن الأسلوب الجيد غالبًا رفع المقطع المتكرّر إلى {term "helper function"}[دالة مساعدة]:

```anchor andThenOption
def andThen (opt : Option α) (next : α → Option β) : Option β :=
  match opt with
  | none => none
  | some x => next x
```
وهذه الدالة المساعدة، التي تُستعمل على نحو مشابه لـ {CSharp}`?.` في C# وKotlin، تتولّى نشر قيم {moduleName}`none`.
وهي تأخذ {term "argument"}[وسيطين]: قيمة اختيارية، ودالة تُطبَّق حين لا تكون القيمة {moduleName}`none`.
فإذا كان الوسيط الأول {moduleName}`none`، أرجعت الدالة المساعدة {moduleName}`none`.
وإذا لم يكن الوسيط الأول {moduleName}`none`، طُبّقت الدالة على محتويات المُنشئ {moduleName}`some`.
:::

:::paragraph
والآن، يمكن إعادة كتابة {anchorName firstThirdandThen}`firstThird` لتستعمل {anchorName firstThirdandThen}`andThen` بدلًا من مطابقة الأنماط:

```anchor firstThirdandThen
def firstThird (xs : List α) : Option (α × α) :=
  andThen xs[0]? fun first =>
  andThen xs[2]? fun third =>
  some (first, third)
```
في Lean، لا يلزم إحاطة الدوال بأقواس حين تُمرَّر وسائط.
والتعريف المكافئ الآتي يستعمل أقواسًا أكثر ويزيح أجسام الدوال:

```anchor firstThirdandThenExpl
def firstThird (xs : List α) : Option (α × α) :=
  andThen xs[0]? (fun first =>
    andThen xs[2]? (fun third =>
      some (first, third)))
```
توفّر الدالة المساعدة {anchorName firstThirdandThenExpl}`andThen` نوعًا من «خط الأنابيب» الذي تتدفّق عبره القيم، والنسخة ذات الإزاحة غير المألوفة نوعًا ما أكثر إيحاءً بهذه الحقيقة.
وتحسين الصياغة المستعملة لكتابة {anchorName firstThirdandThenExpl}`andThen` يمكن أن يجعل هذه الحسابات أسهل فهمًا أيضًا.
:::

### {term "infix operator"}[المؤثِّرات الوسطية]
%%%
tag := "defining-infix-operators"
file := "defining-infix-operators"
%%%


في Lean، يمكن التصريح بالمؤثِّرات الوسطية باستعمال الأوامر {kw}`infix` و{kw}`infixl` و{kw}`infixr`، التي تُنشئ (على الترتيب) مؤثِّرات غير تجميعية، وتجميعية من اليسار، وتجميعية من اليمين.
وحين يُستعمل المؤثِّر {deftech (key := "left associative")}_التجميعي من اليسار_ عدة مرات متتالية، فإنه يكدّس الأقواس الافتتاحية على الجانب الأيسر من التعبير.
فمؤثِّر الجمع {lit}`+` تجميعي من اليسار، لذا فإن {anchorTerm plusFixity}`w + x + y + z` مكافئ لـ {anchorTerm plusFixity}`(((w + x) + y) + z)`.
ومؤثِّر الأُسّ {lit}`^` تجميعي من اليمين، لذا فإن {anchorTerm powFixity}`w ^ x ^ y ^ z` مكافئ لـ {anchorTerm powFixity}`w ^ (x ^ (y ^ z))`.
ومؤثِّرات المقارنة مثل {lit}`<` غير تجميعية، لذا فإن {lit}`x < y < z` خطأ نحوي ويتطلّب أقواسًا يدوية.

:::paragraph
يجعل التصريح الآتي {anchorName andThenOptArr}`andThen` مؤثِّرًا وسطيًا:

```anchor andThenOptArr
infixl:55 " ~~> " => andThen
```
والعدد الذي يلي النقطتين يصرّح {deftech (key := "precedence")}_بأسبقية_ المؤثِّر الوسطي الجديد.
في الترميز الرياضي العادي، {anchorTerm plusTimesPrec}`x + y * z` مكافئ لـ {anchorTerm plusTimesPrec}`x + (y * z)` مع أن {lit}`+` و{lit}`*` كليهما تجميعيان من اليسار.
وفي Lean، أسبقية {lit}`+` هي 65 وأسبقية {lit}`*` هي 70.
والمؤثِّرات ذات الأسبقية الأعلى تُطبَّق قبل المؤثِّرات ذات الأسبقية الأدنى.
وبحسب التصريح بـ {lit}`~~>`، فإن لكلٍّ من {lit}`+` و{lit}`*` أسبقية أعلى، فيُطبَّقان أولًا.
وعادةً، يتطلّب تحديد أنسب الأسبقيات لمجموعة من المؤثِّرات بعض التجريب ومجموعة كبيرة من الأمثلة.
:::

ويلي المؤثِّرَ الوسطي الجديد سهمٌ مزدوج {lit}`=>`، يحدّد الدالة المسمّاة التي تُستعمل للمؤثِّر الوسطي.
وتستعمل {term "standard library"}[المكتبة المعيارية] في Lean هذه الميزة لتعريف {lit}`+` و{lit}`*` مؤثِّرين وسطيين يشيران إلى {moduleName}`HAdd.hAdd` و{moduleName}`HMul.hMul` على الترتيب، مما يسمح باستعمال {term "type class"}[فئات الأنواع] {term "overloading"}[للتحميل الزائد] للمؤثِّرات الوسطية.
أما هنا، فإن {anchorName firstThirdandThen}`andThen` مجرد دالة عادية.

:::paragraph
وبعد تعريف مؤثِّر وسطي لـ {anchorName andThenOptArr}`andThen`، يمكن إعادة كتابة {anchorName firstThirdInfix (show := firstThird)}`firstThirdInfix` بطريقة تُبرز إحساس «خط الأنابيب» في فحوص {moduleName}`none`:

```anchor firstThirdInfix
def firstThirdInfix (xs : List α) : Option (α × α) :=
  xs[0]? ~~> fun first =>
  xs[2]? ~~> fun third =>
  some (first, third)
```
وهذا الأسلوب أوجز بكثير عند كتابة دوال أكبر:
```anchor firstThirdFifthSeventInfix
def firstThirdFifthSeventh (xs : List α) : Option (α × α × α × α) :=
  xs[0]? ~~> fun first =>
  xs[2]? ~~> fun third =>
  xs[4]? ~~> fun fifth =>
  xs[6]? ~~> fun seventh =>
  some (first, third, fifth, seventh)
```
:::

## نشر رسائل الخطأ
%%%
tag := "example-except-monad"
file := "example-except-monad"
%%%

ليس في {term "pure functional language"}[اللغات الدالية النقية] مثل Lean آلية {term "exception"}[استثناءات] مدمجة لمعالجة الأخطاء، لأن رمي استثناء أو التقاطه يقع خارج نموذج {term "evaluation"}[التقييم] خطوةً خطوة للتعابير.
لكن البرامج الدالية تحتاج بالتأكيد إلى معالجة الأخطاء.
وفي حالة {anchorName firstThirdFifthSeventInfix}`firstThirdFifthSeventh`، يُرجَّح أن يهمّ المستعملَ أن يعرف كم كان طول القائمة بالضبط وأين فشل البحث.

:::paragraph
يتحقّق هذا عادةً بتعريف {term "datatype"}[نوع بيانات] يمكن أن يكون إما خطأً وإما نتيجة، وتحويل الدوال ذات الاستثناءات إلى دوال تُرجع نوع البيانات هذا:

```anchor Except
inductive Except (ε : Type) (α : Type) where
  | error : ε → Except ε α
  | ok : α → Except ε α
deriving BEq, Hashable, Repr
```
يمثّل {term "type variable"}[المتغيّر النوعي] {anchorName Except}`ε` نوع الأخطاء التي يمكن أن تنتجها الدالة.
ويُتوقَّع من المستدعين معالجة الأخطاء والنجاحات كليهما، مما يجعل المتغيّر النوعي {anchorName Except}`ε` يؤدّي دورًا يشبه قليلًا دور قائمة الاستثناءات المفحوصة في Java.
:::

:::paragraph
وعلى غرار {anchorName first}`Option`، يمكن استعمال {anchorName Except}`Except` للدلالة على الفشل في إيجاد عنصر في قائمة.
وفي هذه الحالة، نوع الخطأ هو {moduleName}`String`:

```anchor getExcept
def get (xs : List α) (i : Nat) : Except String α :=
  match xs[i]? with
  | none => Except.error s!"Index {i} not found (maximum is {xs.length - 1})"
  | some x => Except.ok x
```
والبحث عن قيمة ضمن الحدود ينتج {anchorName ExceptExtra}`Except.ok`:
```anchor ediblePlants
def ediblePlants : List String :=
  ["ramsons", "sea plantain", "sea buckthorn", "garden nasturtium"]
```
```anchor success
#eval get ediblePlants 2
```
```anchorInfo success
Except.ok "sea buckthorn"
```
والبحث عن قيمة خارج الحدود ينتج {anchorName ExceptExtra}`Except.error`:
```anchor failure
#eval get ediblePlants 4
```
```anchorInfo failure
Except.error "Index 4 not found (maximum is 3)"
```
:::

:::paragraph
يمكن لبحث واحد في قائمة أن يُرجع قيمة أو خطأً بسهولة:
```anchor firstExcept
def first (xs : List α) : Except String α :=
  get xs 0
```
لكن إجراء بحثين في القائمة يتطلّب معالجة حالات الفشل المحتملة:
```anchor firstThirdExcept
def firstThird (xs : List α) : Except String (α × α) :=
  match get xs 0 with
  | Except.error msg => Except.error msg
  | Except.ok first =>
    match get xs 2 with
    | Except.error msg => Except.error msg
    | Except.ok third =>
      Except.ok (first, third)
```
وإضافة بحث آخر في القائمة إلى الدالة يتطلّب مزيدًا من معالجة الأخطاء:
```anchor firstThirdFifthExcept
def firstThirdFifth (xs : List α) : Except String (α × α × α) :=
  match get xs 0 with
  | Except.error msg => Except.error msg
  | Except.ok first =>
    match get xs 2 with
    | Except.error msg => Except.error msg
    | Except.ok third =>
      match get xs 4 with
      | Except.error msg => Except.error msg
      | Except.ok fifth =>
        Except.ok (first, third, fifth)
```
وبحث آخر في القائمة يبدأ في جعلها عسيرة الإدارة جدًا:
```anchor firstThirdFifthSeventhExcept
def firstThirdFifthSeventh (xs : List α) : Except String (α × α × α × α) :=
  match get xs 0 with
  | Except.error msg => Except.error msg
  | Except.ok first =>
    match get xs 2 with
    | Except.error msg => Except.error msg
    | Except.ok third =>
      match get xs 4 with
      | Except.error msg => Except.error msg
      | Except.ok fifth =>
        match get xs 6 with
        | Except.error msg => Except.error msg
        | Except.ok seventh =>
          Except.ok (first, third, fifth, seventh)
```
:::

:::paragraph
ومرة أخرى، يمكن استخراج نمط شائع إلى دالة مساعدة.
فكل خطوة في الدالة تفحص وجود خطأ، ولا تتابع بقية الحساب إلا إذا كانت النتيجة نجاحًا.
ويمكن تعريف نسخة جديدة من {anchorName andThenExcept}`andThen` من أجل {anchorName andThenExcept}`Except`:

```anchor andThenExcept
def andThen (attempt : Except e α) (next : α → Except e β) : Except e β :=
  match attempt with
  | Except.error msg => Except.error msg
  | Except.ok x => next x
```
وكما مع {anchorName first}`Option`، تسمح هذه النسخة من {anchorName andThenExcept}`andThen` بتعريف أوجز لـ {anchorName firstThirdAndThenExcept}`firstThird'`:

```anchor firstThirdAndThenExcept
def firstThird' (xs : List α) : Except String (α × α) :=
  andThen (get xs 0) fun first  =>
  andThen (get xs 2) fun third =>
  Except.ok (first, third)
```
:::

:::paragraph
في كلتا حالتَي {anchorName first}`Option` و{anchorName andThenExcept}`Except`، هناك نمطان متكرّران: فحص النتائج الوسيطة في كل خطوة، الذي استُخرج إلى {anchorName andThenExcept}`andThen`، والنتيجة الناجحة النهائية، وهي {moduleName}`some` أو {anchorName andThenExcept}`Except.ok` على الترتيب.
ومن أجل الراحة، يمكن استخراج النجاح إلى دالة مساعدة اسمها {anchorName okExcept}`ok`:

```anchor okExcept
def ok (x : α) : Except ε α := Except.ok x
```
وبالمثل، يمكن استخراج الفشل إلى دالة مساعدة اسمها {anchorName failExcept}`fail`:

```anchor failExcept
def fail (err : ε) : Except ε α := Except.error err
```
واستعمال {anchorName okExcept}`ok` و{anchorName failExcept}`fail` يجعل {anchorName getExceptEffects}`get` أسهل قراءةً قليلًا:

```anchor getExceptEffects
def get (xs : List α) (i : Nat) : Except String α :=
  match xs[i]? with
  | none => fail s!"Index {i} not found (maximum is {xs.length - 1})"
  | some x => ok x
```
:::

:::paragraph
وبعد إضافة التصريح الوسطي لـ {anchorName andThenExceptInfix}`andThen`، يمكن أن تكون {anchorName firstThirdInfixExcept}`firstThird` موجزة تمامًا كالنسخة التي تُرجع {anchorName first}`Option`:

```anchor andThenExceptInfix
infixl:55 " ~~> " => andThen
```

```anchor firstThirdInfixExcept
def firstThird (xs : List α) : Except String (α × α) :=
  get xs 0 ~~> fun first =>
  get xs 2 ~~> fun third =>
  ok (first, third)
```
وتمتدّ هذه التقنية بالطريقة نفسها إلى الدوال الأكبر:

```anchor firstThirdFifthSeventInfixExcept
def firstThirdFifthSeventh (xs : List α) : Except String (α × α × α × α) :=
  get xs 0 ~~> fun first =>
  get xs 2 ~~> fun third =>
  get xs 4 ~~> fun fifth =>
  get xs 6 ~~> fun seventh =>
  ok (first, third, fifth, seventh)
```

:::

## {term "logging"}[التسجيل]
%%%
tag := "logging"
file := "logging"
%%%

:::paragraph
يكون العدد زوجيًا إذا كانت قسمته على 2 لا تترك باقيًا:
```anchor isEven
def isEven (i : Int) : Bool :=
  i % 2 == 0
```
تحسب الدالة {anchorName sumAndFindEvensDirect}`sumAndFindEvens` مجموع قائمة مع تذكّر الأعداد الزوجية التي تصادفها في الطريق:
```anchor sumAndFindEvensDirect
def sumAndFindEvens : List Int → List Int × Int
  | [] => ([], 0)
  | i :: is =>
    let (moreEven, sum) := sumAndFindEvens is
    (if isEven i then i :: moreEven else moreEven, sum + i)
```
:::

:::paragraph
هذه الدالة مثال مبسّط لنمط شائع.
فكثير من البرامج تحتاج إلى اجتياز {term "data structure"}[بنية بيانات] مرة واحدة، مع حساب نتيجة رئيسية وتجميع نوع من النتائج الإضافية الثانوية في الوقت نفسه.
ومن أمثلة ذلك التسجيل: فالبرنامج الذي هو {term "IO action"}[إجراء] {moduleName}`IO` يستطيع دائمًا أن يسجّل في ملف على القرص، لكن لأن القرص يقع خارج العالم الرياضي لدوال Lean، يصبح إثبات أشياء عن السجلات المبنيّة على {moduleName}`IO` أصعب بكثير.
ومثال آخر دالةٌ تحسب مجموع كل العُقد في شجرة باجتياز {term "inorder traversal"}[بالترتيب الأوسط]، مع تسجيل كل عقدة تُزار في الوقت نفسه:

```anchor inorderSum
def inorderSum : BinTree Int → List Int × Int
  | BinTree.leaf => ([], 0)
  | BinTree.branch l x r =>
    let (leftVisited, leftSum) := inorderSum l
    let (hereVisited, hereSum) := ([x], x)
    let (rightVisited, rightSum) := inorderSum r
    (leftVisited ++ hereVisited ++ rightVisited,
     leftSum + hereSum + rightSum)
```
:::

لكلٍّ من {anchorName sumAndFindEvensDirect}`sumAndFindEvens` و{anchorName inorderSum}`inorderSum` بنية متكرّرة مشتركة.
فكل خطوة حساب تُرجع زوجًا يتألّف من قائمة بالبيانات المحفوظة مع النتيجة الأساسية.
ثم تُلحق القوائم، وتُحسب النتيجة الأساسية وتُقرن بالقوائم الملحقة.
وتصبح البنية المشتركة أوضح بإعادة كتابة صغيرة لـ {anchorName sumAndFindEvensDirectish}`sumAndFindEvens` تفصل بوضوح أكبر بين أمرَي حفظ الأعداد الزوجية وحساب المجموع:

```anchor sumAndFindEvensDirectish
def sumAndFindEvens : List Int → List Int × Int
  | [] => ([], 0)
  | i :: is =>
    let (moreEven, sum) := sumAndFindEvens is
    let (evenHere, ()) := (if isEven i then [i] else [], ())
    (evenHere ++ moreEven, sum + i)
```

ومن أجل الوضوح، يمكن إعطاء الزوج المؤلّف من نتيجة مجمَّعة مع قيمة اسمًا خاصًا به:

```anchor WithLog
structure WithLog (logged : Type) (α : Type) where
  log : List logged
  val : α
```
وبالمثل، يمكن استخراج عملية حفظ قائمة من النتائج المجمَّعة مع تمرير قيمة إلى الخطوة التالية من الحساب إلى دالة مساعدة، اسمها مرة أخرى {anchorName andThenWithLog}`andThen`:

```anchor andThenWithLog
def andThen (result : WithLog α β) (next : β → WithLog α γ) : WithLog α γ :=
  let {log := thisOut, val := thisRes} := result
  let {log := nextOut, val := nextRes} := next thisRes
  {log := thisOut ++ nextOut, val := nextRes}
```
في حالة الأخطاء، تمثّل {anchorName okWithLog}`ok` عملية تنجح دائمًا.
أما هنا، فهي عملية تُرجع قيمة ببساطة دون تسجيل أي شيء:

```anchor okWithLog
def ok (x : β) : WithLog α β := {log := [], val := x}
```
وكما يوفّر {anchorName Except}`Except` إمكانية {anchorName failExcept}`fail`، ينبغي أن يسمح {anchorName WithLog}`WithLog` بإضافة عناصر إلى سجلّ.
وليس لذلك قيمة إرجاع مثيرة للاهتمام مرتبطة به، لذا فهو يُرجع {anchorName save}`Unit`:

```anchor save
def save (data : α) : WithLog α Unit :=
  {log := [data], val := ()}
```

يمكن استعمال {anchorName WithLog}`WithLog` و{anchorName andThenWithLog}`andThen` و{anchorName okWithLog}`ok` و{anchorName save}`save` للفصل بين أمر التسجيل وأمر الجمع في كلا البرنامجين:

```anchor sumAndFindEvensAndThen
def sumAndFindEvens : List Int → WithLog Int Int
  | [] => ok 0
  | i :: is =>
    andThen (if isEven i then save i else ok ()) fun () =>
    andThen (sumAndFindEvens is) fun sum =>
    ok (i + sum)
```

```anchor inorderSumAndThen
def inorderSum : BinTree Int → WithLog Int Int
  | BinTree.leaf => ok 0
  | BinTree.branch l x r =>
    andThen (inorderSum l) fun leftSum =>
    andThen (save x) fun () =>
    andThen (inorderSum r) fun rightSum =>
    ok (leftSum + x + rightSum)
```
ومرة أخرى، يساعد المؤثِّر الوسطي على تركيز الانتباه على الخطوات الصحيحة:

```anchor infixAndThenLog
infixl:55 " ~~> " => andThen
```

```anchor withInfixLogging
def sumAndFindEvens : List Int → WithLog Int Int
  | [] => ok 0
  | i :: is =>
    (if isEven i then save i else ok ()) ~~> fun () =>
    sumAndFindEvens is ~~> fun sum =>
    ok (i + sum)

def inorderSum : BinTree Int → WithLog Int Int
  | BinTree.leaf => ok 0
  | BinTree.branch l x r =>
    inorderSum l ~~> fun leftSum =>
    save x ~~> fun () =>
    inorderSum r ~~> fun rightSum =>
    ok (leftSum + x + rightSum)
```

## ترقيم عُقد {term "tree"}[الشجرة]
%%%
tag := "numbering-tree-nodes"
file := "numbering-tree-nodes"
%%%

{deftech (key := "inorder numbering")}_الترقيم بالترتيب الأوسط_ (inorder numbering) لشجرة يربط كل نقطة بيانات في الشجرة بالخطوة التي ستُزار فيها في اجتياز الشجرة بالترتيب الأوسط.
فمثلًا، لننظر في {anchorName aTree}`aTree`:

```anchor aTree
open BinTree in
def aTree :=
  branch
    (branch
       (branch leaf "a" (branch leaf "b" leaf))
       "c"
       leaf)
    "d"
    (branch leaf "e" leaf)
```
وترقيمها بالترتيب الأوسط هو:
```anchorInfo numberATree
BinTree.branch
  (BinTree.branch
    (BinTree.branch (BinTree.leaf) (0, "a") (BinTree.branch (BinTree.leaf) (1, "b") (BinTree.leaf)))
    (2, "c")
    (BinTree.leaf))
  (3, "d")
  (BinTree.branch (BinTree.leaf) (4, "e") (BinTree.leaf))
```

:::paragraph
أكثر ما تُعالَج به الأشجار طبيعيةً هو {term "recursive function"}[الدوال العودية]، لكن النمط المعتاد {term "recursion"}[للعودية] على الأشجار يجعل حساب الترقيم بالترتيب الأوسط صعبًا.
وذلك لأن أعلى عدد أُسند في أي مكان من الشجرة الفرعية اليسرى يُستعمل لتحديد ترقيم قيمة بيانات العقدة، ثم مرة أخرى لتحديد نقطة البداية لترقيم الشجرة الفرعية اليمنى.
وفي لغة {term "imperative"}[أمرية]، يمكن الالتفاف على هذه المسألة باستعمال {term "mutable variable"}[متغيّر قابل للتغيير] يحتوي على العدد التالي المراد إسناده.
ويحسب برنامج Python الآتي ترقيمًا بالترتيب الأوسط باستعمال متغيّر قابل للتغيير:
```includePython "../examples/inorder_python/inordernumbering.py" (anchor := code)
class Branch:
    def __init__(self, value, left=None, right=None):
        self.left = left
        self.value = value
        self.right = right
    def __repr__(self):
        return f'Branch({self.value!r}, left={self.left!r}, right={self.right!r})'

def number(tree):
    num = 0
    def helper(t):
        nonlocal num
        if t is None:
            return None
        else:
            new_left = helper(t.left)
            new_value = (num, t.value)
            num += 1
            new_right = helper(t.right)
            return Branch(left=new_left, value=new_value, right=new_right)

    return helper(tree)
```
ترقيم المكافئ في Python لـ {anchorName aTree}`aTree` هو:
```includePython "../examples/inorder_python/inordernumbering.py" (anchor := a_tree)
a_tree = Branch("d",
                left=Branch("c",
                            left=Branch("a", left=None, right=Branch("b")),
                            right=None),
                right=Branch("e"))
```
وترقيمها هو:
```command inorderpy "inorder_python" (prompt := ">>> ") (show := "number(a_tree)")
python3 inordernumbering.py
```
```commandOut inorderpy "python3 inordernumbering.py"
Branch((3, 'd'), left=Branch((2, 'c'), left=Branch((0, 'a'), left=None, right=Branch((1, 'b'), left=None, right=None)), right=None), right=Branch((4, 'e'), left=None, right=None))
```
:::


ومع أنه ليس في Lean متغيّرات قابلة للتغيير، فهناك طريقة للالتفاف على ذلك.
فمن وجهة نظر بقية العالم، يمكن التفكير في المتغيّر القابل للتغيير على أن له جانبين مهمّين: قيمته حين تُستدعى الدالة، وقيمته حين تعود الدالة.
وبعبارة أخرى، يمكن النظر إلى الدالة التي تستعمل متغيّرًا قابلًا للتغيير على أنها دالة تأخذ القيمة الابتدائية للمتغيّر وسيطًا، وتُرجع زوجًا من القيمة النهائية للمتغيّر ونتيجة الدالة.
ثم يمكن تمرير هذه القيمة النهائية وسيطًا إلى الخطوة التالية.

:::paragraph
وكما يستعمل مثال Python دالة خارجية تُنشئ متغيّرًا قابلًا للتغيير ودالة مساعدة داخلية تغيّر المتغيّر، تستعمل نسخة Lean من الدالة دالة خارجية توفّر القيمة الابتدائية للمتغيّر وتُرجع صراحةً نتيجة الدالة، مع دالة مساعدة داخلية تمرّر قيمة المتغيّر في أثناء حساب الشجرة المرقَّمة:

```anchor numberDirect
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper (n : Nat) : BinTree α → (Nat × BinTree (Nat × α))
    | BinTree.leaf => (n, BinTree.leaf)
    | BinTree.branch left x right =>
      let (k, numberedLeft) := helper n left
      let (i, numberedRight) := helper (k + 1) right
      (i, BinTree.branch numberedLeft (k, x) numberedRight)
  (helper 0 t).snd
```
وهذه الشفرة، مثل شفرة {anchorName first}`Option` التي تنشر {moduleName}`none`، وشفرة {anchorName exceptNames}`Except` التي تنشر {anchorName exceptNames (show := error)}`Except.error`، وشفرة {moduleName}`WithLog` التي تجمّع السجلّ، تخلط بين أمرين: نشر قيمة العدّاد، واجتياز الشجرة فعلًا لإيجاد النتيجة.
وكما في تلك الحالات، يمكن تعريف دالة مساعدة {anchorName andThenState}`andThen` لنشر {term "state"}[الحالة] من خطوة حساب إلى أخرى.
والخطوة الأولى إعطاء اسم لنمط أخذ حالة دخل وسيطًا وإرجاع حالة خرج مع قيمة:

```anchor State
def State (σ : Type) (α : Type) : Type :=
  σ → (σ × α)
```
:::

:::paragraph
في حالة {anchorName State}`State`، تكون {anchorName okState}`ok` دالة تُرجع حالة الدخل دون تغيير، مع القيمة المعطاة:
```anchor okState
def ok (x : α) : State σ α :=
  fun s => (s, x)
```
:::

:::paragraph
عند العمل مع متغيّر قابل للتغيير، هناك عمليتان أساسيتان: قراءة القيمة، واستبدال قيمة جديدة بها.
وتتمّ قراءة القيمة الحالية بدالة تضع حالة الدخل دون تعديل في حالة الخرج، وتضعها أيضًا في حقل القيمة:
```anchor get
def get : State σ σ :=
  fun s => (s, s)
```
وكتابة قيمة جديدة تتمثّل في تجاهل حالة الدخل، ووضع القيمة الجديدة المعطاة في حالة الخرج:
```anchor set
def set (s : σ) : State σ Unit :=
  fun _ => (s, ())
```
:::

:::paragraph
وأخيرًا، يمكن تسلسل حسابين يستعملان الحالة بإيجاد حالة الخرج وقيمة الإرجاع للدالة الأولى كلتيهما، ثم تمريرهما كلتيهما إلى الدالة التالية:

```anchor andThenState
def andThen (first : State σ α) (next : α → State σ β) : State σ β :=
  fun s =>
    let (s', x) := first s
    next x s'

infixl:55 " ~~> " => andThen
```
:::

:::paragraph
وباستعمال {anchorName State}`State` ودوالها المساعدة، يمكن محاكاة الحالة المحلية القابلة للتغيير:

```anchor numberMonadicish
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => ok BinTree.leaf
    | BinTree.branch left x right =>
      helper left ~~> fun numberedLeft =>
      get ~~> fun n =>
      set (n + 1) ~~> fun () =>
      helper right ~~> fun numberedRight =>
      ok (BinTree.branch numberedLeft (n, x) numberedRight)
  (helper t 0).snd
```
ولأن {anchorName State}`State` لا تحاكي إلا متغيّرًا محليًا واحدًا، فلا حاجة بـ {anchorName get}`get` و{anchorName set}`set` إلى الإشارة إلى أي اسم متغيّر معيّن.
:::

## {term "monad"}[المونادات]: نمط تصميم دالي
%%%
tag := "monad-as-design-pattern"
file := "monad-as-design-pattern"
%%%

تألّف كلٌّ من هذه الأمثلة مما يأتي:
 * نوع {term "polymorphic type"}[متعدد الأشكال]، مثل {anchorName first}`Option` أو {anchorTerm okExcept}`Except ε` أو {anchorTerm save}`WithLog α` أو {anchorTerm andThenState}`State σ`
 * مؤثِّر {lit}`andThen` يتولّى جانبًا متكرّرًا من تسلسل البرامج التي لها هذا النوع
 * مؤثِّر {lit}`ok` هو (بمعنى ما) أكثر الطرق إملالًا لاستعمال النوع
 * مجموعة من العمليات الأخرى، مثل {moduleName}`none` و{anchorName failExcept}`fail` و{anchorName save}`save` و{anchorName get}`get`، تسمّي طرقًا لاستعمال النوع

يُسمّى هذا الأسلوب من واجهات البرمجة {deftech (key := "monad")}_موناد_ (monad).
ومع أن فكرة المونادات مشتقّة من فرع من الرياضيات يُسمّى {term "category theory"}[نظرية الفئات]، فلا حاجة إلى أي فهم لنظرية الفئات من أجل استعمالها في البرمجة.
والفكرة الأساسية للمونادات أن كل موناد يرمّز نوعًا معيّنًا من {term "side effect"}[الآثار الجانبية] باستعمال الأدوات التي توفّرها لغة Lean الدالية النقية.
فمثلًا، يمثّل {anchorName first}`Option` البرامج التي يمكن أن تفشل بإرجاع {moduleName}`none`، ويمثّل {moduleName}`Except` البرامج التي يمكن أن ترمي استثناءات، ويمثّل {moduleName}`WithLog` البرامج التي تجمّع سجلًّا في أثناء تشغيلها، ويمثّل {anchorName State}`State` البرامج ذات المتغيّر الوحيد القابل للتغيير.

{include 1 FPLean.Monads.Class}

{include 1 FPLean.Monads.Arithmetic}

{include 1 FPLean.Monads.Do}

{include 1 FPLean.Monads.IO}

{include 1 FPLean.Monads.Conveniences}

{include 1 FPLean.Monads.Summary}
