module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "{term \"coercion\"}[الإكراهات]" =>
%%%
tag := "coercions"
file := "coercions"
%%%


في الرياضيات، من الشائع استعمال الرمز نفسه للدلالة على جوانب مختلفة من كائن ما في سياقات مختلفة.
فمثلًا، إذا أُشير إلى {term "ring"}[حلقة] في سياق تُتوقَّع فيه {term "set"}[مجموعة]، فمن المفهوم أن المقصود هو المجموعة الأساسية للحلقة.
وفي {term "programming language"}[لغات البرمجة]، من الشائع وجود قواعد لترجمة قيم من نوع إلى قيم من نوع آخر تلقائيًا.
فتسمح Java بترقية {java}`byte` تلقائيًا إلى {java}`int`، وتسمح Kotlin باستعمال نوع غير قابل للعدم في سياق يتوقّع النسخة القابلة للعدم من النوع.

في Lean، يخدم الغرضين كليهما آليةٌ تُسمّى {deftech (key := "coercions")}_الإكراهات_ (coercions).
فحين يصادف Lean {term "expression"}[تعبيرًا] من نوع ما في سياق يتوقّع نوعًا مختلفًا، فإنه يحاول إكراه التعبير قبل الإبلاغ عن {term "type error"}[خطأ في الأنواع].
وخلافًا لـ Java وC وKotlin، يمكن توسيع الإكراهات بتعريف {term "instance"}[مثيلات] {term "type class"}[لفئات الأنواع].

# السلاسل النصية والمسارات
%%%
tag := "string-path-coercion"
file := "string-path-coercion"
%%%

في {ref "handling-input"}[الشفرة المصدرية لـ {lit}`feline`]، تُحوَّل {moduleName}`String` إلى {moduleName}`FilePath` باستعمال صياغة {term "anonymous constructor"}[المُنشئ المجهول].
وفي الواقع، لم يكن ذلك ضروريًا: فـ Lean يعرّف إكراهًا من {moduleName}`String` إلى {moduleName}`FilePath`، فيمكن استعمال سلسلة نصية في موضع يُتوقَّع فيه مسار.
ومع أن نوع الدالة {anchorTerm readFile}`IO.FS.readFile` هو {anchorTerm readFile}`System.FilePath → IO String`، فإن Lean يقبل الشفرة الآتية:

```anchor fileDumper
def fileDumper : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStr "Which file? "
  stdout.flush
  let f := (← stdin.getLine).trimAscii.copy
  stdout.putStrLn s!"'The file {f}' contains:"
  stdout.putStrLn (← IO.FS.readFile f)
```
تحذف {moduleName}`String.trimAscii` المسافات البيضاء من بداية السلسلة النصية ونهايتها، وتُرجع {tech (key := "string slices")}[شريحة سلسلة نصية] تُحوَّل مجددًا إلى سلسلة نصية باستعمال {moduleName}`String.Slice.copy`.
وفي السطر الأخير من {anchorName fileDumper}`fileDumper`، يحوّل الإكراه من {moduleName}`String` إلى {moduleName}`FilePath` القيمة {anchorName fileDumper}`f` تلقائيًا، فلا حاجة إلى كتابة {lit}`IO.FS.readFile ⟨f⟩`.

# الأعداد الموجبة
%%%
tag := "positive-number-coercion"
file := "positive-number-coercion"
%%%

كل عدد موجب يقابل عددًا طبيعيًا.
والدالة {anchorName posToNat}`Pos.toNat` التي عُرّفت سابقًا تحوّل {moduleName}`Pos` إلى {moduleName}`Nat` المقابل:

```anchor posToNat
def Pos.toNat : Pos → Nat
  | Pos.one => 1
  | Pos.succ n => n.toNat + 1
```
والدالة {anchorName drop}`List.drop`، التي نوعها {anchorTerm drop}`{α : Type} → Nat → List α → List α`، تحذف {term "prefix"}[بادئة] من قائمة.
لكن تطبيق {anchorName drop}`List.drop` على {moduleName}`Pos` يؤدّي إلى خطأ في الأنواع:
```anchorTerm dropPos
[1, 2, 3, 4].drop (2 : Pos)
```
```anchorError dropPos
Application type mismatch: The argument
  2
has type
  Pos
but is expected to have type
  Nat
in the application
  List.drop 2
```
ولأن كاتب {anchorName drop}`List.drop` لم يجعلها {term "method"}[طريقة] من طرائق فئة أنواع، فلا يمكن إعادة تعريفها بتعريف مثيل جديد.

