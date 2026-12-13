module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Class"

#doc (Manual) "{term \"type class\"}[فئة الأنواع] Monad" =>
%%%
tag := "monad-type-class"
file := "monad-type-class"
%%%

:::paragraph
بدلًا من الاضطرار إلى استيراد {term "operator"}[مؤثِّر] مثل {lit}`ok` أو {lit}`andThen` لكل نوع هو موناد، تحتوي {term "standard library"}[المكتبة المعيارية] في Lean على فئة أنواع تسمح {term "overloading"}[بتحميلهما تحميلًا زائدًا]، حتى يمكن استعمال المؤثِّرات نفسها مع _أي_ موناد.
للمونادات عمليتان، تكافئان {lit}`ok` و{lit}`andThen`:

```anchor FakeMonad
class Monad (m : Type → Type) where
  pure : α → m α
  bind : m α → (α → m β) → m β
```
هذا التعريف مبسّط قليلًا.
فالتعريف الفعلي في {term "library"}[مكتبة] Lean أكثر تعقيدًا نوعًا ما، وسيُعرض لاحقًا.
:::

:::paragraph
يمكن إنشاء {term "instance"}[مثيلات] {anchorName MonadOptionExcept}`Monad` من أجل {anchorName MonadOptionExcept}`Option` و{anchorTerm MonadOptionExcept}`Except ε` بتكييف تعريفات عمليات {lit}`andThen` الخاصة بكلٍّ منهما:

```anchor MonadOptionExcept
instance : Monad Option where
  pure x := some x
  bind opt next :=
    match opt with
    | none => none
    | some x => next x

instance : Monad (Except ε) where
  pure x := Except.ok x
  bind attempt next :=
    match attempt with
    | Except.error e => Except.error e
    | Except.ok x => next x
```
:::

:::paragraph
على سبيل المثال، عُرّفت {lit}`firstThirdFifthSeventh` على نحو منفصل من أجل {term "return type"}[نوعَي الإرجاع] {anchorTerm Names}`Option α` و{anchorTerm Names}`Except String α`.
والآن، يمكن تعريفها تعريفًا متعدد الأشكال من أجل _أي_ موناد.
لكنها تتطلّب دالة بحث {term "argument"}[وسيطًا]، لأن المونادات المختلفة قد تفشل في إيجاد نتيجة بطرق مختلفة.
والنسخة {term "infix"}[الوسطية] من {anchorName FakeMonad}`bind` هي {lit}`>>=`، التي تؤدّي الدور نفسه الذي أدّاه {lit}`~~>` في الأمثلة.

```anchor firstThirdFifthSeventhMonad
def firstThirdFifthSeventh [Monad m] (lookup : List α → Nat → m α)
    (xs : List α) : m (α × α × α × α) :=
  lookup xs 0 >>= fun first =>
  lookup xs 2 >>= fun third =>
  lookup xs 4 >>= fun fifth =>
  lookup xs 6 >>= fun seventh =>
  pure (first, third, fifth, seventh)
```
:::

:::paragraph
بمعلومية قوائم أمثلة من الثدييات البطيئة والطيور السريعة، يمكن استعمال هذا التنفيذ لـ {anchorName firstThirdFifthSeventhMonad}`firstThirdFifthSeventh` مع {moduleName}`Option`:

```anchor animals
def slowMammals : List String :=
  ["Three-toed sloth", "Slow loris"]

def fastBirds : List String := [
  "Peregrine falcon",
  "Saker falcon",
  "Golden eagle",
  "Gray-headed albatross",
  "Spur-winged goose",
  "Swift",
  "Anna's hummingbird"
]
```
```anchor noneSlow
#eval firstThirdFifthSeventh (fun xs i => xs[i]?) slowMammals
```
```anchorInfo noneSlow
none
```
```anchor someFast
#eval firstThirdFifthSeventh (fun xs i => xs[i]?) fastBirds
```
```anchorInfo someFast
some ("Peregrine falcon", "Golden eagle", "Spur-winged goose", "Anna's hummingbird")
```
:::

:::paragraph
وبعد إعادة تسمية دالة البحث {lit}`get` الخاصة بـ {anchorName getOrExcept}`Except` باسم أكثر تحديدًا، يمكن استعمال التنفيذ نفسه تمامًا لـ {anchorName firstThirdFifthSeventhMonad}`firstThirdFifthSeventh` مع {anchorName getOrExcept}`Except` أيضًا:

