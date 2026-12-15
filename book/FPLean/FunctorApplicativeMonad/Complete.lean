module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad.ActualDefs"

#doc (Manual) "التعريفات الكاملة" =>
%%%
tag := "complete-definitions"
file := "complete-definitions"
%%%

الآن وقد عُرضت كل ميزات اللغة ذات الصلة، يصف هذا القسم التعريفات الكاملة والأمينة لـ {anchorName HonestFunctor}`Functor` و{anchorName Applicative}`Applicative` و{anchorName Monad}`Monad` كما ترد في {term "standard library"}[المكتبة المعيارية] في Lean.
وتوخّيًا للفهم، لا يُحذف أي تفصيل.

# الفئة Functor
%%%
tag := "complete-functor-definition"
file := "complete-functor-definition"
%%%


يستفيد التعريف الكامل للفئة {anchorName Applicative}`Functor` من {term "universe polymorphism"}[تعددية الأكوان] ومن تنفيذ افتراضي {term "method"}[لطريقة]:

```anchor HonestFunctor
class Functor (f : Type u → Type v) : Type (max (u+1) v) where
  map : {α β : Type u} → (α → β) → f α → f β
  mapConst : {α β : Type u} → α → f β → f α :=
    Function.comp map (Function.const _)
```
في هذا التعريف، {anchorName HonestFunctor}`Function.comp` هي {term "function composition"}[تركيب الدوال]، الذي يُكتب عادةً بالمؤثِّر {lit}`∘`.
و{anchorName HonestFunctor}`Function.const` هي _{term "constant function"}[الدالة الثابتة]_، وهي دالة بوسيطين تتجاهل وسيطها الثاني.
وتطبيق هذه الدالة على {term "argument"}[وسيط] واحد فقط ينتج دالة تُرجع القيمة نفسها دائمًا، وهو ما يفيد حين تطلب {term "API"}[واجهة برمجة] دالةً ولا يحتاج البرنامج إلى حساب نتائج مختلفة لوسائط مختلفة.
ويمكن كتابة نسخة بسيطة من {anchorName HonestFunctor}`Function.const` كما يأتي:

```anchor simpleConst
def simpleConst  (x : α) (_ : β) : α := x
```
واستعمالها بوسيط واحد بوصفها الدالة المعطاة لـ {anchorTerm extras}`List.map` يبيّن فائدتها:
```anchor mapConst
#eval [1, 2, 3].map (simpleConst "same")
```
```anchorInfo mapConst
["same", "same", "same"]
```
وللدالة الفعلية {term "signature"}[التوقيع] الآتي:
```anchorInfo FunctionConstType
Function.const.{u, v} {α : Sort u} (β : Sort v) (a : α) : β → α
```
هنا، {term "type argument"}[الوسيط النوعي] {anchorName HonestFunctor}`β` وسيط صريح، لذا يوفّر التعريف الافتراضي لـ {anchorName HonestFunctor}`mapConst` الوسيط {anchorTerm HonestFunctor}`_` الذي يوجّه Lean إلى العثور على نوع وحيد يُمرَّر إلى {anchorName HonestFunctor}`Function.const` ويجعل البرنامج يجتاز {term "type checking"}[فحص الأنواع].
{anchorTerm unfoldCompConst}`Function.comp map (Function.const _)` مكافئ لـ {anchorTerm unfoldCompConst}`fun (x : α) (y : f β) => map (fun _ => x) y`.

تقع {term "type class"}[فئة الأنواع] {anchorName HonestFunctor}`Functor` في {term "universe"}[كون] هو الأكبر من بين {anchorTerm HonestFunctor}`u+1` و{anchorTerm HonestFunctor}`v`.
وهنا، {anchorTerm HonestFunctor}`u` هو مستوى الأكوان المقبولة وسائطَ لـ {anchorName HonestFunctor}`f`، بينما {anchorTerm HonestFunctor}`v` هو الكون الذي يُرجعه {anchorName HonestFunctor}`f`.
ولمعرفة لماذا يجب أن تكون {term "structure"}[البنية] التي تنفّذ فئة الأنواع {anchorName HonestFunctor}`Functor` في كون أكبر من {anchorTerm HonestFunctor}`u`، ابدأ بتعريف مبسّط للفئة:

```anchor FunctorSimplified
class Functor (f : Type u → Type v) : Type (max (u+1) v) where
  map : {α β : Type u} → (α → β) → f α → f β
```
نوع البنية الخاص بفئة الأنواع هذه مكافئ {term "inductive type"}[للنوع الاستقرائي] الآتي:

```anchor FunctorDatatype
inductive Functor (f : Type u → Type v) : Type (max (u+1) v) where
  | mk : ({α β : Type u} → (α → β) → f α → f β) → Functor f
```
يحتوي تنفيذ الطريقة {lit}`map` الذي يُمرَّر وسيطًا إلى {anchorName FunctorDatatype}`mk` على دالة تأخذ نوعين من {anchorTerm FunctorDatatype}`Type u` وسيطين.
وهذا يعني أن نوع الدالة نفسها يقع في {lit}`Type (u+1)`، لذا يجب أن يكون {anchorName FunctorDatatype}`Functor` أيضًا في مستوى لا يقلّ عن {anchorTerm FunctorDatatype}`u+1`.
وبالمثل، للوسائط الأخرى للدالة نوع مبني بتطبيق {anchorName FunctorDatatype}`f`، لذا يجب أيضًا ألا يقلّ مستواه عن {anchorTerm FunctorDatatype}`v`.
وتشترك كل فئات الأنواع في هذا القسم في هذه الخاصية.

# الفئة Applicative
%%%
tag := "complete-applicative-definition"
file := "complete-applicative-definition"
%%%

فئة الأنواع {anchorName Applicative}`Applicative` مبنية في الواقع من عدد من الفئات الأصغر التي تحتوي كلٌّ منها على بعض الطرائق ذات الصلة.
أولاها {anchorName Applicative}`Pure` و{anchorName Applicative}`Seq`، اللتان تحتويان على {anchorName Applicative}`pure` و{anchorName Seq}`seq` على الترتيب:

```anchor Pure
class Pure (f : Type u → Type v) : Type (max (u+1) v) where
  pure {α : Type u} : α → f α
```

```anchor Seq
class Seq (f : Type u → Type v) : Type (max (u+1) v) where
  seq : {α β : Type u} → f (α → β) → (Unit → f α) → f β
```

إضافة إلى هذه، تعتمد {anchorName Applicative}`Applicative` أيضًا على {anchorName SeqRight}`SeqRight` وعلى فئة مناظرة هي {anchorName SeqLeft}`SeqLeft`:

```anchor SeqRight
class SeqRight (f : Type u → Type v) : Type (max (u+1) v) where
  seqRight : {α β : Type u} → f α → (Unit → f β) → f β
```

```anchor SeqLeft
class SeqLeft (f : Type u → Type v) : Type (max (u+1) v) where
  seqLeft : {α β : Type u} → f α → (Unit → f β) → f α
```