:::paragraph
تصف فئة الأنواع {moduleName}`Coe` طرقًا محمّلة تحميلًا زائدًا للإكراه من نوع إلى آخر:

```anchor Coe
class Coe (α : Type) (β : Type) where
  coe : α → β
```
ويكفي مثيل لـ {anchorTerm CoePosNat}`Coe Pos Nat` لجعل الشفرة السابقة تعمل:

```anchor CoePosNat
instance : Coe Pos Nat where
  coe x := x.toNat
```
```anchor dropPosCoe
#eval [1, 2, 3, 4].drop (2 : Pos)
```
```anchorInfo dropPosCoe
[3, 4]
```
ويُظهر استعمال {kw}`#check` نتيجة البحث عن المثيل الذي استُعمل خلف الكواليس:
```anchor checkDropPosCoe
#check [1, 2, 3, 4].drop (2 : Pos)
```
```anchorInfo checkDropPosCoe
List.drop (Pos.toNat 2) [1, 2, 3, 4] : List Nat
```
:::

# سلاسل {term "coercion"}[الإكراهات]
%%%
tag := "chaining-coercions"
file := "chaining-coercions"
%%%

عند البحث عن الإكراهات، يحاول Lean تجميع إكراه من سلسلة من الإكراهات الأصغر.
فمثلًا، هناك أصلًا إكراه من {anchorName chapterIntro}`Nat` إلى {anchorName chapterIntro}`Int`.
وبسبب ذلك المثيل، مع المثيل {anchorTerm CoePosNat}`Coe Pos Nat`، تُقبل الشفرة الآتية:

```anchor posInt
def oneInt : Int := Pos.one
```
يستعمل هذا التعريف إكراهين: من {anchorTerm CoePosNat}`Pos` إلى {anchorTerm CoePosNat}`Nat`، ثم من {anchorTerm CoePosNat}`Nat` إلى {anchorTerm chapterIntro}`Int`.

ولا يعلق {term "compiler"}[مترجم] Lean في وجود إكراهات دائرية.
فمثلًا، حتى لو أمكن إكراه نوعين {anchorName CoercionCycle}`A` و{anchorName CoercionCycle}`B` كلٍّ منهما إلى الآخر، يمكن استعمال إكراهاتهما المتبادلة لإيجاد مسار:

```anchor CoercionCycle
inductive A where
  | a

inductive B where
  | b

instance : Coe A B where
  coe _ := B.b

instance : Coe B A where
  coe _ := A.a

instance : Coe Unit A where
  coe _ := A.a

def coercedToB : B := ()
```
تذكّر: القوسان المزدوجان {anchorTerm CoercionCycle}`()` اختصار للمُنشئ {anchorName chapterIntro}`Unit.unit`.
وبعد اشتقاق مثيل {anchorTerm ReprBTm}`Repr B` بـ {anchorTerm ReprB}`deriving instance Repr for B`،
```anchor coercedToBEval
#eval coercedToB
```
ينتج:
```anchorInfo coercedToBEval
B.b
```

:::paragraph
يمكن استعمال النوع {anchorName CoeOption}`Option` على نحو مشابه {term "nullable type"}[للأنواع القابلة للعدم] في C#‎ وKotlin: فالمُنشئ {anchorName NEListGetHuh}`none` يمثّل غياب القيمة.
وتعرّف {term "standard library"}[المكتبة المعيارية] في Lean إكراهًا من أي نوع {anchorName CoeOption}`α` إلى {anchorTerm CoeOption}`Option α` يغلّف القيمة في {anchorName CoeOption}`some`.
وهذا يسمح باستعمال أنواع الخيارات على نحو أشبه بالأنواع القابلة للعدم، لأنه يمكن حذف {anchorName CoeOption}`some`.
فمثلًا، يمكن كتابة الدالة {anchorName lastHuh}`List.last?` التي تجد آخر عنصر في قائمة دون {anchorName CoeOption}`some` حول القيمة المُرجَعة {anchorName lastHuh}`x`:

