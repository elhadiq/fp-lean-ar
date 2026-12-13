module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "الفئات المعيارية" =>
%%%
tag := "standard-classes"
file := "standard-classes"
%%%


يعرض هذا القسم مجموعة متنوّعة من {term "operator"}[المؤثِّرات] و{term "function"}[الدوال] التي يمكن تحميلها تحميلًا زائدًا باستعمال {term "type class"}[فئات الأنواع] في Lean.
وكل مؤثِّر أو دالة يقابل {term "method"}[طريقة] من طرائق فئة أنواع.
وخلافًا لـ C++‎، تُعرَّف المؤثِّرات {term "infix"}[الوسطية] في Lean اختصاراتٍ لدوال مسمّاة؛ وهذا يعني أن تحميلها تحميلًا زائدًا لأنواع جديدة لا يتمّ باستعمال المؤثِّر نفسه، بل باستعمال الاسم الذي يقف خلفه (مثل {moduleName}`HAdd.hAdd`).

# الحساب
%%%
tag := "arithmetic-classes"
file := "arithmetic-classes"
%%%

معظم المؤثِّرات الحسابية متاحة بصيغة غير متجانسة، حيث يمكن أن تكون {term "argument"}[الوسائط] من أنواع مختلفة ويحدّد معامل خرج نوع {term "expression"}[التعبير] الناتج.
ولكل مؤثِّر غير متجانس نسخة متجانسة مقابلة يمكن الوصول إليها بحذف الحرف {lit}`h`، فيصبح {moduleName}`HAdd.hAdd` هو {moduleName}`Add.add`.
والمؤثِّرات الحسابية الآتية محمّلة تحميلًا زائدًا:

:::table +header

*
 -  التعبير
 -  الصيغة بعد إزالة التحلية
 -  اسم الفئة
*
 -  {anchorTerm plusDesugar}`x + y`
 -  {anchorTerm plusDesugar}`HAdd.hAdd x y`
 -  {moduleName}`HAdd`
*
 -  {anchorTerm minusDesugar}`x - y`
 -  {anchorTerm minusDesugar}`HSub.hSub x y`
 -  {moduleName}`HSub`
*
 -  {anchorTerm timesDesugar}`x * y`
 -  {anchorTerm timesDesugar}`HMul.hMul x y`
 -  {moduleName}`HMul`
*
 -  {anchorTerm divDesugar}`x / y`
 -  {anchorTerm divDesugar}`HDiv.hDiv x y`
 -  {moduleName}`HDiv`
*
 -  {anchorTerm modDesugar}`x % y`
 -  {anchorTerm modDesugar}`HMod.hMod x y`
 -  {moduleName}`HMod`
*
 -  {anchorTerm powDesugar}`x ^ y`
 -  {anchorTerm powDesugar}`HPow.hPow x y`
 -  {moduleName}`HPow`
*
 -  {anchorTerm negDesugar}`- x`
 -  {anchorTerm negDesugar}`Neg.neg x`
 -  {moduleName}`Neg`


:::

# {term "bitwise operator"}[مؤثِّرات البتات]
%%%
tag := "bitwise-classes"
file := "bitwise-classes"
%%%

يحتوي Lean على عدد من {term "bitwise operator"}[مؤثِّرات البتات] المعيارية المحمّلة تحميلًا زائدًا باستعمال فئات الأنواع.
وهناك {term "instance"}[مثيلات] للأنواع ذات العرض الثابت مثل {anchorTerm UInt8}`UInt8` و{anchorTerm UInt16}`UInt16` و{anchorTerm UInt32}`UInt32` و{anchorTerm UInt64}`UInt64` و{anchorTerm USize}`USize`.
والأخير هو حجم {term "word"}[الكلمات] في المنصّة الحالية، وهو عادةً 32 أو 64 بتًّا.
ومؤثِّرات البتات الآتية محمّلة تحميلًا زائدًا:

:::table +header
*
 -  التعبير
 -  الصيغة بعد إزالة التحلية
 -  اسم الفئة

*
 -  {anchorTerm bAndDesugar}`x &&& y`
 -  {anchorTerm bAndDesugar}`HAnd.hAnd x y`
 -  {moduleName}`HAnd`
*
 -  {anchorTerm bOrDesugar}`x ||| y`
 -  {anchorTerm bOrDesugar}`HOr.hOr x y`
 -  {moduleName}`HOr`
*
 -  {anchorTerm bXorDesugar}`x ^^^ y`
 -  {anchorTerm bXorDesugar}`HXor.hXor x y`
 -  {moduleName}`HXor`
*
 -  {anchorTerm complementDesugar}`~~~x`
 -  {anchorTerm complementDesugar}`Complement.complement x`
 -  {moduleName}`Complement`