```anchor getOrExcept
def getOrExcept (xs : List α) (i : Nat) : Except String α :=
  match xs[i]? with
  | none =>
    Except.error s!"Index {i} not found (maximum is {xs.length - 1})"
  | some x =>
    Except.ok x
```
```anchor errorSlow
#eval firstThirdFifthSeventh getOrExcept slowMammals
```
```anchorInfo errorSlow
Except.error "Index 2 not found (maximum is 1)"
```
```anchor okFast
#eval firstThirdFifthSeventh getOrExcept fastBirds
```
```anchorInfo okFast
Except.ok ("Peregrine falcon", "Golden eagle", "Spur-winged goose", "Anna's hummingbird")
```
وكون {anchorName firstThirdFifthSeventhMonad}`m` يجب أن يكون له مثيل {anchorName firstThirdFifthSeventhMonad}`Monad` يعني أن العمليتين {lit}`>>=` و{anchorName firstThirdFifthSeventhMonad}`pure` متاحتان.
:::

# عمليات {term "monad"}[المونادات] العامة
%%%
tag := "monad-class-polymorphism"
file := "monad-class-polymorphism"
%%%

:::paragraph
لأن أنواعًا مختلفة كثيرة هي مونادات، فإن الدوال متعددة الأشكال على _أي_ موناد قوية جدًا.
فمثلًا، الدالة {anchorName mapM}`mapM` نسخة من {anchorName Names (show:=map)}`Functor.map` تستعمل {anchorName mapM}`Monad` لتسلسل نتائج تطبيق دالة ودمجها:

```anchor mapM
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs =>
    f x >>= fun hd =>
    mapM f xs >>= fun tl =>
    pure (hd :: tl)
```
يحدّد نوع إرجاع الوسيط الدالي {anchorName mapM}`f` أيّ مثيل لـ {anchorName mapM}`Monad` سيُستعمل.
وبعبارة أخرى، يمكن استعمال {anchorName mapM}`mapM` مع الدوال التي تنتج سجلات، أو مع الدوال التي يمكن أن تفشل، أو مع الدوال التي تستعمل {term "state"}[حالة] قابلة للتغيير.
ولأن نوع {anchorName mapM}`f` يحدّد {term "effect"}[الآثار] المتاحة، يستطيع مصمّمو {term "API"}[واجهات البرمجة] التحكّم فيها بإحكام.
:::

:::paragraph
كما وُصف في {ref "numbering-tree-nodes"}[مقدّمة هذا الفصل]، يمثّل {anchorTerm StateEx}`State σ α` البرامج التي تستعمل متغيّرًا قابلًا للتغيير من النوع {anchorName StateEx}`σ` وتُرجع قيمة من النوع {anchorName StateEx}`α`.
وهذه البرامج في الحقيقة دوال من حالة ابتدائية إلى زوج من قيمة وحالة نهائية.
وتتطلّب الفئة {anchorName StateMonad}`Monad` أن يتوقّع معاملها {term "type argument"}[وسيطًا نوعيًا] واحدًا، أي أن يكون {anchorTerm StateEx}`Type → Type`.
وهذا يعني أن المثيل من أجل {anchorName StateMonad}`State` ينبغي أن يذكر نوع الحالة {anchorName StateMonad}`σ`، الذي يصبح {term "parameter"}[معاملًا] للمثيل:

```anchor StateMonad
instance : Monad (State σ) where
  pure x := fun s => (s, x)
  bind first next :=
    fun s =>
      let (s', x) := first s
      next x s'
```
وهذا يعني أن نوع الحالة لا يمكن أن يتغيّر بين استدعاءات {anchorName StateEx}`get` و{anchorName StateEx}`set` المتسلسلة باستعمال {anchorName StateMonad}`bind`، وهي قاعدة معقولة للحسابات ذات الحالة.
ويزيد المؤثِّر {anchorName increment}`increment` حالةً محفوظة بمقدار معطى، ويُرجع القيمة القديمة:

```anchor increment
def increment (howMuch : Int) : State Int Int :=
  get >>= fun i =>
  set (i + howMuch) >>= fun () =>
  pure i
```
:::