```anchor lastHuh
def List.last? : List α → Option α
  | [] => none
  | [x] => x
  | _ :: x :: xs => last? (x :: xs)
```
يجد البحث عن المثيلات الإكراه، ويُدرج استدعاءً لـ {anchorName Coe}`coe`، الذي يغلّف الوسيط في {anchorName CoeOption}`some`.
ويمكن ربط هذه الإكراهات في سلسلة، فلا تتطلّب الاستعمالات المتداخلة لـ {anchorName CoeOption}`Option` مُنشئات {anchorName CoeOption}`some` متداخلة:

```anchor perhapsPerhapsPerhaps
def perhapsPerhapsPerhaps : Option (Option (Option String)) :=
  "Please don't tell me"
```
:::

:::paragraph
لا تُفعَّل الإكراهات تلقائيًا إلا حين يصادف Lean عدم تطابق بين نوع مُستنتَج ونوع مفروض من بقية البرنامج.
وفي حالات الأخطاء الأخرى، لا تُفعَّل الإكراهات.
فمثلًا، إذا كان الخطأ أن مثيلًا مفقود، فلن تُستعمل الإكراهات:
```anchor ofNatBeforeCoe
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  392
```
```anchorError ofNatBeforeCoe
failed to synthesize instance of type class
  OfNat (Option (Option (Option Nat))) 392
numerals are polymorphic in Lean, but the numeral `392` cannot be used in a context where the expected type is
  Option (Option (Option Nat))
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
:::

:::paragraph
ويمكن الالتفاف على ذلك بالإشارة يدويًا إلى النوع المطلوب استعماله من أجل {moduleName}`OfNat`:

```anchor perhapsPerhapsPerhapsNat
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  (392 : Nat)
```
وفوق ذلك، يمكن إدراج الإكراهات يدويًا باستعمال سهم متّجه إلى الأعلى:

```anchor perhapsPerhapsPerhapsNatUp
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  ↑(392 : Nat)
```
وفي بعض الحالات، يمكن استعمال ذلك لضمان أن يجد Lean المثيلات الصحيحة.
ويمكن أيضًا أن يجعل مقاصد المبرمج أوضح.
:::

# القوائم غير الفارغة و{term "dependent coercion"}[الإكراهات المعتمدة]
%%%
tag := "CoeDep"
file := "CoeDep"
%%%

يكون لمثيل {anchorTerm chapterIntro}`Coe α β` معنى حين يكون في النوع {anchorName chapterIntro}`β` قيمة تستطيع تمثيل كل قيمة من النوع {anchorName chapterIntro}`α`.
فالإكراه من {moduleName}`Nat` إلى {moduleName}`Int` له معنى، لأن النوع {moduleName}`Int` يحتوي على كل الأعداد الطبيعية، لكن الإكراه من {moduleName}`Int` إلى {moduleName}`Nat` فكرة سيّئة لأن {moduleName}`Nat` لا يحتوي على الأعداد السالبة.
وبالمثل، للإكراه من القوائم غير الفارغة إلى القوائم العادية معنى لأن النوع {moduleName}`List` يستطيع تمثيل كل قائمة غير فارغة:

```anchor CoeNEList
instance : Coe (NonEmptyList α) (List α) where
  coe
    | { head := x, tail := xs } => x :: xs
```
وهذا يسمح باستعمال القوائم غير الفارغة مع {term "API"}[واجهة البرمجة] الكاملة لـ {moduleName}`List`.

ومن جهة أخرى، يستحيل كتابة مثيل لـ {anchorTerm coeNope}`Coe (List α) (NonEmptyList α)`، لأنه لا توجد قائمة غير فارغة تستطيع تمثيل القائمة الفارغة.
ويمكن الالتفاف على هذا القيد باستعمال نسخة أخرى من الإكراهات، تُسمّى _الإكراهات المعتمدة_ (dependent coercions).
ويمكن استعمال الإكراهات المعتمدة حين تعتمد إمكانية الإكراه من نوع إلى آخر على القيمة المعيّنة التي يجري إكراهها.
وكما تأخذ فئة الأنواع {anchorName OfNat}`OfNat` قيمة {moduleName}`Nat` المعيّنة المحمّلة تحميلًا زائدًا {term "parameter"}[معاملًا]، يأخذ الإكراه المعتمد القيمة التي يجري إكراهها معاملًا:

```anchor CoeDep
class CoeDep (α : Type) (x : α) (β : Type) where
  coe : β