*
 -  {anchorTerm shrDesugar}`x >>> y`
 -  {anchorTerm shrDesugar}`HShiftRight.hShiftRight x y`
 -  {moduleName}`HShiftRight`
*
 -  {anchorTerm shlDesugar}`x <<< y`
 -  {anchorTerm shlDesugar}`HShiftLeft.hShiftLeft x y`
 -  {moduleName}`HShiftLeft`

:::

ولأن الاسمين {anchorName chapterIntro}`And` و{anchorName chapterIntro}`Or` محجوزان أصلًا اسمين {term "logical connective"}[للروابط المنطقية]، فإن النسختين المتجانستين من {anchorName chapterIntro}`HAnd` و{anchorName chapterIntro}`HOr` تُسمّيان {anchorName moreOps}`AndOp` و{anchorName moreOps}`OrOp` بدلًا من {anchorName chapterIntro}`And` و{anchorName chapterIntro}`Or`.

# {term "equality"}[المساواة] و{term "ordering"}[الترتيب]
%%%
tag := "equality-and-ordering"
file := "equality-and-ordering"
%%%

يستعمل اختبار تساوي قيمتين عادةً الفئة {moduleName}`BEq`، وهي اختصار لـ «المساواة البوليانية» (Boolean equality).
وبسبب استعمال Lean {term "theorem prover"}[مُثبِتًا للمبرهنات]، يوجد في Lean في الحقيقة نوعان من مؤثِّرات المساواة:
 * {deftech (key := "Boolean equality")}_المساواة البوليانية_ هي نوع المساواة نفسه الموجود في {term "programming language"}[لغات البرمجة] الأخرى. وهي دالة تأخذ قيمتين وتُرجع {anchorName CoeBoolProp}`Bool`. وتُكتب المساواة البوليانية بعلامتَي مساواة، تمامًا كما في Python وC#‎. ولأن Lean لغة دالية نقية، لا توجد مفاهيم منفصلة لمساواة المراجع مقابل مساواة القيم، فلا يمكن ملاحظة {term "pointer"}[المؤشّرات] مباشرةً.
 * {deftech (key := "Propositional equality")}_المساواة القضوية_ هي العبارة الرياضية التي تقول إن شيئين متساويان. والمساواة القضوية ليست دالة؛ بل هي عبارة رياضية تقبل {term "proof"}[البرهان]. وتُكتب بعلامة مساواة واحدة. وعبارة المساواة القضوية تشبه نوعًا يصنّف الأدلة على هذه المساواة.