أسهل طريقة لفهم الدالة {anchorName SeqRight}`seqRight`، التي قُدّمت في {ref "alternative"}[القسم عن البدائل والتحقّق]، هي النظر إليها من منظور {term "effect"}[الآثار].
{anchorTerm seqRightSugar (module := Examples.FunctorApplicativeMonad)}`E1 *> E2`، الذي يصير بعد إزالة {term "syntactic sugar"}[السكر النحوي] {anchorTerm seqRightSugar (module := Examples.FunctorApplicativeMonad)}`SeqRight.seqRight E1 (fun () => E2)`، يمكن فهمه على أنه ينفّذ أولًا {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E1`، ثم {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E2`، ولا ينتج إلا نتيجة {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E2`.
وقد تؤدّي الآثار الناتجة عن {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E1` إلى عدم تشغيل {anchorName seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E2`، أو إلى تشغيله عدة مرات.
بل إذا كان لـ {anchorName SeqRight}`f` مثيل {anchorName Monad}`Monad`، فإن {anchorTerm seqRightSugar (module:=Examples.FunctorApplicativeMonad)}`E1 *> E2` مكافئ لـ {lit}`do let _ ← E1; E2`، لكن يمكن استعمال {anchorName SeqRight}`seqRight` مع أنواع مثل {anchorName Validate (module:=Examples.FunctorApplicativeMonad)}`Validate` ليست {term "monad"}[مونادات].

وقريبتها {anchorName SeqLeft}`seqLeft` تشبهها كثيرًا، إلا أن قيمة التعبير الواقع في أقصى اليسار هي التي تُرجَع.
يصير {anchorTerm seqLeftSugar}`E1 <* E2` بعد إزالة السكر النحوي {anchorTerm seqLeftSugar}`SeqLeft.seqLeft E1 (fun () => E2)`.
ونوع {anchorTerm seqLeftType}`SeqLeft.seqLeft` هو {anchorTerm seqLeftType}`f α → (Unit → f β) → f α`، وهو مطابق لنوع {anchorName SeqRight}`seqRight` إلا في أنه يُرجع {anchorTerm SeqLeft}`f α`.
ويمكن فهم {anchorTerm seqLeftSugar}`E1 <* E2` على أنه برنامج ينفّذ أولًا {anchorName seqLeftSugar}`E1`، ثم {anchorName seqLeftSugar}`E2`، ويُرجع النتيجة الأصلية لـ {anchorName seqLeftSugar}`E1`.
وإذا كان لـ {anchorName SeqLeft}`f` مثيل {anchorName Monad}`Monad`، فإن {anchorTerm seqLeftSugar}`E1 <* E2` مكافئ لـ {lit}`do let x ← E1; _ ← E2; pure x`.
وعمومًا، تفيد {anchorName SeqLeft}`seqLeft` في تحديد شروط إضافية على قيمة في سير عمل شبيه {term "validation"}[بالتحقّق] أو {term "parsing"}[بالتحليل] دون تغيير القيمة نفسها.

يوسّع تعريف {anchorName Applicative}`Applicative` كل هذه الفئات، إلى جانب {anchorName Applicative}`Functor`:

```anchor Applicative
class Applicative (f : Type u → Type v)
    extends Functor f, Pure f, Seq f, SeqLeft f, SeqRight f where
  map      := fun x y => Seq.seq (pure x) fun _ => y
  seqLeft  := fun a b => Seq.seq (Functor.map (Function.const _) a) b
  seqRight := fun a b => Seq.seq (Functor.map (Function.const _ id) a) b
```
لا يتطلّب التعريف الكامل لـ {anchorName Applicative}`Applicative` إلا تعريفَي {anchorName Applicative}`pure` و{anchorName Seq}`seq`.
وسبب ذلك أن هناك تعريفات افتراضية لكل الطرائق من {anchorName Applicative}`Functor` و{anchorName SeqLeft}`SeqLeft` و{anchorName SeqRight}`SeqRight`.
ولطريقة {anchorName HonestFunctor}`mapConst` الخاصة بـ {anchorName HonestFunctor}`Functor` تنفيذها الافتراضي الخاص بدلالة {anchorName Applicative}`Functor.map`.
ولا ينبغي {term "override"}[تجاوز] هذه التنفيذات الافتراضية إلا بدوال جديدة مكافئة لها في السلوك لكنها أكثر فاعلية.
وينبغي النظر إلى التنفيذات الافتراضية على أنها {term "specification"}[توصيفات] {term "correctness"}[للصحة]، إلى جانب كونها شفرة تُنشأ تلقائيًا.

التنفيذ الافتراضي لـ {anchorName SeqLeft}`seqLeft` موجز جدًا.
وقد يعطي التعويض عن بعض الأسماء بسكرها النحوي أو بتعريفاتها نظرة أخرى إليه، فإن:
```anchorTerm unfoldMapConstSeqLeft
Seq.seq (Functor.map (Function.const _) a) b
```
يصبح
```anchorTerm unfoldMapConstSeqLeft
fun a b => Seq.seq ((fun x _ => x) <$> a) b
```
كيف ينبغي فهم {anchorTerm unfoldMapConstSeqLeft}`(fun x _ => x) <$> a`؟
هنا، نوع {anchorName unfoldMapConstSeqLeft}`a` هو {anchorTerm unfoldMapConstSeqLeft}`f α`، و{anchorName unfoldMapConstSeqLeft}`f` {term "functor"}[دالي].
فإذا كان {anchorName unfoldMapConstSeqLeft}`f` هو {anchorName extras}`List`، فإن {anchorTerm mapConstList}`(fun x _ => x) <$> [1, 2, 3]` يُقيَّم إلى {anchorTerm mapConstList}`[fun _ => 1, fun _ => 2, fun _ => 3`.
وإذا كان {anchorName unfoldMapConstSeqLeft}`f` هو {anchorName mapConstOption}`Option`، فإن {anchorTerm mapConstOption}`(fun x _ => x) <$> some "hello"` يُقيَّم إلى {anchorTerm mapConstOption}`some (fun _ => "hello")`.
وفي كل حالة، تحلّ محلّ القيم التي في الدالي دوالُّ تُرجع القيمة الأصلية وتتجاهل وسيطها.
وعند تركيبها مع {anchorName Seq}`seq`، تتخلّص هذه الدالة من قيم الوسيط الثاني لـ {anchorName Seq}`seq`.

والتنفيذ الافتراضي لـ {anchorName SeqRight}`seqRight` مشابه جدًا، إلا أن لـ {anchorName FunctionConstType}`Function.const` وسيطًا إضافيًا هو {anchorName Applicative}`id`.
ويمكن فهم هذا التعريف على نحو مماثل، بإدخال بعض السكر النحوي المعتاد أولًا ثم التعويض عن بعض الأسماء بتعريفاتها:
```anchorEvalSteps unfoldMapConstSeqRight
fun a b => Seq.seq (Functor.map (Function.const _ id) a) b
===>
fun a b => Seq.seq ((fun _ => id) <$> a) b
===>
fun a b => Seq.seq ((fun _ => fun x => x) <$> a) b
===>
fun a b => Seq.seq ((fun _ x => x) <$> a) b
```
كيف ينبغي فهم {anchorTerm unfoldMapConstSeqRight}`(fun _ x => x) <$> a`؟
مرة أخرى، الأمثلة مفيدة.
{anchorTerm mapConstIdList}`fun _ x => x) <$> [1, 2, 3]` مكافئ لـ {anchorTerm mapConstIdList}`[fun x => x, fun x => x, fun x => x]`، و{anchorTerm mapConstIdOption}`(fun _ x => x) <$> some "hello"` مكافئ لـ {anchorTerm mapConstIdOption}`some (fun x => x)`.
وبعبارة أخرى، يحافظ {anchorTerm unfoldMapConstSeqRight}`(fun _ x => x) <$> a` على الشكل العام لـ {anchorName unfoldMapConstSeqRight}`a`، لكن {term "identity function"}[الدالة المطابقة] تحلّ محلّ كل قيمة.
ومن منظور الآثار، تقع {term "side effect"}[الآثار الجانبية] لـ {anchorName unfoldMapConstSeqRight}`a`، لكن القيم تُهمَل عند استعماله مع {anchorName Seq}`seq`.

# الفئة Monad
%%%
tag := "complete-monad-definition"
file := "complete-monad-definition"
%%%

كما أن العمليات المكوّنة لـ {anchorName Applicative}`Applicative` مقسَّمة إلى فئات أنواع خاصة بها، فإن لـ {anchorName Bind}`Bind` فئتها الخاصة أيضًا:

```anchor Bind
class Bind (m : Type u → Type v) where
  bind : {α β : Type u} → m α → (α → m β) → m β
```
وتوسّع {anchorName Monad}`Monad` الفئة {anchorName Applicative}`Applicative` بالفئة {anchorName Bind}`Bind`:

```anchor Monad
class Monad (m : Type u → Type v) : Type (max (u+1) v)
    extends Applicative m, Bind m where
  map      f x := bind x (Function.comp pure f)
  seq      f x := bind f fun y => Functor.map y (x ())
  seqLeft  x y := bind x fun a => bind (y ()) (fun _ => pure a)
  seqRight x y := bind x fun _ => y ()
```
يُظهر تتبّع مجموعة الطرائق الموروثة والطرائق الافتراضية من {term "hierarchy"}[الهرمية] كلها أن مثيل {anchorName Monad}`Monad` لا يتطلّب إلا تنفيذَي {anchorName Bind}`bind` و{anchorName Pure}`pure`.
وبعبارة أخرى، تعطي مثيلات {anchorName Monad}`Monad` تلقائيًا تنفيذات لـ {anchorName Seq}`seq` و{anchorName SeqLeft}`seqLeft` و{anchorName SeqRight}`seqRight` و{anchorName HonestFunctor}`map` و{anchorName HonestFunctor}`mapConst`.
ومن منظور حدود واجهة البرمجة، يحصل كل نوع له مثيل {anchorName Monad}`Monad` على مثيلات لـ {anchorName Bind}`Bind` و{anchorName Pure}`Pure` و{anchorName Seq}`Seq` و{anchorName Applicative}`Functor` و{anchorName SeqLeft}`SeqLeft` و{anchorName SeqRight}`SeqRight`.


# تمارين
%%%
tag := "complete-functor-applicative-monad-exercises"
file := "complete-functor-applicative-monad-exercises"
%%%

 1. افهم التنفيذات الافتراضية لـ {anchorName HonestFunctor}`map` و{anchorName Seq}`seq` و{anchorName SeqLeft}`seqLeft` و{anchorName SeqRight}`seqRight` في {anchorName Monad}`Monad` بالعمل على أمثلة مثل {anchorName mapConstOption}`Option` و{anchorName ApplicativeExcept (module:=Examples.FunctorApplicativeMonad)}`Except`. وبعبارة أخرى، عوّض بتعريفاتها لـ {anchorName Bind}`bind` و{anchorName Pure}`pure` في التعريفات الافتراضية، ثم بسّطها لاستعادة نسخ {anchorName HonestFunctor}`map` و{anchorName Seq}`seq` و{anchorName SeqLeft}`seqLeft` و{anchorName SeqRight}`seqRight` التي كانت ستُكتب يدويًا.
 2. على الورق أو في ملف نصي، برهِن لنفسك أن التنفيذين الافتراضيين لـ {anchorName HonestFunctor}`map` و{anchorName Seq}`seq` يحقّقان عقدَي {anchorName Applicative}`Functor` و{anchorName Applicative}`Applicative`. وفي هذه الحجّة، يُسمح لك باستعمال القواعد من عقد {anchorName Monad}`Monad` وكذلك {term "evaluation"}[تقييم] التعابير العادي.