```
وهذه فرصة لاختيار قيم معيّنة فقط، إما بفرض قيود إضافية من فئات الأنواع على القيمة، وإما بكتابة {term "constructor"}[مُنشئات] معيّنة مباشرةً.
فمثلًا، يمكن إكراه أي {moduleName}`List` غير فارغة فعلًا إلى {moduleName}`NonEmptyList`:

```anchor CoeDepListNEList
instance : CoeDep (List α) (x :: xs) (NonEmptyList α) where
  coe := { head := x, tail := xs }
```

# {term "coercion"}[الإكراه] إلى أنواع
%%%
tag := "CoeSort"
file := "CoeSort"
%%%

في الرياضيات، من الشائع وجود مفهوم يتألّف من مجموعة مزوّدة ببنية إضافية.
فمثلًا، {term "monoid"}[المونويد] مجموعةٌ ما $`S`، وعنصر $`s` من $`S`، ومؤثِّر ثنائي {term "associative property"}[تجميعي] على $`S`، بحيث يكون $`s` محايدًا على يسار المؤثِّر ويمينه.
ويُشار إلى $`S` على أنها «المجموعة الحاملة» للمونويد.
والأعداد الطبيعية مع الصفر والجمع تشكّل مونويدًا، لأن الجمع تجميعي وإضافة الصفر إلى أي عدد لا تغيّره.
وبالمثل، الأعداد الطبيعية مع الواحد والضرب تشكّل أيضًا مونويدًا.
وتُستعمل المونويدات أيضًا على نطاق واسع في {term "functional programming"}[البرمجة الدالية]: فالقوائم والقائمة الفارغة ومؤثِّر الإلحاق تشكّل مونويدًا، وكذلك السلاسل النصية والسلسلة النصية الفارغة وإلحاق السلاسل النصية:

```anchor Monoid
structure Monoid where
  Carrier : Type
  neutral : Carrier
  op : Carrier → Carrier → Carrier

def natMulMonoid : Monoid :=
  { Carrier := Nat, neutral := 1, op := (· * ·) }

def natAddMonoid : Monoid :=
  { Carrier := Nat, neutral := 0, op := (· + ·) }

def stringMonoid : Monoid :=
  { Carrier := String, neutral := "", op := String.append }

def listMonoid (α : Type) : Monoid :=
  { Carrier := List α, neutral := [], op := List.append }
```
وبمعلومية مونويد، يمكن كتابة الدالة {anchorName firstFoldMap}`foldMap` التي تحوّل، في مرور واحد، عناصر قائمة إلى المجموعة الحاملة لمونويد ثم تدمجها باستعمال مؤثِّر المونويد.
ولأن للمونويدات عنصرًا محايدًا، هناك نتيجة طبيعية تُرجَع حين تكون القائمة فارغة، ولأن المؤثِّر تجميعي، لا يحتاج مستعملو الدالة إلى الاهتمام بما إذا كانت الدالة العودية تدمج العناصر من اليسار إلى اليمين أو من اليمين إلى اليسار.

```anchor firstFoldMap
def foldMap (M : Monoid) (f : α → M.Carrier) (xs : List α) : M.Carrier :=
  let rec go (soFar : M.Carrier) : List α → M.Carrier
    | [] => soFar
    | y :: ys => go (M.op soFar (f y)) ys
  go M.neutral xs
```

ومع أن المونويد يتألّف من ثلاث معلومات منفصلة، فمن الشائع الاكتفاء بذكر اسم المونويد للإشارة إلى مجموعته.
فبدلًا من قول «ليكن A مونويدًا وليكن _x_ و_y_ عنصرين من مجموعته الحاملة»، من الشائع قول «ليكن _A_ مونويدًا وليكن _x_ و_y_ عنصرين من _A_».
ويمكن ترميز هذه الممارسة في Lean بتعريف نوع جديد من الإكراه، من المونويد إلى مجموعته الحاملة.

الفئة {anchorName CoeMonoid}`CoeSort` مثل الفئة {anchorName CoePosNat}`Coe` تمامًا، باستثناء أن هدف الإكراه يجب أن يكون _{term "sort"}[صنفًا]_ (sort)، أي {anchorTerm chapterIntro}`Type` أو {anchorTerm chapterIntro}`Prop`.
ويشير مصطلح _الصنف_ في Lean إلى هذه الأنواع التي تصنّف أنواعًا أخرى: فـ {anchorTerm Coe}`Type` يصنّف الأنواع التي تصنّف هي نفسها البيانات، و{anchorTerm chapterIntro}`Prop` يصنّف القضايا التي تصنّف هي نفسها الأدلة على صحتها.
وكما يُفحص {anchorName CoePosNat}`Coe` حين يقع عدم تطابق في الأنواع، يُستعمل {anchorName CoeMonoid}`CoeSort` حين يُعطى شيء غير الصنف في سياق يُتوقَّع فيه صنف.

والإكراه من مونويد إلى مجموعته الحاملة يستخرج الحامل:

```anchor CoeMonoid
instance : CoeSort Monoid Type where
  coe m := m.Carrier
