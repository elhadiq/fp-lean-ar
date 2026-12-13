module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Class"

#doc (Manual) "مثال: الحساب في {term \"monad\"}[المونادات]" =>
%%%
tag := "monads-arithmetic-example"
file := "monads-arithmetic-example"
%%%

المونادات طريقة لترميز البرامج ذات {term "side effect"}[الآثار الجانبية] في لغة لا تملكها.
وقد يسهل أن يُقرأ هذا على أنه نوع من الاعتراف بأن البرامج الدالية النقية ينقصها شيء مهمّ، مما يضطرّ المبرمجين إلى تخطّي العقبات لمجرد كتابة برنامج عادي.
لكن مع أن استعمال {term "API"}[واجهة البرمجة] {moduleName}`Monad` يفرض كلفة نحوية على البرنامج، فإنه يجلب فائدتين مهمّتين:
 1. يجب أن تكون البرامج صادقة في أنواعها بشأن {term "effect"}[الآثار] التي تستعملها. فنظرة سريعة إلى {term "type signature"}[بصمة النوع] تصف _كل_ ما يستطيع البرنامج فعله، لا مجرد ما يقبله وما يُرجعه.
 2. لا توفّر كل اللغات الآثار نفسها. فمثلًا، بعض اللغات فقط فيها {term "exception"}[استثناءات]. ولغات أخرى فيها آثار فريدة غريبة، مثل [البحث على قيم متعددة في Icon](https://www2.cs.arizona.edu/icon/) و{term "continuation"}[الاستمراريات] في Scheme أو Ruby. ولأن المونادات تستطيع ترميز _أي_ أثر، يستطيع المبرمجون اختيار الآثار الأنسب لتطبيق معيّن، بدلًا من التقيّد بما وفّره مطوّرو اللغة.

ومن أمثلة البرامج التي يمكن أن يكون لها معنى في مونادات متنوّعة مقيِّمٌ للتعابير الحسابية.

# التعابير الحسابية
%%%
tag := "monads-arithmetic-example-expr"
file := "monads-arithmetic-example-expr"
%%%

:::paragraph
التعبير الحسابي إما عدد صحيح {term "literal"}[حرفي] وإما مؤثِّر ثنائي أولي مطبَّق على تعبيرين. والمؤثِّرات هي الجمع والطرح والضرب والقسمة:

```anchor ExprArith
inductive Expr (op : Type) where
  | const : Int → Expr op
  | prim : op → Expr op → Expr op → Expr op


inductive Arith where
  | plus
  | minus
  | times
  | div
```
:::

:::paragraph
يُمثَّل التعبير {lit}`2 + 3` كما يأتي:

```anchor twoPlusThree
open Expr in
open Arith in
def twoPlusThree : Expr Arith :=
  prim plus (const 2) (const 3)
```
ويُمثَّل {lit}`14 / (45 - 5 * 9)` كما يأتي:
```anchor exampleArithExpr
open Expr in
open Arith in
def fourteenDivided : Expr Arith :=
  prim div (const 14)
    (prim minus (const 45)
      (prim times (const 5)
        (const 9)))
```
:::

# {term "evaluation"}[تقييم] {term "expression"}[التعابير]
%%%
tag := "monads-arithmetic-example-eval"
file := "monads-arithmetic-example-eval"
%%%

:::paragraph
لأن التعابير تتضمّن القسمة، والقسمة على الصفر غير معرَّفة، فقد يفشل التقييم.
ومن طرق تمثيل الفشل استعمال {anchorName evaluateOptionCommingled}`Option`:

```anchor evaluateOptionCommingled
def evaluateOption : Expr Arith → Option Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateOption e1 >>= fun v1 =>
    evaluateOption e2 >>= fun v2 =>
    match p with
    | Arith.plus => pure (v1 + v2)
    | Arith.minus => pure (v1 - v2)
    | Arith.times => pure (v1 * v2)
    | Arith.div => if v2 == 0 then none else pure (v1 / v2)
```
:::

:::paragraph
يستعمل هذا التعريف المثيل {anchorTerm MonadOptionExcept}`Monad Option` لنشر حالات الفشل الناتجة عن تقييم كلا فرعَي المؤثِّر الثنائي.
لكن الدالة تخلط بين أمرين: تقييم {term "subexpression"}[التعابير الجزئية]، وتطبيق مؤثِّر ثنائي على النتائج.
ويمكن تحسينها بتقسيمها إلى دالتين:

```anchor evaluateOptionSplit
def applyPrim : Arith → Int → Int → Option Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y => if y == 0 then none else pure (x / y)

def evaluateOption : Expr Arith → Option Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateOption e1 >>= fun v1 =>
    evaluateOption e2 >>= fun v2 =>
    applyPrim p v1 v2
```
:::

:::paragraph
تشغيل {anchorTerm fourteenDivOption}`#eval evaluateOption fourteenDivided` ينتج {anchorInfo fourteenDivOption}`none`، كما هو متوقَّع، لكنها ليست رسالة خطأ مفيدة جدًا.
ولأن الشفرة كُتبت باستعمال {lit}`>>=` بدلًا من معالجة المُنشئ {anchorName MonadOptionExcept}`none` صراحةً، لا يلزم إلا تعديل صغير لجعلها توفّر رسالة خطأ عند الفشل:

```anchor evaluateExcept
def applyPrim : Arith → Int → Int → Except String Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y =>
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def evaluateExcept : Expr Arith → Except String Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateExcept e1 >>= fun v1 =>
    evaluateExcept e2 >>= fun v2 =>
    applyPrim p v1 v2
```
الفرق الوحيد أن بصمة النوع تذكر {anchorTerm evaluateExcept}`Except String` بدلًا من {anchorName Names}`Option`، وأن حالة الفشل تستعمل {anchorName evaluateExcept}`Except.error` بدلًا من {anchorName evaluateM}`none`.
وبجعل المقيِّم متعدد الأشكال على المونادة التي يعمل فيها وتمرير {anchorName evaluateM}`applyPrim` إليه {term "argument"}[وسيطًا]، يصبح مقيِّم واحد قادرًا على كلا شكلَي الإبلاغ عن الأخطاء:

```anchor evaluateM
def applyPrimOption : Arith → Int → Int → Option Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y =>
    if y == 0 then
      none
    else pure (x / y)

def applyPrimExcept : Arith → Int → Int → Except String Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y =>
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def evaluateM [Monad m]
    (applyPrim : Arith → Int → Int → m Int) :
    Expr Arith → m Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateM applyPrim e1 >>= fun v1 =>
    evaluateM applyPrim e2 >>= fun v2 =>
    applyPrim p v1 v2
```
:::

واستعماله مع {anchorName evaluateMOption}`applyPrimOption` يعمل تمامًا مثل المقيِّم الأول:
```anchor evaluateMOption
#eval evaluateM applyPrimOption fourteenDivided
```
```anchorInfo evaluateMOption
none
```
وبالمثل، استعماله مع {anchorName evaluateMExcept}`applyPrimExcept` يعمل تمامًا مثل النسخة ذات رسائل الخطأ:
```anchor evaluateMExcept
#eval evaluateM applyPrimExcept fourteenDivided
```
```anchorInfo evaluateMExcept
Except.error "Tried to divide 14 by zero"
```

:::paragraph
لا يزال من الممكن تحسين الشفرة.
فالدالتان {anchorName evaluateMOption}`applyPrimOption` و{anchorName evaluateMExcept}`applyPrimExcept` لا تختلفان إلا في معالجتهما للقسمة، التي يمكن استخراجها إلى معامل آخر للمقيِّم:

```anchor evaluateMRefactored
def applyDivOption (x : Int) (y : Int) : Option Int :=
    if y == 0 then
      none
    else pure (x / y)

def applyDivExcept (x : Int) (y : Int) : Except String Int :=
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def applyPrim [Monad m]
    (applyDiv : Int → Int → m Int) :
    Arith → Int → Int → m Int
  | Arith.plus, x, y => pure (x + y)
  | Arith.minus, x, y => pure (x - y)
  | Arith.times, x, y => pure (x * y)
  | Arith.div, x, y => applyDiv x y

def evaluateM [Monad m]
    (applyDiv : Int → Int → m Int) :
    Expr Arith → m Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateM applyDiv e1 >>= fun v1 =>
    evaluateM applyDiv e2 >>= fun v2 =>
    applyPrim applyDiv p v1 v2
```

في هذه الشفرة المُعاد هيكلتها، صار واضحًا تمامًا أن مسارَي الشفرة لا يختلفان إلا في معالجتهما للفشل.
:::

# {term "effect"}[آثار] أخرى
%%%
tag := "monads-arithmetic-example-effects"
file := "monads-arithmetic-example-effects"
%%%

ليس الفشل والاستثناءات النوعين الوحيدين من الآثار التي قد تكون مثيرة للاهتمام عند العمل مع مقيِّم.
فمع أن الأثر الجانبي الوحيد للقسمة هو الفشل، فإن إضافة مؤثِّرات أولية أخرى إلى التعابير تجعل من الممكن التعبير عن آثار أخرى.

الخطوة الأولى إعادة هيكلة إضافية، باستخراج القسمة من نوع بيانات المؤثِّرات الأولية:

```anchor PrimCanFail
inductive Prim (special : Type) where
  | plus
  | minus
  | times
  | other : special → Prim special

inductive CanFail where
  | div
```
يوحي الاسم {anchorName PrimCanFail}`CanFail` بأن الأثر الذي تُدخله القسمة هو الفشل المحتمل.

والخطوة الثانية توسيع نطاق الوسيط الذي يعالج القسمة في {anchorName evaluateMMorePoly}`evaluateM` بحيث يستطيع معالجة أي مؤثِّر خاص:

```anchor evaluateMMorePoly
def divOption : CanFail → Int → Int → Option Int
  | CanFail.div, x, y => if y == 0 then none else pure (x / y)

def divExcept : CanFail → Int → Int → Except String Int
  | CanFail.div, x, y =>
    if y == 0 then
      Except.error s!"Tried to divide {x} by zero"
    else pure (x / y)

def applyPrim [Monad m]
    (applySpecial : special → Int → Int → m Int) :
    Prim special → Int → Int → m Int
  | Prim.plus, x, y => pure (x + y)
  | Prim.minus, x, y => pure (x - y)
  | Prim.times, x, y => pure (x * y)
  | Prim.other op, x, y => applySpecial op x y

def evaluateM [Monad m]
    (applySpecial : special → Int → Int → m Int) :
    Expr (Prim special) → m Int
  | Expr.const i => pure i
  | Expr.prim p e1 e2 =>
    evaluateM applySpecial e1 >>= fun v1 =>
    evaluateM applySpecial e2 >>= fun v2 =>
    applyPrim applySpecial p v1 v2
```

## بلا آثار
%%%
tag := "monads-arithmetic-example-no-effects"
file := "monads-arithmetic-example-no-effects"
%%%

ليس للنوع {anchorName applyEmpty}`Empty` أي {term "constructor"}[مُنشئات]، ومن ثَمّ ليس له قيم، مثل النوع {Kotlin}`Nothing` في Scala أو Kotlin.
وفي Scala وKotlin، يمكن أن يمثّل {Kotlin}`Nothing` حسابات لا تُرجع نتيجة أبدًا، مثل الدوال التي توقف البرنامج قسرًا، أو ترمي استثناءات، أو تقع دائمًا في {term "infinite loop"}[حلقات لانهائية].
والوسيط من النوع {Kotlin}`Nothing` لدالة أو طريقة يدلّ على شفرة ميتة، لأنه لن توجد أبدًا قيمة وسيط مناسبة.
لا يدعم Lean الحلقات اللانهائية ولا الاستثناءات، لكن {anchorName applyEmpty}`Empty` لا يزال مفيدًا بوصفه دلالة {term "type system"}[لنظام الأنواع] على أن دالة لا يمكن استدعاؤها.
واستعمال الصياغة {anchorTerm nomatch}`nomatch E` حين يكون {anchorName nomatch}`E` تعبيرًا ليس لنوعه مُنشئات يدلّ Lean على أن التعبير الحالي لا يلزمه إرجاع نتيجة، لأنه لا يمكن أن يكون قد استُدعي أصلًا.

واستعمال {anchorName applyEmpty}`Empty` معاملًا لـ {anchorName PrimCanFail}`Prim` يدلّ على أنه لا توجد حالات إضافية غير {anchorName evaluateMMorePoly}`Prim.plus` و{anchorName evaluateMMorePoly}`Prim.minus` و{anchorName evaluateMMorePoly}`Prim.times`، لأنه يستحيل الإتيان بقيمة من النوع {anchorName nomatch}`Empty` لوضعها في المُنشئ {anchorName evaluateMMorePoly}`Prim.other`.
ولأن الدالة التي تطبّق مؤثِّرًا من النوع {anchorName nomatch}`Empty` على عددين صحيحين لا يمكن استدعاؤها أبدًا، فلا يلزمها إرجاع نتيجة.
ومن ثَمّ، يمكن استعمالها في _أي_ موناد:

```anchor applyEmpty
def applyEmpty [Monad m] (op : Empty) (_ : Int) (_ : Int) : m Int :=
  nomatch op
```
ويمكن استعمال هذا مع {anchorName evalId}`Id`، موناد الهوية، لتقييم التعابير التي ليس لها أي آثار على الإطلاق:
```anchor evalId
open Expr Prim in
#eval evaluateM (m := Id) applyEmpty (prim plus (const 5) (const (-14)))
```
```anchorInfo evalId
-9
```

## البحث غير الحتمي
%%%
tag := "nondeterministic-search"
file := "nondeterministic-search"
%%%

بدلًا من مجرد الفشل عند مصادفة القسمة على الصفر، سيكون من المعقول أيضًا {term "backtracking"}[التراجع] وتجربة مُدخَل مختلف.
وبمعلومية الموناد المناسب، تستطيع {anchorName evalId}`evaluateM` نفسها تمامًا إجراء بحث غير حتمي عن _مجموعة_ من الإجابات التي لا تؤدّي إلى الفشل.
وهذا يتطلّب، إلى جانب القسمة، وسيلة لتحديد اختيار بين النتائج.
ومن طرق ذلك إضافة دالة {lit}`choose` إلى لغة التعابير توجّه المقيِّم إلى اختيار أيٍّ من وسيطَيها في أثناء البحث عن نتائج غير فاشلة.

نتيجة المقيِّم الآن {term "multiset"}[مجموعة متعدّدة] من القيم، بدلًا من قيمة واحدة.
وقواعد التقييم إلى مجموعة متعدّدة هي:
 * الثوابت $`n` تُقيَّم إلى مجموعات أحادية $`\{n\}`.
 * المؤثِّرات الحسابية غير القسمة تُستدعى على كل زوج من {term "Cartesian product"}[الجداء الديكارتي] للمؤثِّرات، فيُقيَّم $`X + Y` إلى $`\{ x + y \mid x ∈ X, y ∈ Y \}`.
 * القسمة $`X / Y` تُقيَّم إلى $`\{ x / y \mid x ∈ X, y ∈ Y, y ≠ 0\}`. وبعبارة أخرى، تُستبعد كل قيم $`0` في $`Y`.
 * الاختيار $`\mathrm{choose}(x, y)` يُقيَّم إلى $`\{ x, y \}`.

فمثلًا، يُقيَّم $`1 + \mathrm{choose}(2, 5)` إلى $`\{ 3, 6 \}`، ويُقيَّم $`1 + 2 / 0` إلى $`\{\}`، ويُقيَّم $`90 / (\mathrm{choose}(-5, 5) + 5)` إلى $`\{ 9 \}`.
واستعمال المجموعات المتعدّدة بدلًا من المجموعات الحقيقية يبسّط الشفرة بإزالة الحاجة إلى فحص تفرّد العناصر.

:::paragraph
الموناد الذي يمثّل هذا الأثر غير الحتمي يجب أن يستطيع تمثيل حالة لا توجد فيها إجابات، وحالة توجد فيها إجابة واحدة على الأقل مع أي إجابات متبقّية:

```anchor Many (module := Examples.Monads.Many)
inductive Many (α : Type) where
  | none : Many α
  | more : α → (Unit → Many α) → Many α
```
يبدو نوع البيانات هذا شبيهًا جدًا بـ {anchorName fromList (module:=Examples.Monads.Many)}`List`.
والفرق أنه حيث يخزّن {anchorName etc}`List.cons` بقية القائمة، يخزّن {anchorName Many (module:=Examples.Monads.Many)}`more` دالة ينبغي أن تحسب القيم المتبقّية عند الطلب.
وهذا يعني أن مستهلك {anchorName Many (module:=Examples.Monads.Many)}`Many` يستطيع إيقاف البحث حين يُعثر على عدد ما من النتائج.
:::

:::paragraph
تُمثَّل النتيجة الواحدة بمُنشئ {anchorName Many (module:=Examples.Monads.Many)}`more` لا يُرجع أي نتائج أخرى:

```anchor one (module := Examples.Monads.Many)
def Many.one (x : α) : Many α := Many.more x (fun () => Many.none)
```
:::

:::paragraph
يمكن حساب {term "union"}[اتحاد] مجموعتين متعدّدتين من النتائج بفحص ما إذا كانت المجموعة المتعدّدة الأولى فارغة.
فإن كانت كذلك، فالمجموعة المتعدّدة الثانية هي الاتحاد.
وإن لم تكن، فالاتحاد يتألّف من العنصر الأول للمجموعة المتعدّدة الأولى متبوعًا باتحاد بقية المجموعة المتعدّدة الأولى مع المجموعة المتعدّدة الثانية:

```anchor union (module := Examples.Monads.Many)
def Many.union : Many α → Many α → Many α
  | Many.none, ys => ys
  | Many.more x xs, ys => Many.more x (fun () => union (xs ()) ys)
```
:::

:::paragraph
قد يكون من المريح بدء عملية بحث بقائمة من القيم.
تحوّل {anchorName fromList (module:=Examples.Monads.Many)}`Many.fromList` قائمة إلى مجموعة متعدّدة من النتائج:

```anchor fromList (module := Examples.Monads.Many)
def Many.fromList : List α → Many α
  | [] => Many.none
  | x :: xs => Many.more x (fun () => fromList xs)
```

وبالمثل، بعد تحديد بحث، قد يكون من المريح استخراج عدد من القيم، أو كل القيم:

```anchor take (module := Examples.Monads.Many)
def Many.take : Nat → Many α → List α
  | 0, _ => []
  | _ + 1, Many.none => []
  | n + 1, Many.more x xs => x :: (xs ()).take n

def Many.takeAll : Many α → List α
  | Many.none => []
  | Many.more x xs => x :: (xs ()).takeAll
```
:::

يتطلّب مثيل {anchorTerm MonadMany (module:=Examples.Monads.Many)}`Monad Many` مؤثِّر {anchorName MonadContract}`bind`.
وفي البحث غير الحتمي، يتمثّل تسلسل عمليتين في أخذ كل الاحتمالات من الخطوة الأولى وتشغيل بقية البرنامج على كلٍّ منها، وأخذ اتحاد النتائج.
وبعبارة أخرى، إذا أرجعت الخطوة الأولى ثلاث إجابات محتملة، فيلزم تجربة الخطوة الثانية من أجل الثلاث كلها.
ولأن الخطوة الثانية تستطيع إرجاع أي عدد من الإجابات لكل مُدخَل، فإن أخذ اتحادها يمثّل فضاء البحث كله.

```anchor bind (module := Examples.Monads.Many)
def Many.bind : Many α → (α → Many β) → Many β
  | Many.none, _ =>
    Many.none
  | Many.more x xs, f =>
    (f x).union (bind (xs ()) f)
```

تلتزم {anchorName MonadMany (module:=Examples.Monads.Many)}`Many.one` و{anchorName MonadMany (module:=Examples.Monads.Many)}`Many.bind` بعقد الموناد.
وللتحقّق من أن {anchorTerm bindLeft (module:=Examples.Monads.Many)}`Many.bind (Many.one v) f` مثل {anchorTerm bindLeft (module:=Examples.Monads.Many)}`f v`، ابدأ بتقييم التعبير إلى أبعد حدّ ممكن:
```anchorEvalSteps bindLeft (module := Examples.Monads.Many)
Many.bind (Many.one v) f
===>
Many.bind (Many.more v (fun () => Many.none)) f
===>
(f v).union (Many.bind Many.none f)
===>
(f v).union Many.none
```
المجموعة المتعدّدة الفارغة {term "identity element"}[عنصر محايد] من اليمين لـ {anchorName union (module:=Examples.Monads.Many)}`union`، فالإجابة مكافئة لـ {anchorTerm bindLeft (module:=Examples.Monads.Many)}`f v`.
وللتحقّق من أن {anchorTerm bindOne (module:=Examples.Monads.Many)}`Many.bind v Many.one` مثل {anchorName bindOne (module:=Examples.Monads.Many)}`v`، لاحظ أن {anchorName bindOne (module:=Examples.Monads.Many)}`Many.bind` تأخذ اتحاد تطبيق {anchorName one (module:=Examples.Monads.Many)}`Many.one` على كل عنصر من {anchorName bindOne (module:=Examples.Monads.Many)}`v`.
وبعبارة أخرى، إذا كانت {anchorName bindOne (module:=Examples.Monads.Many)}`v` على الصورة {anchorTerm vSet (module:=Examples.Monads.Many)}`{v₁, v₂, v₃, …, vₙ}`، فإن {anchorTerm bindOne (module:=Examples.Monads.Many)}`Many.bind v Many.one` هو {anchorTerm vSets (module:=Examples.Monads.Many)}`{v₁} ∪ {v₂} ∪ {v₃} ∪ … ∪ {vₙ}`، وهو {anchorTerm vSet (module:=Examples.Monads.Many)}`{v₁, v₂, v₃, …, vₙ}`.

وأخيرًا، للتحقّق من أن {anchorName bind (module:=Examples.Monads.Many)}`Many.bind` تجميعية، تحقّق من أن {anchorTerm bindBindLeft (module:=Examples.Monads.Many)}`Many.bind (Many.bind v f) g` مثل {anchorTerm bindBindRight (module:=Examples.Monads.Many)}`Many.bind v (fun x => Many.bind (f x) g)`.
فإذا كانت {anchorName bindBindRight (module:=Examples.Monads.Many)}`v` على الصورة {anchorTerm vSet (module:=Examples.Monads.Many)}`{v₁, v₂, v₃, …, vₙ}`، فإن:
```anchorEvalSteps bindUnion (module := Examples.Monads.Many)
Many.bind v f
===>
f v₁ ∪ f v₂ ∪ f v₃ ∪ … ∪ f vₙ
```
مما يعني أن
```anchorEvalSteps bindBindLeft (module := Examples.Monads.Many)
Many.bind (Many.bind v f) g
===>
Many.bind (f v₁) g ∪
Many.bind (f v₂) g ∪
Many.bind (f v₃) g ∪
… ∪
Many.bind (f vₙ) g
```
وبالمثل،
```anchorEvalSteps bindBindRight (module := Examples.Monads.Many)
Many.bind v (fun x => Many.bind (f x) g)
===>
(fun x => Many.bind (f x) g) v₁ ∪
(fun x => Many.bind (f x) g) v₂ ∪
(fun x => Many.bind (f x) g) v₃ ∪
… ∪
(fun x => Many.bind (f x) g) vₙ
===>
Many.bind (f v₁) g ∪
Many.bind (f v₂) g ∪
Many.bind (f v₃) g ∪
… ∪
Many.bind (f vₙ) g
```
ومن ثَمّ، فالطرفان متساويان، إذن {anchorName bindAssoc (module:=Examples.Monads.Many)}`Many.bind` تجميعية.

ومثيل الموناد الناتج هو:

```anchor MonadMany (module := Examples.Monads.Many)
instance : Monad Many where
  pure := Many.one
  bind := Many.bind
```
ومثال على بحث يستعمل هذا الموناد يجد كل تركيبات الأعداد في قائمة التي مجموعها 15:

```anchor addsTo (module := Examples.Monads.Many)
def addsTo (goal : Nat) : List Nat → Many (List Nat)
  | [] =>
    if goal == 0 then
      pure []
    else
      Many.none
  | x :: xs =>
    if x > goal then
      addsTo goal xs
    else
      (addsTo goal xs).union
        (addsTo (goal - x) xs >>= fun answer =>
         pure (x :: answer))
```
عملية البحث عودية على القائمة.
والقائمة الفارغة بحث ناجح حين يكون الهدف {anchorTerm addsTo (module:=Examples.Monads.Many)}`0`؛ وإلا فإنه يفشل.
وحين تكون القائمة غير فارغة، هناك احتمالان: إما أن رأس القائمة أكبر من الهدف، وفي هذه الحالة لا يمكن أن يشارك في أي بحث ناجح، وإما أنه ليس كذلك، وفي هذه الحالة يمكنه المشاركة.
فإذا _لم_ يكن رأس القائمة مرشّحًا، ينتقل البحث إلى ذيل القائمة.
وإذا كان الرأس مرشّحًا، فهناك احتمالان يُدمجان بـ {anchorName union (module:=Examples.Monads.Many)}`Many.union`: إما أن الحلول التي يُعثر عليها تحتوي على الرأس، وإما أنها لا تحتوي عليه.
والحلول التي لا تحتوي على الرأس يُعثر عليها {term "recursive call"}[باستدعاء عودي] على الذيل، بينما تنتج الحلول التي تحتوي عليه من طرح الرأس من الهدف، ثم إلحاق الرأس بالحلول الناتجة عن الاستدعاء العودي.

تضمن الدالة المساعدة {anchorName printList (module:=Examples.Monads.Many)}`printList` عرض نتيجة واحدة في كل سطر:

```anchor printList (module := Examples.Monads.Many)
def printList [ToString α] : List α → IO Unit
  | [] => pure ()
  | x :: xs => do
    IO.println x
    printList xs
```
```anchor addsToFifteen (module := Examples.Monads.Many)
#eval printList (addsTo 15 [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]).takeAll
```
```anchorInfo addsToFifteen (module := Examples.Monads.Many)
[7, 8]
[6, 9]
[5, 10]
[4, 5, 6]
[3, 5, 7]
[3, 4, 8]
[2, 6, 7]
[2, 5, 8]
[2, 4, 9]
[2, 3, 10]
[2, 3, 4, 6]
[1, 6, 8]
[1, 5, 9]
[1, 4, 10]
[1, 3, 5, 6]
[1, 3, 4, 7]
[1, 2, 5, 7]
[1, 2, 4, 8]
[1, 2, 3, 9]
[1, 2, 3, 4, 5]
```

:::paragraph
بالعودة إلى المقيِّم الحسابي الذي ينتج مجموعات متعدّدة من النتائج، يمكن استعمال المؤثِّر {anchorName NeedsSearch}`choose` لاختيار قيمة اختيارًا غير حتمي، مع جعل القسمة على الصفر الاختيارات السابقة غير صالحة.

```anchor NeedsSearch
inductive NeedsSearch
  | div
  | choose

def applySearch : NeedsSearch → Int → Int → Many Int
  | NeedsSearch.choose, x, y =>
    Many.fromList [x, y]
  | NeedsSearch.div, x, y =>
    if y == 0 then
      Many.none
    else Many.one (x / y)
```
:::

:::paragraph
باستعمال هذه المؤثِّرات، يمكن تقييم الأمثلة السابقة:

```anchor opening
open Expr Prim NeedsSearch
```
```anchor searchA
#eval
  (evaluateM applySearch
    (prim plus (const 1)
      (prim (other choose) (const 2)
        (const 5)))).takeAll
```
```anchorInfo searchA
[3, 6]
```
```anchor searchB
#eval
  (evaluateM applySearch
    (prim plus (const 1)
      (prim (other div) (const 2)
        (const 0)))).takeAll
```
```anchorInfo searchB
[]
```
```anchor searchC
#eval
  (evaluateM applySearch
    (prim (other div) (const 90)
      (prim plus (prim (other choose) (const (-5)) (const 5))
        (const 5)))).takeAll
```
```anchorInfo searchC
[9]
```
:::

## {term "environment"}[البيئات] المخصَّصة
%%%
tag := "custom-environments"
file := "custom-environments"
%%%

يمكن جعل المقيِّم قابلًا للتوسيع من قِبل المستعمل بالسماح باستعمال السلاسل النصية مؤثِّرات، ثم توفير ربط من السلاسل النصية إلى دالة تنفّذها.
فمثلًا، يستطيع المستعملون توسيع المقيِّم بمؤثِّر باقي القسمة أو بمؤثِّر يُرجع أكبر وسيطَيه.
ويُسمّى الربط من أسماء الدوال إلى تنفيذات الدوال _بيئة_ (environment).

تحتاج البيئات إلى أن تُمرَّر في كل استدعاء عودي.
وفي البداية، قد يبدو أن {anchorName evaluateM}`evaluateM` تحتاج إلى وسيط إضافي يحمل البيئة، وأن هذا الوسيط ينبغي أن يُمرَّر إلى كل استدعاء عودي.
لكن تمرير وسيط على هذا النحو شكل آخر من أشكال الموناد، لذا فإن مثيل {anchorName evaluateM}`Monad` مناسبًا يسمح باستعمال المقيِّم دون تغيير.

يُسمّى استعمال الدوال مونادًا عادةً موناد _القارئ_ (reader).
وعند تقييم التعابير في موناد القارئ، تُستعمل القواعد الآتية:
 * الثوابت $`n` تُقيَّم إلى دوال ثابتة $`λ e . n`،
 * المؤثِّرات الحسابية تُقيَّم إلى دوال تمرّر وسائطها، فيُقيَّم $`f + g` إلى $`λ e . f(e) + g(e)`، و
 * المؤثِّرات المخصَّصة تُقيَّم إلى نتيجة تطبيق المؤثِّر المخصَّص على الوسائط، فيُقيَّم $`f \ \mathrm{OP}\ g` إلى
   $$`
     λ e .
     \begin{cases}
     h(f(e), g(e)) & \mathrm{if}\ e\ \mathrm{contains}\ (\mathrm{OP}, h) \\
     0 & \mathrm{otherwise}
     \end{cases}
   `
   حيث يؤدّي $`0` دور قيمة احتياطية في حال تطبيق مؤثِّر مجهول.

:::paragraph
لتعريف موناد القارئ في Lean، الخطوة الأولى تعريف النوع {anchorName Reader}`Reader` والأثر الذي يسمح للمستعملين بالحصول على البيئة:

```anchor Reader
def Reader (ρ : Type) (α : Type) : Type := ρ → α

def read : Reader ρ ρ := fun env => env
```
وبحسب العُرف، يُستعمل الحرف اليوناني {anchorName Reader}`ρ`، الذي يُنطق «رو»، للبيئات.
:::

:::paragraph
وكون الثوابت في التعابير الحسابية تُقيَّم إلى دوال ثابتة يوحي بأن التعريف المناسب لـ {anchorName IdMonad}`pure` من أجل {anchorName Reader}`Reader` هو دالة ثابتة:

```anchor ReaderPure
def Reader.pure (x : α) : Reader ρ α := fun _ => x
```
:::


ومن جهة أخرى، فإن {anchorName MonadContract}`bind` أصعب قليلًا.
نوعها {anchorTerm readerBindType}`Reader ρ α → (α → Reader ρ β) → Reader ρ β`.
وقد يكون هذا النوع أسهل فهمًا بفكّ تعريف {anchorName Reader}`Reader`، مما ينتج {anchorTerm readerBindTypeEval}`(ρ → α) → (α → ρ → β) → (ρ → β)`.
ينبغي أن تأخذ دالة تقبل بيئةً وسيطًا أول، بينما ينبغي أن يحوّل الوسيط الثاني نتيجة الدالة التي تقبل البيئة إلى دالة أخرى تقبل بيئة.
ونتيجة دمج هذين هي نفسها دالة، تنتظر بيئة.

من الممكن استعمال Lean تفاعليًا للحصول على مساعدة في كتابة هذه الدالة.
والخطوة الأولى كتابة الوسائط و{term "return type"}[نوع الإرجاع]، مع التصريح الشديد للحصول على أكبر قدر ممكن من المساعدة، مع شرطة سفلية مكان جسم التعريف:
```anchor readerbind0
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  _
```
يقدّم Lean رسالة تصف المتغيّرات المتاحة في النطاق، والنوع المتوقَّع للنتيجة.
والرمز {lit}`⊢`، المسمّى {deftech (key := "turnstile")}_الباب الدوّار_ (turnstile) لشبهه بمداخل مترو الأنفاق، يفصل المتغيّرات المحلية عن النوع المطلوب، وهو {anchorTerm readerbind0}`ρ → β` في هذه الرسالة:
```anchorError readerbind0
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
⊢ ρ → β
```

ولأن نوع الإرجاع دالة، فخطوة أولى جيدة هي إحاطة الشرطة السفلية بـ {kw}`fun`:
```anchor readerbind1
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => _
```
والرسالة الناتجة تُظهر الآن وسيط الدالة متغيّرًا محليًا:
```anchorError readerbind1
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ β
```

الشيء الوحيد في السياق الذي يستطيع إنتاج {anchorName readerbind2a}`β` هو {anchorName readerbind2a}`next`، وسيتطلّب وسيطين لفعل ذلك.
ويمكن أن يكون كل وسيط نفسه شرطة سفلية:
```anchor readerbind2a
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => next _ _
```
وللشرطتين السفليتين الرسالتان الآتيتان على الترتيب:
```anchorError readerbind2a
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ α
```
```anchorError readerbind2b
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ ρ
```

:::paragraph
بمعالجة الشرطة السفلية الأولى، لا شيء في السياق يستطيع إنتاج {anchorName readerbind3}`α` سوى شيء واحد، هو {anchorName readerbind3}`result`:
```anchor readerbind3
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => next (result _) _
```
والآن، للشرطتين السفليتين كلتيهما رسالة الخطأ نفسها:
```anchorError readerbind3
don't know how to synthesize placeholder
context:
ρ α β : Type
result : ρ → α
next : α → ρ → β
env : ρ
⊢ ρ
```
:::

:::paragraph
ولحسن الحظ، يمكن استبدال {anchorName readerbind4}`env` بالشرطتين السفليتين كلتيهما، مما ينتج:

```anchor readerbind4
def Reader.bind {ρ : Type} {α : Type} {β : Type}
  (result : ρ → α) (next : α → ρ → β) : ρ → β :=
  fun env => next (result env) env
```
:::

ويمكن الحصول على النسخة النهائية بالتراجع عن فكّ {anchorName Readerbind}`Reader` وتنظيف التفاصيل الصريحة:

```anchor Readerbind
def Reader.bind
    (result : Reader ρ α)
    (next : α → Reader ρ β) : Reader ρ β :=
  fun env => next (result env) env
```

ليس من الممكن دائمًا كتابة دوال صحيحة بمجرد «اتّباع الأنواع»، وفي ذلك خطر عدم فهم البرنامج الناتج.
لكن قد يكون فهم برنامج مكتوب أسهل من فهم برنامج لم يُكتب، وقد تجلب عملية ملء الشرطات السفلية بصائر.
وفي هذه الحالة، تعمل {anchorName Readerbind}`Reader.bind` تمامًا مثل {anchorName IdMonad}`bind` من أجل {anchorName IdMonad}`Id`، إلا أنها تقبل وسيطًا إضافيًا تمرّره بعد ذلك إلى وسائطها، وهذا الحدس يمكن أن يساعد على فهم كيفية عملها.

تلتزم {anchorName ReaderPure}`Reader.pure` (التي تولّد دوال ثابتة) و{anchorName Readerbind}`Reader.bind` بعقد الموناد.
وللتحقّق من أن {anchorTerm ReaderMonad1}`Reader.bind (Reader.pure v) f` مثل {anchorTerm ReaderMonad1}`f v`، يكفي استبدال التعريفات حتى الخطوة الأخيرة:
```anchorEvalSteps ReaderMonad1
Reader.bind (Reader.pure v) f
===>
fun env => f ((Reader.pure v) env) env
===>
fun env => f ((fun _ => v) env) env
===>
fun env => f v env
===>
f v
```
ومن أجل كل دالة {anchorName eta}`f`، فإن {anchorTerm eta}`fun x => f x` مثل {anchorName eta}`f`، فالجزء الأول من العقد محقَّق.
وللتحقّق من أن {anchorTerm ReaderMonad2}`Reader.bind r Reader.pure` مثل {anchorName ReaderMonad2}`r`، تنجح تقنية مماثلة:
```anchorEvalSteps ReaderMonad2
Reader.bind r Reader.pure
===>
fun env => Reader.pure (r env) env
===>
fun env => (fun _ => (r env)) env
===>
fun env => r env
```
ولأن إجراءات القارئ {anchorName ReaderMonad2}`r` هي نفسها دوال، فهذا مثل {anchorName ReaderMonad2}`r`.
وللتحقّق من {term "associative property"}[التجميعية]، يمكن فعل الشيء نفسه لكلٍّ من {anchorEvalStep ReaderMonad3a 0}`Reader.bind (Reader.bind r f) g` و{anchorEvalStep ReaderMonad3b 0}`Reader.bind r (fun x => Reader.bind (f x) g)`:
```anchorEvalSteps ReaderMonad3a
Reader.bind (Reader.bind r f) g
===>
fun env => g ((Reader.bind r f) env) env
===>
fun env => g ((fun env' => f (r env') env') env) env
===>
fun env => g (f (r env) env) env
```

ويُختزل {anchorEvalStep ReaderMonad3b 0}`Reader.bind r (fun x => Reader.bind (f x) g)` إلى التعبير نفسه:
```anchorEvalSteps ReaderMonad3b
Reader.bind r (fun x => Reader.bind (f x) g)
===>
Reader.bind r (fun x => fun env => g (f x env) env)
===>
fun env => (fun x => fun env' => g (f x env') env') (r env) env
===>
fun env => (fun env' => g (f (r env) env') env') env
===>
fun env => g (f (r env) env) env
```

ومن ثَمّ، فمثيل {anchorTerm MonadReaderInst}`Monad (Reader ρ)` مسوَّغ:

```anchor MonadReaderInst
instance : Monad (Reader ρ) where
  pure x := fun _ => x
  bind x f := fun env => f (x env) env
```

يمكن تمثيل البيئات المخصَّصة التي ستُمرَّر إلى مقيِّم التعابير قوائمَ من الأزواج:

```anchor Env
abbrev Env : Type := List (String × (Int → Int → Int))
```
فمثلًا، تحتوي {anchorName exampleEnv}`exampleEnv` على دالتَي القيمة العظمى وباقي القسمة:

```anchor exampleEnv
def exampleEnv : Env := [("max", max), ("mod", (· % ·))]
```

لدى Lean أصلًا دالة {anchorName etc}`List.lookup` تجد القيمة المرتبطة بمفتاح في قائمة من الأزواج، لذا لا تحتاج {anchorName applyPrimReader}`applyPrimReader` إلا إلى فحص ما إذا كانت الدالة المخصَّصة موجودة في البيئة. وهي تُرجع {anchorTerm applyPrimReader}`0` إذا كانت الدالة مجهولة:

```anchor applyPrimReader
def applyPrimReader (op : String) (x : Int) (y : Int) : Reader Env Int :=
  read >>= fun env =>
  match env.lookup op with
  | none => pure 0
  | some f => pure (f x y)
```

استعمال {anchorName readerEval}`evaluateM` مع {anchorName readerEval}`applyPrimReader` وتعبيرٍ ينتج دالة تتوقّع بيئة.
ولحسن الحظ، {anchorName readerEval}`exampleEnv` متاحة:
```anchor readerEval
open Expr Prim in
#eval
  evaluateM applyPrimReader
    (prim (other "max") (prim plus (const 5) (const 4))
      (prim times (const 3)
        (const 2)))
    exampleEnv
```
```anchorInfo readerEval
9
```

مثل {anchorName Many (module:=Examples.Monads.Many)}`Many`، فإن {anchorName Reader}`Reader` مثال على أثر يصعب ترميزه في معظم اللغات، لكن {term "type class"}[فئات الأنواع] والمونادات تجعله مريحًا تمامًا كأي أثر آخر.
ويمكن استعمال المتغيّرات الديناميكية أو الخاصة الموجودة في Common Lisp وClojure وEmacs Lisp مثل {anchorName Reader}`Reader`.
وبالمثل، كائنات المعاملات في Scheme وRacket أثر يقابل {anchorName Reader}`Reader` تمامًا.
ويمكن لعُرف كائنات السياق في Kotlin حلّ مسألة مماثلة، لكنها في جوهرها وسيلة لتمرير وسائط الدوال تلقائيًا، لذا فهذا العُرف أشبه بالترميز على شكل موناد قارئ منه بأثر في اللغة.

## تمارين
%%%
tag := "monads-arithmetic-example-exercises"
file := "monads-arithmetic-example-exercises"
%%%

### فحص العقود
%%%
tag := none
%%%

تحقّق من عقد الموناد من أجل {anchorTerm StateMonad}`State σ` و{anchorTerm MonadOptionExcept}`Except ε`.


### قرّاء مع الفشل
%%%
tag := none
%%%
كيّف مثال موناد القارئ بحيث يستطيع أيضًا الدلالة على الفشل حين لا يكون المؤثِّر المخصَّص معرَّفًا، بدلًا من مجرد إرجاع الصفر.
وبعبارة أخرى، بمعلومية هذه التعريفات:

```anchor ReaderFail
def ReaderOption (ρ : Type) (α : Type) : Type := ρ → Option α

def ReaderExcept (ε : Type) (ρ : Type) (α : Type) : Type := ρ → Except ε α
```
افعل ما يأتي:
 1. اكتب دالتَي {lit}`pure` و{lit}`bind` مناسبتين
 2. تحقّق من أن هاتين الدالتين تحقّقان عقد {anchorName evaluateM}`Monad`
 3. اكتب مثيلات {anchorName evaluateM}`Monad` من أجل {anchorName ReaderFail}`ReaderOption` و{anchorName ReaderFail}`ReaderExcept`
 4. عرّف مؤثِّرات {anchorName evaluateM}`applyPrim` مناسبة واختبرها مع {anchorName evaluateM}`evaluateM` على بعض أمثلة التعابير

### مقيِّم {term "trace"}[يتتبّع]
%%%
tag := "monads-arithmetic-example-exercise-trace"
file := "monads-arithmetic-example-exercise-trace"
%%%

يمكن استعمال النوع {anchorName MonadWriter}`WithLog` مع المقيِّم لإضافة تتبّع اختياري لبعض العمليات.
وعلى وجه التحديد، يمكن أن يكون النوع {anchorName ToTrace}`ToTrace` إشارةً إلى تتبّع مؤثِّر معيّن:

```anchor ToTrace
inductive ToTrace (α : Type) : Type where
  | trace : α → ToTrace α
```
ومن أجل المقيِّم المتتبِّع، ينبغي أن تكون التعابير من النوع {anchorTerm ToTraceExpr}`Expr (Prim (ToTrace (Prim Empty)))`.
وهذا يقول إن المؤثِّرات في التعبير تتألّف من الجمع والطرح والضرب، مزيدةً بنسخ متتبَّعة من كلٍّ منها. والوسيط الأعمق هو {anchorName ToTraceExpr}`Empty` للإشارة إلى أنه لا توجد مؤثِّرات خاصة أخرى داخل {anchorName ToTrace}`trace`، بل المؤثِّرات الأساسية الثلاثة فقط.

افعل ما يأتي:
 1. نفّذ مثيل {anchorTerm MonadWriter}`Monad (WithLog logged)`
 2. اكتب دالة {anchorName applyTracedType}`applyTraced` لتطبيق المؤثِّرات المتتبَّعة على وسائطها، مع تسجيل المؤثِّر والوسائط كليهما، نوعها {anchorTerm applyTracedType}`ToTrace (Prim Empty) → Int → Int → WithLog (Prim Empty × Int × Int) Int`

إذا أُنجز التمرين على نحو صحيح، فإن
```anchor evalTraced
open Expr Prim ToTrace in
#eval
  evaluateM applyTraced
    (prim (other (trace times))
      (prim (other (trace plus)) (const 1)
        (const 2))
      (prim (other (trace minus)) (const 3)
        (const 4)))
```
ينبغي أن ينتج
```anchorInfo evalTraced
{ log := [(Prim.plus, 1, 2), (Prim.minus, 3, 4), (Prim.times, 3, -1)], val := -3 }
```

 تلميح: ستظهر قيم من النوع {anchorTerm ToTraceExpr}`Prim Empty` في السجلّ الناتج. ولعرضها نتيجةً لـ {kw}`#eval`، تلزم المثيلات الآتية:

```anchor ReprInstances
deriving instance Repr for WithLog
deriving instance Repr for Empty
deriving instance Repr for Prim
```