كلا مفهومَي المساواة مهمّ، ويُستعملان لأغراض مختلفة.
فالمساواة البوليانية مفيدة في البرامج، حين يلزم اتخاذ قرار بشأن تساوي قيمتين.
فمثلًا، يُقيَّم {anchorTerm boolEqTrue}`"Octopus" ==  "Cuttlefish"` إلى {anchorTerm boolEqTrue}`false`، ويُقيَّم {anchorTerm boolEqFalse}`"Octopodes" ==  "Octo".append "podes"` إلى {anchorTerm boolEqFalse}`true`.
وبعض القيم، مثل الدوال، لا يمكن فحص تساويها.
فمثلًا، ينتج {anchorTerm functionEq}`(fun (x : Nat) => 1 + x) == (Nat.succ ·)` الخطأ:
```anchorError functionEq
failed to synthesize instance of type class
  BEq (Nat → Nat)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
وكما تدلّ هذه الرسالة، فإن {lit}`==` محمَّل تحميلًا زائدًا باستعمال فئة أنواع.
فالتعبير {anchorTerm beqDesugar}`x == y` هو في الحقيقة اختصار لـ {anchorTerm beqDesugar}`BEq.beq x y`.

المساواة القضوية عبارة رياضية وليست استدعاءً لبرنامج.
ولأن {term "proposition"}[القضايا] تشبه أنواعًا تصف الأدلة على عبارة ما، فإن المساواة القضوية أكثر شبهًا بأنواع مثل {anchorName readFile}`String` و{anchorTerm moreOps}`Nat → List Int` منها بالمساواة البوليانية.
وهذا يعني أنه لا يمكن فحصها تلقائيًا.
لكن يمكن التعبير في Lean عن تساوي أي تعبيرين، ما داما من النوع نفسه.
فالعبارة {anchorTerm functionEqProp}`(fun (x : Nat) => 1 + x) = (Nat.succ ·)` عبارة معقولة تمامًا.
ومن منظور الرياضيات، تتساوى دالتان إذا كانتا تربطان المُدخَلات المتساوية بمُخرَجات متساوية، فهذه العبارة صحيحة أيضًا، وإن كانت تتطلّب برهانًا من سطر واحد لإقناع Lean بهذه الحقيقة.

بوجه عام، حين يُستعمل Lean لغةَ برمجة، يكون الأسهل الالتزام بالدوال البوليانية بدلًا من القضايا.
لكن، كما يوحي الاسمان {moduleName}`true` و{moduleName}`false` لمُنشئَي {moduleName}`Bool`، فإن هذا الفرق يصبح أحيانًا غير واضح.
فبعض القضايا _{term "decidable"}[قابلة للتقرير]_، أي يمكن فحصها تمامًا مثل دالة بوليانية.
والدالة التي تفحص هل القضية صحيحة أو خاطئة تُسمّى _{term "decision procedure"}[إجراء تقرير]_، وهي تُرجع _دليلًا_ على صحة القضية أو خطئها.
ومن أمثلة القضايا القابلة للتقرير تساوي الأعداد الطبيعية وعدم تساويها، وتساوي السلاسل النصية، و«العطف» و«الفصل» بين قضايا هي نفسها قابلة للتقرير.

:::paragraph
في Lean، تعمل {kw}`if` مع القضايا القابلة للتقرير.
فمثلًا، {anchorTerm twoLessFour}`2 < 4` قضية:
```anchor twoLessFour
#check 2 < 4
```
```anchorInfo twoLessFour
2 < 4 : Prop
```
ومع ذلك، من المقبول تمامًا كتابتها شرطًا في {kw}`if`.
فمثلًا، نوع {anchorTerm ifProp}`if 2 < 4 then 1 else 2` هو {moduleName}`Nat` ويُقيَّم إلى {anchorTerm ifProp}`1`.
:::

ليست كل القضايا قابلة للتقرير.
فلو كانت كذلك، لاستطاعت الحواسيب إثبات أي قضية صحيحة بمجرد تشغيل إجراء التقرير، ولفقد الرياضيون عملهم.
وعلى وجه التحديد، للقضايا القابلة للتقرير مثيل لفئة الأنواع {anchorName DecLTLEPos}`Decidable`، الذي يحتوي على إجراء التقرير.
ومحاولة استعمال قضية غير قابلة للتقرير كما لو كانت {anchorName CoeBoolProp}`Bool` تؤدّي إلى الفشل في إيجاد مثيل {anchorName DecLTLEPos}`Decidable`.
فمثلًا، يؤدّي {anchorTerm funEqDec}`if (fun (x : Nat) => 1 + x) = (Nat.succ ·) then "yes" else "no"` إلى:
```anchorError funEqDec
failed to synthesize instance of type class
  Decidable ((fun x => 1 + x) = fun x => x.succ)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

القضايا الآتية، التي تكون عادةً قابلة للتقرير، محمّلة تحميلًا زائدًا بفئات الأنواع:

:::table +header
*
 -  التعبير
 -  الصيغة بعد إزالة التحلية
 -  اسم الفئة
*
 -  {anchorTerm ltDesugar}`x < y`
 -  {anchorTerm ltDesugar}`LT.lt x y`
 -  {moduleName}`LT`
*
 -  {anchorTerm leDesugar}`x ≤ y`
 -  {anchorTerm leDesugar}`LE.le x y`
 -  {moduleName}`LE`
*
 -  {anchorTerm gtDesugar}`x > y`
 -  {anchorTerm gtDesugar}`LT.lt y x`
 -  {moduleName}`LT`
*
 -  {anchorTerm geDesugar}`x ≥ y`
 -  {anchorTerm geDesugar}`LE.le y x`
 -  {moduleName}`LE`
:::

ولأن تعريف قضايا جديدة لم يُعرض بعد، فقد يكون من الصعب تعريف مثيلات جديدة كليًا لـ {moduleName}`LT` و{moduleName}`LE`.
لكن يمكن تعريفها بدلالة مثيلات موجودة.
فمثيلا {moduleName}`LT` و{moduleName}`LE` من أجل {anchorName LTPos}`Pos` يمكنهما استعمال المثيلات الموجودة من أجل {moduleName}`Nat`:

```anchor LTPos
instance : LT Pos where
  lt x y := LT.lt x.toNat y.toNat
```

```anchor LEPos
instance : LE Pos where
  le x y := LE.le x.toNat y.toNat
```
هذه القضايا ليست قابلة للتقرير افتراضيًا لأن Lean لا {term "unfolding"}[يفكّ] تعريفات القضايا في أثناء تركيب مثيل.
ويمكن سدّ هذه الثغرة باستعمال المؤثِّر {anchorName DecLTLEPos}`inferInstance`، الذي يجد مثيلًا إن وُجد.
وتوجّه {term "type annotation"}[التصريحات بالنوع] {anchorName DecLTLEPos}`inferInstance` إلى استنتاج مثيلات {anchorTerm DecLTLEPos}`Decidable (x.toNat < y.toNat)` و{anchorTerm DecLTLEPos}`Decidable (x.toNat ≤ y.toNat)`، وهما النسختان المفكوكتان:

```anchor DecLTLEPos
instance {x : Pos} {y : Pos} : Decidable (x < y) :=
  (inferInstance : Decidable (x.toNat < y.toNat))

instance {x : Pos} {y : Pos} : Decidable (x ≤ y) :=
  (inferInstance : Decidable (x.toNat ≤ y.toNat))
```
ويتأكّد {term "type checker"}[فاحص الأنواع] من أن تعريفات القضايا متطابقة.
والخلط بينها يؤدّي إلى خطأ:
```anchor LTLEMismatch
instance {x : Pos} {y : Pos} : Decidable (x ≤ y) :=
  (inferInstance : Decidable (x.toNat < y.toNat))
```
```anchorError LTLEMismatch
Type mismatch
  inferInstance
has type
  Decidable (x.toNat < y.toNat)
but is expected to have type
  Decidable (x ≤ y)
```

:::paragraph
قد تكون مقارنة القيم باستعمال {lit}`<` و{lit}`==` و{lit}`>` غير فعّالة.
ففحص هل قيمة أصغر من أخرى أولًا، ثم هل هما متساويتان، قد يتطلّب اجتيازين لبنى بيانات كبيرة.
ولحلّ هذه المشكلة، لدى Java وC#‎ طريقتان معياريتان {java}`compareTo` و{CSharp}`CompareTo` (على الترتيب) يمكن {term "override"}[إعادة تعريفهما] في صنف لتنفيذ العمليات الثلاث في الوقت نفسه.
تُرجع هاتان الطريقتان عددًا صحيحًا سالبًا إذا كان المستقبِل أصغر من الوسيط، وصفرًا إذا كانا متساويين، وعددًا صحيحًا موجبًا إذا كان المستقبِل أكبر من الوسيط.
وبدلًا من تحميل معنى الأعداد الصحيحة تحميلًا زائدًا، لدى Lean نوع استقرائي مدمج يصف هذه الاحتمالات الثلاثة:
```anchor Ordering
inductive Ordering where
  | lt
  | eq
  | gt
```
ويمكن تحميل فئة الأنواع {anchorName OrdPos}`Ord` تحميلًا زائدًا لإنتاج هذه المقارنات.
ومن أجل {anchorName OrdPos}`Pos`، يمكن أن يكون التنفيذ:
```anchor OrdPos
def Pos.comp : Pos → Pos → Ordering
  | Pos.one, Pos.one => Ordering.eq
  | Pos.one, Pos.succ _ => Ordering.lt
  | Pos.succ _, Pos.one => Ordering.gt
  | Pos.succ n, Pos.succ k => comp n k

instance : Ord Pos where
  compare := Pos.comp
```
وفي الحالات التي يكون فيها {java}`compareTo` النهج الصحيح في Java، استعمل {moduleName}`Ord.compare` في Lean.
:::

# {term "hash"}[التجزئة]
%%%
tag := "hashing"
file := "hashing"
%%%

لدى Java وC#‎ الطريقتان {java}`hashCode` و{CSharp}`GetHashCode`، على الترتيب، اللتان تحسبان {term "hash"}[قيمة تجزئة] لقيمة ما لاستعمالها في بنى بيانات مثل {term "hash table"}[جداول التجزئة].
والمكافئ في Lean فئة أنواع اسمها {anchorName Hashable}`Hashable`:

```anchor Hashable
class Hashable (α : Type) where
  hash : α → UInt64
```
إذا عُدّت قيمتان متساويتين بحسب مثيل {moduleName}`BEq` لنوعهما، فينبغي أن تكون لهما قيمة التجزئة نفسها.
وبعبارة أخرى، إذا كان {anchorTerm HashableSpec}`x == y` فإن {anchorTerm HashableSpec}`hash x == hash y`.
وإذا كان {anchorTerm HashableSpec}`x ≠ y`، فلا يلزم أن يختلف {anchorTerm HashableSpec}`hash x` عن {anchorTerm HashableSpec}`hash y` (فعدد قيم {moduleName}`Nat` في النهاية أكثر بما لا نهاية له من عدد قيم {moduleName}`UInt64`)، لكن بنى البيانات المبنيّة على التجزئة سيكون أداؤها أفضل إذا كان مرجّحًا أن تكون للقيم غير المتساوية قيم تجزئة غير متساوية.
وهذا هو التوقّع نفسه في Java وC#‎.