```
وبهذا الإكراه، تصبح {term "type signature"}[بصمات الأنواع] أقل بيروقراطية:

```anchor foldMap
def foldMap (M : Monoid) (f : α → M) (xs : List α) : M :=
  let rec go (soFar : M) : List α → M
    | [] => soFar
    | y :: ys => go (M.op soFar (f y)) ys
  go M.neutral xs
```

ومن الأمثلة المفيدة الأخرى على {anchorName CoeMonoid}`CoeSort` استعماله لسدّ الفجوة بين {anchorName types}`Bool` و{anchorTerm chapterIntro}`Prop`.
فكما نوقش في {ref "equality-and-ordering"}[القسم الخاص بالترتيب والمساواة]، يتوقّع تعبير {kw}`if` في Lean أن يكون الشرط قضية قابلة للتقرير لا {anchorName types}`Bool`.
لكن البرامج تحتاج عادةً إلى التفرّع بناءً على القيم البوليانية.
وبدلًا من وجود نوعين من تعبير {kw}`if`، تعرّف المكتبة المعيارية في Lean إكراهًا من {anchorName types}`Bool` إلى القضية القائلة إن قيمة {anchorName types}`Bool` المعنيّة تساوي {anchorName types}`true`:

```anchor CoeBoolProp
instance : CoeSort Bool Prop where
  coe b := b = true
```
وفي هذه الحالة، الصنف المعني هو {anchorTerm chapterIntro}`Prop` بدلًا من {anchorTerm chapterIntro}`Type`.

# {term "coercion"}[الإكراه] إلى دوال
%%%
tag := "CoeFun"
file := "CoeFun"
%%%

كثير من {term "datatype"}[أنواع البيانات] التي تتكرّر في البرمجة تتألّف من {term "function"}[دالة] مع بعض المعلومات الإضافية عنها.
فمثلًا، قد تصحب الدالةَ اسمٌ يُعرض في السجلّات أو بعضُ بيانات الإعداد.
وفوق ذلك، قد يكون لوضع نوع في {term "field"}[حقل] من حقول {term "structure"}[بنية]، على غرار مثال {anchorName Monoid}`Monoid`، معنى في السياقات التي توجد فيها أكثر من طريقة لتنفيذ عملية ويلزم فيها تحكّم يدوي أكبر مما تسمح به فئات الأنواع.
فمثلًا، قد تكون التفاصيل المحدّدة للقيم التي يُصدرها {term "serializer"}[مُسَلسِل] JSON مهمّة لأن تطبيقًا آخر يتوقّع تنسيقًا معيّنًا.
وأحيانًا، قد يمكن اشتقاق الدالة نفسها من بيانات الإعداد وحدها.

فئة أنواع تُسمّى {anchorName CoeFun}`CoeFun` تستطيع تحويل قيم من أنواع غير دالية إلى أنواع دوال.
لـ {anchorName CoeFun}`CoeFun` معاملان: الأول هو النوع الذي ينبغي تحويل قيمه إلى دوال، والثاني معامل خرج يحدّد بالضبط نوع الدالة المستهدف.

```anchor CoeFun
class CoeFun (α : Type) (makeFunctionType : outParam (α → Type)) where
  coe : (x : α) → makeFunctionType x
```
والمعامل الثاني هو نفسه دالة تحسب نوعًا.
ففي Lean، الأنواع {term "first-class"}[من الدرجة الأولى] ويمكن تمريرها إلى الدوال أو إرجاعها منها، تمامًا مثل أي شيء آخر.

فمثلًا، يمكن تمثيل دالة تضيف مقدارًا ثابتًا إلى وسيطها {term "wrapper"}[بغلاف] حول المقدار المراد إضافته، بدلًا من تعريف دالة فعلية:

```anchor Adder
structure Adder where
  howMuch : Nat