:::paragraph
استعمال {anchorName mapMincrementOut}`mapM` مع {anchorName mapMincrementOut}`increment` ينتج برنامجًا يحسب مجموع عناصر قائمة.
وعلى وجه التحديد، يحتوي المتغيّر القابل للتغيير على المجموع حتى الآن، بينما تحتوي القائمة الناتجة على مجموع تراكمي.
وبعبارة أخرى، نوع {anchorTerm mapMincrement}`mapM increment` هو {anchorTerm mapMincrement}`List Int → State Int (List Int)`، وتوسيع تعريف {anchorName StateMonad}`State` ينتج {anchorTerm mapMincrement2}`List Int → Int → (Int × List Int)`.
وهو يأخذ مجموعًا ابتدائيًا وسيطًا، ينبغي أن يكون {anchorTerm mapMincrementOut}`0`:
```anchor mapMincrementOut
#eval mapM increment [1, 2, 3, 4, 5] 0
```
```anchorInfo mapMincrementOut
(15, [0, 1, 3, 6, 10])
```
:::

:::paragraph
يمكن تمثيل {ref "logging"}[أثر التسجيل] باستعمال {anchorName MonadWriter}`WithLog`.
وتمامًا مثل {anchorName StateEx}`State`، فإن مثيل {anchorName MonadWriter}`Monad` الخاص به متعدد الأشكال بالنسبة إلى نوع البيانات المسجَّلة:

```anchor MonadWriter
instance : Monad (WithLog logged) where
  pure x := {log := [], val := x}
  bind result next :=
    let {log := thisOut, val := thisRes} := result
    let {log := nextOut, val := nextRes} := next thisRes
    {log := thisOut ++ nextOut, val := nextRes}
```
:::

:::paragraph
{anchorName saveIfEven}`saveIfEven` دالة تسجّل الأعداد الزوجية لكنها تُرجع وسيطها دون تغيير:

```anchor saveIfEven
def saveIfEven (i : Int) : WithLog Int Int :=
  (if isEven i then
    save i
   else pure ()) >>= fun () =>
  pure i
```
واستعمال هذه الدالة مع {anchorName mapMsaveIfEven}`mapM` ينتج سجلًّا يحتوي على الأعداد الزوجية مقرونًا بقائمة الدخل دون تغيير:
```anchor mapMsaveIfEven
#eval mapM saveIfEven [1, 2, 3, 4, 5]
```
```anchorInfo mapMsaveIfEven
{ log := [2, 4], val := [1, 2, 3, 4, 5] }
```
:::


# {term "identity monad"}[موناد الهوية]
%%%
tag := "Id-monad"
file := "Id-monad"
%%%

ترمّز المونادات البرامج ذات الآثار، مثل الفشل أو الاستثناءات أو التسجيل، في تمثيلات صريحة على شكل بيانات ودوال.
لكن أحيانًا تُكتب واجهة برمجة بحيث تستعمل موناد من أجل المرونة، بينما قد لا يحتاج مستعمل واجهة البرمجة إلى أي آثار مرمَّزة.
{deftech (key := "identity monad")}_موناد الهوية_ (identity monad) موناد ليس له أي آثار.
وهو يسمح باستعمال الشفرة النقية مع واجهات البرمجة المونادية:

```anchor IdMonad
def Id (t : Type) : Type := t

instance : Monad Id where
  pure x := x
  bind x f := f x
```
ينبغي أن يكون نوع {anchorName IdMonad}`pure` هو {anchorTerm IdMore}`α → Id α`، لكن {anchorTerm IdMore}`Id α` يُختزل إلى {anchorTerm IdMore}`α` فقط.
وبالمثل، ينبغي أن يكون نوع {anchorName IdMonad}`bind` هو {anchorTerm IdMore}`α → (α → Id β) → Id β`.
ولأن هذا يُختزل إلى {anchorTerm IdMore}`α → (α → β) → β`، يمكن تطبيق الوسيط الثاني على الأول لإيجاد النتيجة.