تحتوي {term "standard library"}[المكتبة المعيارية] على دالة {anchorTerm mixHash}`mixHash` نوعها {anchorTerm mixHash}`UInt64 → UInt64 → UInt64` يمكن استعمالها لدمج قيم تجزئة {term "field"}[الحقول] المختلفة {term "constructor"}[لمُنشئ] ما.
ويمكن كتابة دالة تجزئة معقولة {term "inductive datatype"}[لنوع بيانات استقرائي] بإسناد عدد فريد إلى كل مُنشئ، ثم مزج هذا العدد مع قيم تجزئة كل حقل.
فمثلًا، يمكن كتابة مثيل {anchorName HashablePos}`Hashable` من أجل {anchorName HashablePos}`Pos`:

```anchor HashablePos
def hashPos : Pos → UInt64
  | Pos.one => 0
  | Pos.succ n => mixHash 1 (hashPos n)

instance : Hashable Pos where
  hash := hashPos
```

:::paragraph
يمكن لمثيلات {anchorTerm HashableNonEmptyList}`Hashable` من أجل الأنواع متعددة الأشكال أن تستعمل البحث العودي عن المثيلات.
فتجزئة {anchorTerm HashableNonEmptyList}`NonEmptyList α` لا تكون ممكنة إلا حين يمكن تجزئة {anchorName HashableNonEmptyList}`α`:
```anchor HashableNonEmptyList
instance [Hashable α] : Hashable (NonEmptyList α) where
  hash xs := mixHash (hash xs.head) (hash xs.tail)
```
:::
:::paragraph
تستعمل {term "binary tree"}[الأشجار الثنائية] كلًّا من {term "recursion"}[العودية] والبحث العودي عن المثيلات في تنفيذَي {anchorName TreeHash}`BEq` و{anchorName TreeHash}`Hashable`:

```anchor TreeHash
inductive BinTree (α : Type) where
  | leaf : BinTree α
  | branch : BinTree α → α → BinTree α → BinTree α

def eqBinTree [BEq α] : BinTree α → BinTree α → Bool
  | BinTree.leaf, BinTree.leaf =>
    true
  | BinTree.branch l x r, BinTree.branch l2 x2 r2 =>
    x == x2 && eqBinTree l l2 && eqBinTree r r2
  | _, _ =>
    false

instance [BEq α] : BEq (BinTree α) where
  beq := eqBinTree

def hashBinTree [Hashable α] : BinTree α → UInt64
  | BinTree.leaf =>
    0
  | BinTree.branch left x right =>
    mixHash 1
      (mixHash (hashBinTree left)
        (mixHash (hash x)
          (hashBinTree right)))

instance [Hashable α] : Hashable (BinTree α) where
  hash := hashBinTree
```
:::

# اشتقاق الفئات المعيارية
%%%
tag := "deriving-standard-classes"
file := "deriving-standard-classes"
%%%

غالبًا ما يكون تنفيذ مثيلات فئات مثل {moduleName}`BEq` و{moduleName}`Hashable` يدويًا مملًّا جدًا.
ويتضمّن Lean ميزة تُسمّى _اشتقاق المثيلات_ (instance deriving) تسمح {term "compiler"}[للمترجم] بإنشاء مثيلات حسنة السلوك لكثير من فئات الأنواع تلقائيًا.
وفي الواقع، العبارة {anchorTerm Firewood (module := Examples.Intro)}`deriving Repr` في تعريف {anchorName Firewood (module:=Examples.Intro)}`Firewood` في {ref "polymorphism"}[القسم الأول عن تعدد الأشكال] مثال على اشتقاق المثيلات.

يمكن اشتقاق المثيلات بطريقتين.
الأولى يمكن استعمالها عند تعريف {term "structure"}[بنية] أو نوع استقرائي.
وفي هذه الحالة، أضف {kw}`deriving` إلى نهاية التصريح بالنوع متبوعةً بأسماء الفئات التي ينبغي اشتقاق مثيلات لها.
ومن أجل نوع معرَّف مسبقًا، يمكن استعمال أمر {kw}`deriving` مستقل.
اكتب {kw}`deriving instance`{lit}` C1, C2, ... `{kw}`for`{lit}` T` لاشتقاق مثيلات {lit}`C1, C2, ...` للنوع {lit}`T` بعد تعريفه.

يمكن اشتقاق مثيلات {moduleName}`BEq` و{moduleName}`Hashable` من أجل {anchorName BEqHashableDerive}`Pos` و{anchorName BEqHashableDerive}`NonEmptyList` باستعمال قدر ضئيل جدًا من الشفرة:

```anchor BEqHashableDerive
deriving instance BEq, Hashable for Pos
deriving instance BEq, Hashable for NonEmptyList
```

يمكن اشتقاق مثيلات للفئات الآتية على الأقل:

 * {moduleName}`Inhabited`
 * {moduleName}`BEq`
 * {moduleName}`Repr`
 * {moduleName}`Hashable`
 * {moduleName}`Ord`