```
والدالة التي تضيف خمسة إلى وسيطها فيها {anchorTerm add5}`5` في الحقل {anchorName Adder}`howMuch`:

```anchor add5
def add5 : Adder := ⟨5⟩
```
والنوع {anchorName Adder}`Adder` هذا ليس دالة، وتطبيقه على وسيط يؤدّي إلى خطأ:
```anchor add5notfun
#eval add5 3
```
```anchorError add5notfun
Function expected at
  add5
but this term has type
  Adder

Note: Expected a function because this term is being applied to the argument
  3
```
وتعريف مثيل {anchorName CoeFunAdder}`CoeFun` يجعل Lean يحوّل الجامع إلى دالة نوعها {anchorTerm CoeFunAdder}`Nat → Nat`:

```anchor CoeFunAdder
instance : CoeFun Adder (fun _ => Nat → Nat) where
  coe a := (· + a.howMuch)
```
```anchor add53
#eval add5 3
```
```anchorInfo add53
8
```
ولأن كل قيم {anchorName CoeFunAdder}`Adder` ينبغي أن تُحوَّل إلى دوال {anchorTerm CoeFunAdder}`Nat → Nat`، فقد تُجوهِل الوسيط المعطى للمعامل الثاني لـ {anchorName CoeFunAdder}`CoeFun`.

:::paragraph
وحين تلزم القيمة نفسها لتحديد نوع الدالة الصحيح، لا يعود المعامل الثاني لـ {anchorName CoeFunAdder}`CoeFun` متجاهَلًا.
فمثلًا، بمعلومية التمثيل الآتي لقيم JSON:

```anchor JSON
inductive JSON where
  | true : JSON
  | false : JSON
  | null : JSON
  | string : String → JSON
  | number : Float → JSON
  | object : List (String × JSON) → JSON
  | array : List JSON → JSON
```
فإن مُسَلسِل JSON بنيةٌ تتتبّع النوع الذي تعرف كيف {term "serialization"}[تُسَلسِله] مع شفرة السَّلسَلة نفسها:

```anchor Serializer
structure Serializer where
  Contents : Type
  serialize : Contents → JSON
```
ومُسَلسِل السلاسل النصية لا يحتاج إلا إلى تغليف السلسلة النصية المعطاة في المُنشئ {anchorName StrSer}`JSON.string`:

```anchor StrSer
def Str : Serializer :=
  { Contents := String,
    serialize := JSON.string
  }
```
:::

:::paragraph
والنظر إلى مُسَلسِلات JSON على أنها دوال تُسَلسِل وسيطها يتطلّب استخراج النوع الداخلي للبيانات القابلة للسَّلسَلة:

```anchor CoeFunSer
instance : CoeFun Serializer (fun s => s.Contents → JSON) where
  coe s := s.serialize
```
وبهذا المثيل، يمكن تطبيق مُسَلسِل مباشرةً على وسيط:

```anchor buildResponse
def buildResponse (title : String) (R : Serializer)
    (record : R.Contents) : JSON :=
  JSON.object [
    ("title", JSON.string title),
    ("status", JSON.number 200),
    ("record", R record)
  ]
```
ويمكن تمرير المُسَلسِل مباشرةً إلى {anchorName buildResponseOut}`buildResponse`:
```anchor buildResponseOut
#eval buildResponse "Functional Programming in Lean" Str "Programming is fun!"
```
```anchorInfo buildResponseOut
JSON.object
  [("title", JSON.string "Functional Programming in Lean"),
   ("status", JSON.number 200.000000),
   ("record", JSON.string "Programming is fun!")]