:::paragraph
مع موناد الهوية، يصبح {anchorName mapMId}`mapM` مكافئًا لـ {anchorName Names (show:=map)}`Functor.map`
لكن لاستدعائه بهذه الطريقة، يتطلّب Lean تلميحًا إلى أن الموناد المقصود هو {anchorName mapMId}`Id`:
```anchor mapMId
def numbers := mapM (m := Id) (do return · + 1) [1, 2, 3, 4, 5]
```
واستعمال {anchorName mapMIdId}`mapM` في سياق لا يوفّر فيه النوع أي تلميحات محدّدة عن الموناد المراد استعماله ينتج رسالة «instance problem is stuck» (مسألة المثيل عالقة):
```anchor mapMIdId
def numbers := mapM (do return · + 1) [1, 2, 3, 4, 5]
```
```anchorError mapMIdId
typeclass instance problem is stuck
  Pure ?m.6

Note: Lean will not try to resolve this typeclass instance problem because the type argument to `Pure` is a metavariable. This argument must be fully determined before Lean will try to resolve the typeclass.

Hint: Adding type annotations and supplying implicit arguments to functions can give Lean more information for typeclass resolution. For example, if you have a variable `x` that you intend to be a `Nat`, but Lean reports it as having an unresolved type like `?m`, replacing `x` with `(x : Nat)` can get typeclass resolution un-stuck.
```
:::

# عقد {term "monad"}[الموناد]
%%%
tag := "monad-contract"
file := "monad-contract"
%%%

كما أن كل زوج من مثيلات {anchorName MonadContract}`BEq` و{anchorName MonadContract}`Hashable` ينبغي أن يضمن أن لأي قيمتين متساويتين قيمة التجزئة نفسها، هناك عقد ينبغي أن يلتزم به كل مثيل لـ {anchorName MonadContract}`Monad`.
أولًا، ينبغي أن تكون {anchorName MonadContract}`pure` {term "identity element"}[عنصرًا محايدًا] من اليسار لـ {anchorName MonadContract}`bind`.
أي إن {anchorTerm MonadContract}`bind (pure v) f` ينبغي أن يكون مثل {anchorTerm MonadContract}`f v`.
ثانيًا، ينبغي أن تكون {anchorName MonadContract}`pure` عنصرًا محايدًا من اليمين لـ {anchorName MonadContract}`bind`، فيكون {anchorTerm MonadContract}`bind v pure` مثل {anchorName MonadContract2}`v`.
وأخيرًا، ينبغي أن تكون {anchorName MonadContract}`bind` {term "associative property"}[تجميعية]، فيكون {anchorTerm MonadContract}`bind (bind v f) g` مثل {anchorTerm MonadContract}`bind v (fun x => bind (f x) g)`.

يحدّد هذا العقد الخصائص المتوقَّعة للبرامج ذات الآثار بوجه أعم.
فلأن {anchorName MonadContract}`pure` ليس لها آثار، ينبغي ألّا يغيّر تسلسل آثارها مع {anchorName MonadContract}`bind` النتيجة.
وخاصية التجميع لـ {anchorName MonadContract}`bind` تقول في جوهرها إن حسابات التسلسل نفسها لا تهمّ، ما دام الترتيب الذي تقع به الأشياء محفوظًا.

# تمارين
%%%
tag := "monad-class-exercises"
file := "monad-class-exercises"
%%%

## التطبيق على {term "tree"}[شجرة]
%%%
tag := none
%%%

:::paragraph
عرّف دالة {anchorName ex1}`BinTree.mapM`.
وقياسًا على {anchorName mapM}`mapM` للقوائم، ينبغي أن تطبّق هذه الدالة دالةً مونادية على كل عنصر بيانات في شجرة، بوصفها اجتيازًا بالترتيب القبلي.
وينبغي أن تكون {term "type signature"}[بصمة النوع]:
```anchorTerm ex1
def BinTree.mapM [Monad m] (f : α → m β) : BinTree α → m (BinTree β)
```
:::

## عقد موناد Option
%%%
tag := none
%%%

:::paragraph
أولًا، اكتب حجّة مقنعة على أن مثيل {anchorName badOptionMonad}`Monad` من أجل {anchorName badOptionMonad}`Option` يحقّق عقد الموناد.
ثم انظر في المثيل الآتي:
```anchor badOptionMonad
instance : Monad Option where
  pure x := some x
  bind opt next := none
```
كلتا {term "method"}[الطريقتين] من النوع الصحيح.
فلماذا ينتهك هذا المثيل عقد الموناد؟
:::