لكن في بعض الحالات، قد لا ينتج مثيل {moduleName}`Ord` المشتقّ الترتيب المطلوب في تطبيق ما بدقّة.
وحين يكون الأمر كذلك، لا بأس بكتابة مثيل {moduleName}`Ord` يدويًا.
ويمكن لمستعملي Lean المتقدّمين توسيع مجموعة الفئات التي يمكن اشتقاق مثيلات لها.

وإلى جانب المزايا الواضحة في إنتاجية المبرمج وقابلية قراءة الشفرة، يجعل اشتقاق المثيلات الشفرة أيضًا أسهل صيانةً، لأن المثيلات تُحدَّث مع تطوّر تعريفات الأنواع.
وعند مراجعة التغييرات في الشفرة، تكون التعديلات المتضمّنة تحديثات لأنواع البيانات أسهل قراءةً بكثير دون سطر بعد سطر من التعديلات النمطية على اختبارات المساواة وحساب التجزئة.

# الإلحاق
%%%
tag := "append-class"
file := "append-class"
%%%

لكثير من {term "datatype"}[أنواع البيانات] مؤثِّر إلحاق من نوع ما.
وفي Lean، يُحمَّل إلحاق قيمتين تحميلًا زائدًا بفئة الأنواع {anchorName HAppend}`HAppend`، وهي عملية غير متجانسة مثل تلك المستعملة للعمليات الحسابية:

```anchor HAppend
class HAppend (α : Type) (β : Type) (γ : outParam Type) where
  hAppend : α → β → γ
```
والصياغة {anchorTerm desugarHAppend}`xs ++ ys` تُزال تحليتها إلى {anchorTerm desugarHAppend}`HAppend.hAppend xs ys`.
ومن أجل الحالات المتجانسة، يكفي تنفيذ مثيل لـ {moduleName}`Append`، الذي يتبع النمط المعتاد:

```anchor AppendNEList
instance : Append (NonEmptyList α) where
  append xs ys :=
    { head := xs.head, tail := xs.tail ++ ys.head :: ys.tail }
```

بعد تعريف المثيل أعلاه،
```anchor appendSpiders
#eval idahoSpiders ++ idahoSpiders
```
يكون خرجه كما يأتي:
```anchorInfo appendSpiders
{ head := "Banded Garden Spider",
  tail := ["Long-legged Sac Spider",
           "Wolf Spider",
           "Hobo Spider",
           "Cat-faced Spider",
           "Banded Garden Spider",
           "Long-legged Sac Spider",
           "Wolf Spider",
           "Hobo Spider",
           "Cat-faced Spider"] }
```

وبالمثل، تعريف لـ {moduleName}`HAppend` يسمح بإلحاق القوائم غير الفارغة بالقوائم العادية:

```anchor AppendNEListList
instance : HAppend (NonEmptyList α) (List α) (NonEmptyList α) where
  hAppend xs ys :=
    { head := xs.head, tail := xs.tail ++ ys }
```
ومع إتاحة هذا المثيل،
```anchor appendSpidersList
#eval idahoSpiders ++ ["Trapdoor Spider"]
```
ينتج
```anchorInfo appendSpidersList
{ head := "Banded Garden Spider",
  tail := ["Long-legged Sac Spider", "Wolf Spider", "Hobo Spider", "Cat-faced Spider", "Trapdoor Spider"] }
```

# {term "functor"}[الدوالّيات]
%%%
tag := "Functor"
file := "Functor"
%%%

يكون النوع متعدد الأشكال {deftech (key := "functor")}_دالّيًا_ (functor) إذا كان له تحميل زائد لدالة اسمها {anchorName FunctorDef}`map` تحوّل كل عنصر يحتويه بدالة.
ومع أن معظم اللغات تستعمل هذا المصطلح، فإن مكافئ {anchorName FunctorDef}`map` في C#‎ اسمه {CSharp}`System.Linq.Enumerable.Select`.
فمثلًا، تطبيق دالة على قائمة بـ map ينشئ قائمة جديدة يُستبدل فيها بكل عنصر من القائمة الأصلية نتيجةُ تطبيق الدالة على ذلك العنصر.
وتطبيق دالة {anchorName optionFMeta}`f` بـ map على {anchorName optionFMeta}`Option` يترك {anchorName optionFMeta}`none` كما هو، ويستبدل بـ {anchorTerm optionFMeta}`some x` القيمةَ {anchorTerm optionFMeta}`some (f x)`.