```
:::

## استطراد: JSON على شكل سلسلة نصية
%%%
tag := "json-string"
file := "json-string"
%%%

قد يكون فهم JSON صعبًا بعض الشيء حين يُرمَّز على شكل كائنات Lean.
وللمساعدة على التأكّد من أن الاستجابة المُسَلسَلة هي المتوقَّعة، قد يكون من المريح كتابة محوّل بسيط من {anchorName JSON}`JSON` إلى {anchorName dropDecimals}`String`.
والخطوة الأولى تبسيط عرض الأعداد.
فـ {anchorName JSON}`JSON` لا يميّز بين الأعداد الصحيحة و{term "floating-point number"}[الأعداد بفاصلة عائمة]، ويُستعمل النوع {anchorName JSON}`Float` لتمثيل كليهما.
وفي Lean، يتضمّن {anchorName chapterIntro}`Float.toString` عددًا من الأصفار اللاحقة:
```anchor fiveZeros
#eval (5 : Float).toString
```
```anchorInfo fiveZeros
"5.000000"
```
والحل كتابة دالة صغيرة تنظّف العرض بحذف كل الأصفار اللاحقة، ثم الفاصلة العشرية اللاحقة:

```anchor dropDecimals
def dropDecimals (numString : String) : String :=
  if numString.contains '.' then
    let noTrailingZeros := numString.dropEndWhile (· == '0')
    (noTrailingZeros.dropEndWhile (· == '.')).copy
  else numString
```
وبهذا التعريف، ينتج {anchorTerm dropDecimalExample}`dropDecimals (5 : Float).toString` القيمة {anchorTerm dropDecimalExample}`5`، وينتج {anchorTerm dropDecimalExample2}`dropDecimals (5.2 : Float).toString` القيمة {anchorTerm dropDecimalExample2}`5.2`.

والخطوة التالية تعريف دالة مساعدة لإلحاق قائمة من السلاسل النصية مع فاصل بينها:

```anchor Stringseparate
def String.separate (sep : String) (strings : List String) : String :=
  match strings with
  | [] => ""
  | x :: xs => String.join (x :: xs.map (sep ++ ·))
```
وهذه الدالة مفيدة لمراعاة العناصر المفصولة بفواصل في مصفوفات JSON وكائناتها.
فينتج {anchorTerm sep2ex}`", ".separate ["1", "2"]` القيمة {anchorInfo sep2ex}`"1, 2"`، وينتج {anchorTerm sep1ex}`", ".separate ["1"]` القيمة {anchorInfo sep1ex}`"1"`، وينتج {anchorTerm sep0ex}`", ".separate []` القيمة {anchorInfo sep0ex}`""`.
وفي المكتبة المعيارية في Lean، اسم هذه الدالة {anchorName chapterIntro}`String.intercalate`.

وأخيرًا، يلزم إجراء {term "escaping"}[تهريب] للسلاسل النصية في JSON، حتى يمكن إخراج سلسلة Lean النصية التي تحتوي على {anchorTerm chapterIntro}`"Hello!"` على الصورة {anchorTerm escapeQuotes}`"\"Hello!\""`.
ولحسن الحظ، يحتوي مترجم Lean أصلًا على دالة داخلية لتهريب سلاسل JSON النصية، اسمها {anchorName escapeQuotes}`Lean.Json.escape`.
وللوصول إلى هذه الدالة، أضف {lit}`import Lean` إلى بداية ملفك.

والدالة التي تُصدر سلسلة نصية من قيمة {anchorName JSONasString}`JSON` مُصرَّح بها {kw}`partial` لأن Lean لا يستطيع أن يرى أنها {term "termination"}[تنتهي].
وذلك لأن الاستدعاءات العودية لـ {anchorName JSONasString}`asString` تقع في دوال تطبّقها {anchorName chapterIntro}`List.map`، ونمط العودية هذا معقّد بما يكفي لكي لا يستطيع Lean أن يرى أن الاستدعاءات العودية تُجرى فعلًا على قيم أصغر.
وفي تطبيق لا يحتاج إلا إلى إنتاج سلاسل JSON النصية ولا يحتاج إلى الاستدلال الرياضي على العملية، ليس مرجّحًا أن يسبّب كون الدالة {kw}`partial` مشكلات.

```anchor JSONasString
partial def JSON.asString (val : JSON) : String :=
  match val with
  | true => "true"
  | false => "false"
  | null => "null"
  | string s => "\"" ++ Lean.Json.escape s ++ "\""
  | number n => dropDecimals n.toString
  | object members =>
    let memberToString mem :=
      "\"" ++ Lean.Json.escape mem.fst ++ "\": " ++ asString mem.snd
    "{" ++ ", ".separate (members.map memberToString) ++ "}"
  | array elements =>
    "[" ++ ", ".separate (elements.map asString) ++ "]"
```
وبهذا التعريف، يصبح خرج السَّلسَلة أسهل قراءةً:
```anchor buildResponseStr
#eval (buildResponse "Functional Programming in Lean" Str "Programming is fun!").asString
```
```anchorInfo buildResponseStr
"{\"title\": \"Functional Programming in Lean\", \"status\": 200, \"record\": \"Programming is fun!\"}"
```


# رسائل قد تصادفها
%%%
tag := "coercion-messages"
file := "coercion-messages"
%%%

تُحمَّل القيم الحرفية للأعداد الطبيعية تحميلًا زائدًا بفئة الأنواع {anchorName OfNat}`OfNat`.
ولأن الإكراهات تُفعَّل في الحالات التي لا تتطابق فيها الأنواع، لا في حالات المثيلات المفقودة، فإن فقدان مثيل {anchorName OfNat}`OfNat` لنوع ما لا يؤدّي إلى تطبيق إكراه من {moduleName}`Nat`:
```anchor ofNatBeforeCoe
def perhapsPerhapsPerhapsNat : Option (Option (Option Nat)) :=
  392
```
```anchorError ofNatBeforeCoe
failed to synthesize instance of type class
  OfNat (Option (Option (Option Nat))) 392
numerals are polymorphic in Lean, but the numeral `392` cannot be used in a context where the expected type is
  Option (Option (Option Nat))
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

# اعتبارات التصميم
%%%
tag := "coercion-design-considerations"
file := "coercion-design-considerations"
%%%

الإكراهات أداة قوية ينبغي استعمالها بمسؤولية.
فمن جهة، يمكن أن تسمح لواجهة برمجة بأن تتبع على نحو طبيعي القواعد اليومية للمجال المُنمذَج.
وقد يكون هذا هو الفرق بين فوضى بيروقراطية من دوال التحويل اليدوية وبرنامج واضح.
وكما كتب أبلسون وساسمان (Abelson and Sussman) في مقدّمة كتاب _Structure and Interpretation of Computer Programs_ (بنية برامج الحاسوب وتفسيرها، MIT Press، 1996)،

> يجب أن تُكتب البرامج ليقرأها الناس، وأن تُنفّذها الآلات عَرَضًا فقط.

والإكراهات، إذا استُعملت بحكمة، وسيلة قيّمة للوصول إلى شفرة مقروءة يمكن أن تكون أساسًا للتواصل مع خبراء المجال.
لكن لواجهات البرمجة التي تعتمد اعتمادًا كبيرًا على الإكراهات عددًا من القيود المهمّة.
ففكّر جيدًا في هذه القيود قبل استعمال الإكراهات في مكتباتك الخاصة.

أولًا، لا تُطبَّق الإكراهات إلا في السياقات التي تتوفّر فيها معلومات أنواع كافية ليعرف Lean كل الأنواع المعنيّة، لأنه لا توجد معاملات خرج في فئات أنواع الإكراه. وهذا يعني أن {term "type annotation"}[تصريحًا] {term "return type"}[بنوع الإرجاع] على دالة قد يكون هو الفرق بين خطأ في الأنواع وإكراه مُطبَّق بنجاح.
فمثلًا، الإكراه من القوائم غير الفارغة إلى القوائم يجعل البرنامج الآتي يعمل:

```anchor lastSpiderA
def lastSpider : Option String :=
  List.getLast? idahoSpiders
```
ومن جهة أخرى، إذا حُذف التصريح بالنوع، يكون نوع النتيجة مجهولًا، فلا يستطيع Lean إيجاد الإكراه:
```anchor lastSpiderB
def lastSpider :=
  List.getLast? idahoSpiders
```
```anchorError lastSpiderB
Application type mismatch: The argument
  idahoSpiders
has type
  NonEmptyList String
but is expected to have type
  List ?m.3
in the application
  List.getLast? idahoSpiders
```
وبوجه أعم، حين لا يُطبَّق إكراه لسبب ما، يتلقّى المستعمل خطأ الأنواع الأصلي، مما قد يجعل {term "debugging"}[تنقيح] سلاسل الإكراهات صعبًا.

وأخيرًا، لا تُطبَّق الإكراهات في سياق ترميز دوال {term "accessor"}[الوصول] إلى الحقول.
وهذا يعني أنه لا يزال هناك فرق مهمّ بين التعابير التي تحتاج إلى إكراه وتلك التي لا تحتاج، وهذا الفرق مرئي لمستعملي واجهة البرمجة الخاصة بك.