إليك بعض الأمثلة على الدالّيات وكيف تحمّل مثيلاتُ {anchorName FunctorDef}`Functor` الخاصة بها {anchorName FunctorDef}`map` تحميلًا زائدًا:
 * يُقيَّم {anchorTerm mapList}`Functor.map (· + 5) [1, 2, 3]` إلى {anchorTerm mapList}`[6, 7, 8]`
 * يُقيَّم {anchorTerm mapOption}`Functor.map toString (some (List.cons 5 List.nil))` إلى {anchorTerm mapOption}`some "[5]"`
 * يُقيَّم {anchorTerm mapListList}`Functor.map List.reverse [[1, 2, 3], [4, 5, 6]]` إلى {anchorTerm mapListList}`[[3, 2, 1], [6, 5, 4]]`

ولأن {anchorName mapList}`Functor.map` اسم طويل نوعًا ما لهذه العملية الشائعة، يوفّر Lean أيضًا مؤثِّرًا وسطيًا لتطبيق دالة بـ map، هو {lit}`<$>`.
ويمكن إعادة كتابة الأمثلة السابقة كما يأتي:
 * يُقيَّم {anchorTerm mapInfixList}`(· + 5) <$> [1, 2, 3]` إلى {anchorTerm mapInfixList}`[6, 7, 8]`
 * يُقيَّم {anchorTerm mapInfixOption}`toString <$> (some (List.cons 5 List.nil))` إلى {anchorTerm mapInfixOption}`some "[5]"`
 * يُقيَّم {anchorTerm mapInfixListList}`List.reverse <$> [[1, 2, 3], [4, 5, 6]]` إلى {anchorTerm mapInfixListList}`[[3, 2, 1], [6, 5, 4]]`

يتطلّب مثيل {anchorTerm FunctorNonEmptyList}`Functor` من أجل {anchorTerm FunctorNonEmptyList}`NonEmptyList` تحديد الدالة {anchorName FunctorNonEmptyList}`map`.

```anchor FunctorNonEmptyList
instance : Functor NonEmptyList where
  map f xs := { head := f xs.head, tail := f <$> xs.tail }
```
هنا، تستعمل {anchorTerm FunctorNonEmptyList}`map` مثيل {anchorTerm FunctorNonEmptyList}`Functor` من أجل {moduleName}`List` لتطبيق الدالة على الذيل.
وهذا المثيل معرَّف من أجل {anchorTerm FunctorNonEmptyList}`NonEmptyList` بدلًا من {anchorTerm FunctorNonEmptyListA}`NonEmptyList α` لأن نوع الوسيط {anchorTerm FunctorNonEmptyListA}`α` لا دور له في حلّ فئة الأنواع.
فيمكن تطبيق دالة على {anchorTerm FunctorNonEmptyList}`NonEmptyList` _أيًّا كان نوع العناصر_.
ولو كان {anchorTerm FunctorNonEmptyListA}`α` معاملًا للفئة، لأمكن صنع نسخ من {anchorTerm FunctorNonEmptyList}`Functor` لا تعمل إلا من أجل {anchorTerm FunctorNonEmptyListA}`NonEmptyList Nat`، لكن من مقوّمات كون النوع دالّيًا أن تعمل {anchorName FunctorNonEmptyList}`map` مع أي نوع للعناصر.

:::paragraph
إليك مثيلًا لـ {anchorTerm FunctorPPoint}`Functor` من أجل {anchorTerm FunctorPPoint}`PPoint`:

```anchor FunctorPPoint
instance : Functor PPoint where
  map f p := { x := f p.x, y := f p.y }
```
في هذه الحالة، طُبّقت {anchorName FunctorPPoint}`f` على كلٍّ من {anchorName FunctorPPoint}`x` و{anchorName FunctorPPoint}`y`.
:::

حتى حين يكون النوع الذي يحتويه الدالّي هو نفسه دالّيًا، فإن تطبيق دالة بـ map لا ينزل إلا طبقة واحدة.
أي إنه عند استعمال  {anchorName FunctorPPoint}`map` على {anchorTerm NEPP}`NonEmptyList (PPoint Nat)`، ينبغي أن تأخذ الدالة المطبَّقة {anchorTerm NEPP}`PPoint Nat` وسيطًا لها بدلًا من {moduleName}`Nat`.

يستعمل تعريف الفئة {anchorName FunctorLaws}`Functor` ميزة أخرى من ميزات اللغة لم تُناقَش بعد: تعريفات الطرائق الافتراضية.
عادةً، تحدّد الفئة مجموعة دنيا من العمليات القابلة للتحميل الزائد التي يكون لها معنى معًا، ثم تستعمل دوالّ متعددة الأشكال بوسائط مثيلات ضمنية تبني على العمليات المحمّلة تحميلًا زائدًا لتوفير {term "library"}[مكتبة] أكبر من الميزات.
فمثلًا، تستطيع الدالة {anchorName concat}`concat` {term "concatenation"}[وصل] أي قائمة غير فارغة عناصرها قابلة للإلحاق:

```anchor concat
def concat [Append α] (xs : NonEmptyList α) : α :=
  let rec catList (start : α) : List α → α
    | [] => start
    | (z :: zs) => catList (start ++ z) zs
  catList xs.head xs.tail
```
لكن في بعض الفئات، هناك عمليات يمكن تنفيذها بكفاءة أكبر مع معرفة التفاصيل الداخلية لنوع البيانات.

في هذه الحالات، يمكن توفير تعريف طريقة افتراضي.
ويوفّر تعريف الطريقة الافتراضي تنفيذًا افتراضيًا لطريقة بدلالة الطرائق الأخرى.
لكن منفّذي المثيلات قد يختارون إعادة تعريف هذا الافتراضي بشيء أكفأ.
وتحتوي تعريفات الطرائق الافتراضية على {lit}`:=` في تعريف {kw}`class`.

في حالة {anchorName FunctorDef}`Functor`، لبعض الأنواع طريقة أكفأ لتنفيذ {anchorName FunctorDef}`map` حين تتجاهل الدالة المطبَّقة وسيطها.
والدوال التي تتجاهل وسائطها تُسمّى _{term "constant function"}[دوال ثابتة]_ لأنها تُرجع دائمًا القيمة نفسها.
إليك تعريف {anchorName FunctorDef}`Functor`، حيث لـ {anchorName FunctorDef}`mapConst` تنفيذ افتراضي:

```anchor FunctorDef
class Functor (f : Type → Type) where
  map : {α β : Type} → (α → β) → f α → f β

  mapConst {α β : Type} (x : α) (coll : f β) : f α :=
    map (fun _ => x) coll
```

وكما أن مثيل {anchorName HashableSpec}`Hashable` الذي لا يحترم {moduleName}`BEq` معيب، فإن مثيل {moduleName}`Functor` الذي ينقل البيانات من مواضعها في أثناء تطبيق الدالة معيب أيضًا.
فمثلًا، قد يرمي مثيل {moduleName}`Functor` معيب من أجل {moduleName}`List` وسيطه ويُرجع دائمًا القائمة الفارغة، أو قد يعكس القائمة.
وقد يضع مثيل {moduleName}`Functor` سيّئ من أجل {moduleName}`PPoint` القيمة {anchorTerm FunctorPPointBad}`f x` في كلا الحقلين {anchorName FunctorPPointBad}`x` و{anchorName FunctorPPointBad}`y`، أو يبادل بينهما.
وعلى وجه التحديد، ينبغي أن تتبع مثيلات {anchorName FunctorDef}`Functor` قاعدتين:
 1. تطبيق {term "identity function"}[الدالة المطابقة] بـ map ينبغي أن ينتج الوسيط الأصلي.
 2. تطبيق دالتين مركّبتين بـ map ينبغي أن يكون له الأثر نفسه الذي لتركيب تطبيقَيهما.

وبعبارة أكثر صورية، تقول القاعدة الأولى إن {anchorTerm FunctorLaws}`id <$> x` يساوي {anchorTerm FunctorLaws}`x`.
وتقول القاعدة الثانية إن {anchorTerm FunctorLaws}`map (fun y => f (g y)) x` يساوي {anchorTerm FunctorLaws}`map f (map g x)`.
ويمكن أيضًا كتابة {term "function composition"}[التركيب] {anchorTerm compDef}`f ∘ g` على الصورة {anchorTerm compDef}`fun y => f (g y)`.
وهاتان القاعدتان تمنعان تنفيذات {anchorName FunctorDef}`map` التي تنقل البيانات من مواضعها أو تحذف بعضها.

# رسائل قد تصادفها
%%%
tag := "standard-classes-messages"
file := "standard-classes-messages"
%%%

لا يستطيع Lean اشتقاق مثيلات لكل الفئات.
فمثلًا، الشفرة
```anchor derivingNotFound
deriving instance ToString for NonEmptyList
```
تؤدّي إلى الخطأ الآتي:
```anchorError derivingNotFound
No deriving handlers have been implemented for class `ToString`
```
استدعاء {anchorTerm derivingNotFound}`deriving instance` يجعل Lean يرجع إلى جدول داخلي لمولّدات الشفرة الخاصة بمثيلات فئات الأنواع.
فإذا عُثر على مولّد الشفرة، استُدعي على النوع المعطى لإنشاء المثيل.
أما هذه الرسالة فتعني أنه لم يُعثر على مولّد شفرة من أجل {anchorName derivingNotFound}`ToString`.

# تمارين
%%%
tag := "standard-classes-exercises"
file := "standard-classes-exercises"
%%%

 * اكتب مثيلًا لـ {anchorTerm moreOps}`HAppend (List α) (NonEmptyList α) (NonEmptyList α)` واختبره.
 * نفّذ مثيل {anchorTerm FunctorLaws}`Functor` من أجل نوع بيانات الشجرة الثنائية.
