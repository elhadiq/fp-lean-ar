module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "{term \"applicative functor\"}[الداليات التطبيقية]" =>
%%%
tag := "applicative"
file := "applicative"
%%%

_{term "applicative functor"}[الدالي التطبيقي]_ {term "functor"}[دالي] تتاح له عمليتان إضافيتان: {anchorName ApplicativeOption}`pure` و{anchorName ApplicativeOption}`seq`.
{anchorName ApplicativeOption}`pure` هو المؤثِّر نفسه المستعمل في {anchorName ApplicativeLaws}`Monad`، لأن {anchorName ApplicativeLaws}`Monad` في الواقع يرث من {anchorName ApplicativeOption}`Applicative`.
و{anchorName ApplicativeOption}`seq` تشبه {anchorName FunctorNames}`map` كثيرًا: فهي تسمح باستعمال دالة لتحويل محتويات {term "datatype"}[نوع بيانات].
لكن مع {anchorName ApplicativeOption}`seq`، تكون الدالة نفسها محتواة في نوع البيانات: {anchorTerm seqType}`f (α → β) → (Unit → f α) → f β`.
ووجود الدالة تحت النوع {anchorName seqType}`f` يسمح لمثيل {anchorName ApplicativeOption}`Applicative` بالتحكم في كيفية تطبيق الدالة، بينما تطبّق {anchorName FunctorNames}`Functor.map` الدالة بلا شرط.
ونوع {term "argument"}[الوسيط] الثاني يبدأ بـ {anchorTerm seqType}`Unit →` ليسمح لتعريف {anchorName ApplicativeOption}`seq` {term "short-circuiting"}[بقطع التقييم مبكرًا] في الحالات التي لن تُطبَّق فيها الدالة أبدًا.

يمكن رؤية فائدة هذا القطع المبكر في مثيل {anchorTerm ApplicativeOption}`Applicative Option`:

```anchor ApplicativeOption
instance : Applicative Option where
  pure x := .some x
  seq f x :=
    match f with
    | none => none
    | some g => g <$> x ()
```
في هذه الحالة، إذا لم تكن هناك دالة تطبّقها {anchorName ApplicativeOption}`seq`، فلا حاجة إلى حساب وسيطها، لذا لا تُستدعى {anchorName ApplicativeOption}`x` أبدًا.
والاعتبار نفسه وراء مثيل {anchorName ApplicativeExcept}`Applicative` من أجل {anchorName ApplicativeExcept}`Except`:

```anchor ApplicativeExcept
instance : Applicative (Except ε) where
  pure x := .ok x
  seq f x :=
    match f with
    | .error e => .error e
    | .ok g => g <$> x ()
```
يعتمد هذا القطع المبكر فقط على بنية {anchorName AlternativeOption}`Option` أو {anchorName ApplicativeExcept}`Except` التي _تحيط_ بالدالة، لا على الدالة نفسها.

يمكن النظر إلى {term "monad"}[المونادات] على أنها طريقة لإدخال فكرة تنفيذ {term "statement (programming)"}[التعليمات] بالتتابع في {term "pure functional language"}[لغة دالية نقية].
فنتيجة تعليمة ما يمكن أن تؤثّر في التعليمات التي تُنفَّذ بعدها.
ويمكن رؤية ذلك في نوع {anchorName bindType}`bind`: {anchorTerm bindType}`m α → (α → m β) → m β`.
فالقيمة الناتجة عن التعليمة الأولى مُدخَل لدالة تحسب التعليمة التالية المطلوب تنفيذها.
والاستعمالات المتتالية لـ {anchorName bindType}`bind` تشبه سلسلة من التعليمات في لغة برمجة {term "imperative"}[أمرية]، و{anchorName bindType}`bind` من القوة بحيث تكفي لتنفيذ {term "control structure"}[بنى تحكّم] مثل التعليمات الشرطية و{term "loop"}[الحلقات].

وباتّباع هذا التشبيه، يعبّر {anchorName ApplicativeId}`Applicative` عن {term "function application"}[تطبيق الدوال] في لغة لها {term "side effect"}[آثار جانبية].
ففي لغات مثل Kotlin أو C#‎، تُقيَّم وسائط الدالة من اليسار إلى اليمين.
والآثار الجانبية التي تُحدثها الوسائط الأولى تقع قبل التي تُحدثها الوسائط اللاحقة.
لكن الدالة ليست من القوة بحيث تنفّذ مؤثِّرات مخصَّصة ذات قطع مبكر تعتمد على _قيمة_ وسيط بعينها.

في العادة، لا تُستدعى {anchorName ApplicativeExtendsFunctorOne}`seq` مباشرةً.
وإنما يُستعمل المؤثِّر {lit}`<*>`.
يغلّف هذا المؤثِّر وسيطه الثاني في {lit}`fun () => ...`، مما يبسّط موضع الاستدعاء.
وبعبارة أخرى، {anchorTerm seqSugar}`E1 <*> E2` {term "syntactic sugar"}[سكر نحوي] لـ {anchorTerm seqSugar}`Seq.seq E1 (fun () => E2)`.


الميزة الأساسية التي تسمح باستعمال {anchorName ApplicativeExtendsFunctorOne}`seq` مع وسائط متعددة هي أن دالة Lean متعددة الوسائط هي في الحقيقة دالة بوسيط واحد تُرجع دالة أخرى تنتظر بقية الوسائط.
وبعبارة أخرى، إذا كان الوسيط الأول لـ {anchorName ApplicativeExtendsFunctorOne}`seq` ينتظر وسائط متعددة، فإن نتيجة {anchorName ApplicativeExtendsFunctorOne}`seq` ستنتظر البقية.
فمثلًا، يمكن أن يكون نوع {anchorTerm somePlus}`some Plus.plus` هو {anchorTerm somePlus}`Option (Nat → Nat → Nat)`.
وتوفير وسيط واحد، {anchorTerm somePlusFour}`some Plus.plus <*> some 4`، ينتج النوع {anchorTerm somePlusFour}`Option (Nat → Nat)`.
وهذا نفسه يمكن استعماله مع {anchorName ApplicativeExtendsFunctorOne}`seq`، لذا فإن نوع {anchorTerm somePlusFourSeven}`some Plus.plus <*> some 4 <*> some 7` هو {anchorTerm somePlusFourSeven}`Option Nat`.

ليس كل دالي تطبيقيًا.
يشبه {anchorName Pair}`Pair` {term "product type"}[نوع الجداء] المضمَّن {anchorName names}`Prod`:

```anchor Pair
structure Pair (α β : Type) : Type where
  first : α
  second : β
```
ومثل {anchorName ApplicativeExcept}`Except`، نوع {anchorTerm PairType}`Pair` هو {anchorTerm PairType}`Type → Type → Type`.
وهذا يعني أن نوع {anchorTerm FunctorPair}`Pair α` هو {anchorTerm PairType}`Type → Type`، وأن مثيل {anchorName FunctorPair}`Functor` ممكن:

```anchor FunctorPair
instance : Functor (Pair α) where
  map f x := ⟨x.first, f x.second⟩
```
ويلتزم هذا المثيل بعقد {anchorName FunctorPair}`Functor`.

الخاصيتان المطلوب التحقّق منهما هما {anchorEvalStep checkPairMapId 0}`id <$> Pair.mk x y`{lit}` = `{anchorEvalStep checkPairMapId 2}`Pair.mk x y` و{anchorEvalStep checkPairMapComp1 0}`f <$> g <$> Pair.mk x y`{lit}` = `{anchorEvalStep checkPairMapComp2 0}`(f ∘ g) <$> Pair.mk x y`.
يمكن التحقّق من الخاصية الأولى بمجرد تتبّع خطوات تقييم الطرف الأيسر، وملاحظة أنه يُقيَّم إلى الطرف الأيمن:
```anchorEvalSteps checkPairMapId
id <$> Pair.mk x y
===>
Pair.mk x (id y)
===>
Pair.mk x y
```
ويمكن التحقّق من الثانية بتتبّع خطوات كلا الطرفين، وملاحظة أنهما ينتجان النتيجة نفسها:
```anchorEvalSteps checkPairMapComp1
f <$> g <$> Pair.mk x y
===>
f <$> Pair.mk x (g y)
===>
Pair.mk x (f (g y))
```
```anchorEvalSteps checkPairMapComp2
(f ∘ g) <$> Pair.mk x y
===>
Pair.mk x ((f ∘ g) y)
===>
Pair.mk x (f (g y))
```

لكن محاولة تعريف مثيل {anchorName ApplicativeExcept}`Applicative` لا تنجح بالقدر نفسه.
فسيتطلّب ذلك تعريفًا لـ {anchorName Pairpure (show := pure)}`Pair.pure`:
```anchor Pairpure
def Pair.pure (x : β) : Pair α β := _
```
```anchorError Pairpure
don't know how to synthesize placeholder
context:
β α : Type
x : β
⊢ Pair α β
```
توجد في {term "scope"}[النطاق] قيمة من النوع {anchorName Pairpure2}`β` (وهي {anchorName Pairpure2}`x`)، وتوحي رسالة الخطأ الناتجة عن الشرطة السفلية بأن الخطوة التالية استعمال {term "constructor"}[المُنشئ] {anchorName Pairpure2}`Pair.mk`:
```anchor Pairpure2
def Pair.pure (x : β) : Pair α β := Pair.mk _ x
```
```anchorError Pairpure2
don't know how to synthesize placeholder for argument `first`
context:
β α : Type
x : β
⊢ α
```
للأسف، لا يوجد {anchorName Pairpure2}`α` متاح.
ولأن {anchorName Pairpure2 (show := pure)}`Pair.pure` ينبغي أن تعمل من أجل _كل الأنواع الممكنة_ {anchorName Pairpure2}`α` لتعريف مثيل {anchorTerm ApplicativePair}`Applicative (Pair α)`، فهذا مستحيل.
ففي النهاية، يستطيع {term "caller"}[المستدعي] أن يختار لـ {anchorName Pairpure2}`α` النوع {anchorName ApplicativePair}`Empty`، الذي ليس له أي قيم على الإطلاق.

# دالي تطبيقي غير مونادي
%%%
tag := "validate"
file := "validate"
%%%

عند {term "validation"}[التحقّق] من صحة ما أدخله المستعمل في استمارة، يُعدّ الأفضل عمومًا تقديم أخطاء كثيرة دفعةً واحدة، بدلًا من خطأ واحد في كل مرة.
فهذا يتيح للمستعمل نظرة شاملة على ما يلزم لإرضاء الحاسوب، بدلًا من أن يشعر بالمضايقة وهو يصحّح الأخطاء حقلًا حقلًا.

ومن الناحية المثالية، يكون التحقّق من مُدخَلات المستعمل ظاهرًا في نوع الدالة التي تُجري التحقّق.
فينبغي أن تُرجع نوع بيانات محدّدًا؛ فالتحقّق من أن مربّع نص يحتوي على عدد ينبغي، مثلًا، أن يُرجع نوعًا عدديًا فعليًا.
ويمكن لإجراء التحقّق أن يرمي {term "exception"}[استثناءً] حين لا يجتاز المُدخَل التحقّق.
لكن للاستثناءات عيبًا كبيرًا: فهي تُنهي البرنامج عند أول خطأ، مما يجعل مراكمة قائمة من الأخطاء مستحيلة.

ومن جهة أخرى، فإن نمط التصميم الشائع القائم على مراكمة قائمة من الأخطاء ثم الفشل حين لا تكون فارغة يطرح مشكلات أيضًا.
فسلسلة طويلة متداخلة من تعليمات {kw}`if` التي تتحقّق من كل قسم فرعي من بيانات المُدخَل صعبة الصيانة، ومن السهل أن تضيع رسالة خطأ أو اثنتان.
ومن الناحية المثالية، يمكن إجراء التحقّق باستعمال {term "API"}[واجهة برمجة] تتيح إرجاع قيمة جديدة، ومع ذلك تتتبّع رسائل الخطأ وتراكمها تلقائيًا.

يوفّر دالي تطبيقي يُسمّى {anchorName Validate}`Validate` إحدى طرق تنفيذ هذا الأسلوب من واجهات البرمجة.
ومثل الموناد {anchorName ApplicativeExcept}`Except`، يسمح {anchorName Validate}`Validate` ببناء قيمة جديدة تصف بدقة البيانات التي جرى التحقّق منها.
وخلافًا لـ {anchorName ApplicativeExcept}`Except`، فإنه يسمح بمراكمة أخطاء متعددة، دون خطر نسيان فحص ما إذا كانت القائمة فارغة.

## مُدخَلات المستعمل
%%%
tag := "user-input"
file := "user-input"
%%%
مثالًا على مُدخَلات المستعمل، خذ {term "structure"}[البنية] الآتية:

```anchor RawInput
structure RawInput where
  name : String
  birthYear : String
```
منطق العمل المطلوب تنفيذه هو الآتي:
 1. لا يجوز أن يكون الاسم فارغًا
 2. يجب أن تكون سنة الميلاد عددية وغير سالبة
 3. يجب أن تكون سنة الميلاد أكبر من 1900، وأصغر من السنة التي يجري فيها التحقّق من الاستمارة أو مساوية لها

سيتطلّب تمثيل هذه الشروط بنوع بيانات ميزة جديدة تُسمّى _{term "subtype"}[الأنواع الفرعية]_.
وبهذه الأداة، يمكن كتابة إطار للتحقّق يستعمل داليًا تطبيقيًا لتتبّع الأخطاء، ويمكن تنفيذ هذه القواعد في هذا الإطار.

## {term "subtype"}[الأنواع الفرعية]
%%%
tag := "subtypes"
file := "subtypes"
%%%

أسهل طريقة لتمثيل هذه الشروط تستعين بنوع إضافي من Lean يُسمّى {anchorName Subtype}`Subtype`:

```anchor Subtype
structure Subtype {α : Type} (p : α → Prop) where
  val : α
  property : p val
```
لهذه البنية {term "type parameter"}[معاملان نوعيان]: معامل ضمني هو نوع البيانات {anchorName Subtype}`α`، ومعامل صريح {anchorName Subtype}`p` هو {term "predicate"}[محمول] على {anchorName Subtype}`α`.
_المحمول_ عبارة منطقية فيها متغيّر يمكن أن تحلّ محلّه قيمة لتنتج عبارة فعلية، مثل {ref "overloading-indexing"}[معامل {moduleName}`GetElem`] الذي يصف ما يعنيه أن يكون {term "index"}[الفهرس] داخل الحدود عند البحث.
وفي حالة {anchorName Subtype}`Subtype`، يقتطع المحمول {term "subset"}[مجموعة جزئية] من قيم {anchorName Subtype}`α` يصدق عليها المحمول.
وحقلا البنية هما، على الترتيب، قيمة من {anchorName Subtype}`α`، و{term "evidence"}[دليل] على أن القيمة تحقّق المحمول {anchorName Subtype}`p`.
ولدى Lean {term "syntax"}[صياغة] خاصة لـ {anchorName Subtype}`Subtype`.
فإذا كان نوع {anchorName Subtype}`p` هو {anchorTerm Subtype}`α → Prop`، فيمكن أيضًا كتابة النوع {anchorTerm subtypeSugarIn}`Subtype p` هكذا: {anchorTerm subtypeSugar}`{x : α // p x}`، أو حتى {anchorTerm subtypeSugar2}`{x // p x}` حين يمكن استنتاج النوع {anchorName Subtype}`α` تلقائيًا.

{ref "positive-numbers"}[تمثيل الأعداد الموجبة بأنواع استقرائية] واضح وسهل البرمجة به.
لكن له عيبًا أساسيًا.
فمع أن لـ {anchorName names}`Nat` و{anchorName names}`Int` بنية {term "inductive type"}[أنواع استقرائية] عادية من منظور برامج Lean، فإن {term "compiler"}[المترجِم] يعاملهما معاملة خاصة، ويستعمل لتنفيذهما مكتبات سريعة للأعداد {term "arbitrary precision"}[ذات الدقة الاعتباطية].
وليس هذا حال الأنواع الإضافية التي يعرّفها المستعمل.
لكن نوعًا فرعيًا من {anchorName names}`Nat` يقصره على الأعداد غير الصفرية يسمح للنوع الجديد باستعمال التمثيل الفعّال، مع بقاء الصفر مستبعدًا {term "compile time"}[وقت الترجمة]:

```anchor FastPos
def FastPos : Type := {x : Nat // x > 0}
```

أصغر عدد موجب سريع هو الواحد أيضًا.
لكنه الآن، بدلًا من أن يكون مُنشئًا لنوع استقرائي، مثيل بنية يُبنى {term "angle brackets"}[بالأقواس الزاوية].
الوسيط الأول هو {anchorName FastPos}`Nat` الكامن، والوسيط الثاني دليل على أن {anchorName FastPos}`Nat` المذكور أكبر من الصفر:

```anchor one
def one : FastPos := ⟨1, by decide⟩
```
القضية {anchorTerm onep}`1 > 0` {term "decidable"}[قابلة للتقرير]، لذا ينتج {term "tactic"}[التكتيك] {tactic}`decide` الدليل اللازم.
ومثيل {anchorName OfNatFastPos}`OfNat` يشبه كثيرًا مثيل {anchorName Pos (module:=Examples.Classes)}`Pos`، إلا أنه يستعمل برهانًا قصيرًا بالتكتيكات لتوفير دليل على أن {lit}`n + 1 > 0`:

```anchor OfNatFastPos
instance : OfNat FastPos (n + 1) where
  ofNat := ⟨n + 1, by simp⟩
```
هنا، يلزم {tactic}`simp` لأن {tactic}`decide` يتطلّب قيمًا معيّنة، بينما القضية المعنيّة هي {anchorTerm OfNatFastPosp}`n + 1 > 0`.

الأنواع الفرعية سلاح ذو حدّين.
فهي تسمح بتمثيل فعّال لقواعد التحقّق، لكنها تنقل عبء الحفاظ على هذه القواعد إلى مستعملي {term "library"}[المكتبة]، الذين عليهم أن _يبرهنوا_ أنهم لا يخلّون {term "invariant"}[بلامتغيّرات] مهمّة.
وعمومًا، من الجيد استعمالها داخليًا في المكتبة، مع تزويد المستعملين بواجهة برمجة تضمن تلقائيًا تحقّق كل اللامتغيّرات، وتكون أي براهين لازمة داخلية في المكتبة.

يتطلّب فحص ما إذا كانت قيمة من النوع {anchorName NatFastPosRemarks}`α` تنتمي إلى النوع الفرعي {anchorTerm NatFastPosRemarks}`{x : α // p x}` عادةً أن تكون القضية {anchorTerm NatFastPosRemarks}`p x` قابلة للتقرير.
ويصف {ref "equality-and-ordering"}[القسم عن فئات المساواة والترتيب] كيف يمكن استعمال القضايا القابلة للتقرير مع {kw}`if`.
وعند استعمال {kw}`if` مع قضية قابلة للتقرير، يمكن إعطاء اسم.
ففي {term "branch"}[فرع] {kw}`then`، يُربط الاسم بدليل على أن القضية صادقة، وفي فرع {kw}`else`، يُربط بدليل على أن القضية كاذبة.
ويفيد هذا عند فحص ما إذا كان {anchorName NatFastPos}`Nat` معيّن موجبًا:

```anchor NatFastPos
def Nat.asFastPos? (n : Nat) : Option FastPos :=
  if h : n > 0 then
    some ⟨n, h⟩
  else none
```
في فرع {kw}`then`، تُربط {anchorName NatFastPos}`h` بدليل على أن {anchorTerm NatFastPos}`n > 0`، ويمكن استعمال هذا الدليل وسيطًا ثانيًا لمُنشئ {anchorName Subtype}`Subtype`.


## المُدخَل المتحقَّق منه
%%%
tag := "validated-input"
file := "validated-input"
%%%

المُدخَل المتحقَّق منه بنية تعبّر عن منطق العمل باستعمال تقنيات متعددة:
 * نوع البنية نفسه يرمّز السنة التي جرى فيها التحقّق من صلاحيته، فلا يكون {anchorTerm CheckedInputEx}`CheckedInput 2019` هو النوع نفسه الذي هو {anchorTerm CheckedInputEx}`CheckedInput 2020`
 * سنة الميلاد ممثَّلة بـ {anchorName CheckedInput}`Nat` بدلًا من {anchorName CheckedInput}`String`
 * تُستعمل الأنواع الفرعية لتقييد القيم المسموح بها في حقلَي الاسم وسنة الميلاد

```anchor CheckedInput
structure CheckedInput (thisYear : Nat) : Type where
  name : {n : String // n ≠ ""}
  birthYear : {y : Nat // y > 1900 ∧ y ≤ thisYear}
```

:::paragraph
ينبغي أن يأخذ المتحقِّق من المُدخَل السنة الحالية و{anchorName RawInput}`RawInput` وسيطين، وأن يُرجع إما مُدخَلًا متحقَّقًا منه وإما إخفاقًا واحدًا على الأقل في التحقّق.
ويمثّل هذا النوع {anchorName Validate}`Validate`:
```anchor Validate
inductive Validate (ε α : Type) : Type where
  | ok : α → Validate ε α
  | errors : NonEmptyList ε → Validate ε α
```
وهو يشبه {anchorName ApplicativeExcept}`Except` كثيرًا.
والفرق الوحيد أن المُنشئ {anchorName Validate}`errors` قد يحتوي على أكثر من إخفاق واحد.
:::

{anchorName Validate}`Validate` دالي.
وتطبيق دالة عليه بـ map يحوّل أي قيمة ناجحة قد تكون موجودة، تمامًا كما في مثيل {anchorName FunctorValidate}`Functor` من أجل {anchorName ApplicativeExcept}`Except`:

```anchor FunctorValidate
instance : Functor (Validate ε) where
  map f
   | .ok x => .ok (f x)
   | .errors errs => .errors errs
```

وبين مثيل {anchorName ApplicativeValidate}`Applicative` من أجل {anchorName ApplicativeValidate}`Validate` والمثيل من أجل {anchorName ApplicativeExcept}`Except` فرق مهمّ: فبينما ينتهي المثيل من أجل {anchorName ApplicativeExcept}`Except` عند أول خطأ يصادفه، يحرص المثيل من أجل {anchorName ApplicativeValidate}`Validate` على مراكمة كل الأخطاء من فرعَي الدالة والوسيط _كليهما_:

```anchor ApplicativeValidate
instance : Applicative (Validate ε) where
  pure := .ok
  seq f x :=
    match f with
    | .ok g => g <$> (x ())
    | .errors errs =>
      match x () with
      | .ok _ => .errors errs
      | .errors errs' => .errors (errs ++ errs')
```

:::paragraph
استعمال {anchorName ApplicativeValidate}`.errors` مع مُنشئ {anchorName Validate}`NonEmptyList` فيه بعض الإسهاب.
و{term "helper function"}[الدوال المساعدة] مثل {anchorName reportError}`reportError` تجعل الشفرة أسهل قراءةً.
وفي هذا التطبيق، ستتألّف تقارير الأخطاء من أسماء حقول مقرونة برسائل:

```anchor Field
def Field := String
```

```anchor reportError
def reportError (f : Field) (msg : String) : Validate (Field × String) α :=
  .errors { head := (f, msg), tail := [] }
```
:::

يسمح مثيل {anchorName ApplicativeValidate}`Applicative` من أجل {anchorName ApplicativeValidate}`Validate` بكتابة إجراءات فحص كل حقل على حدة ثم تركيبها.
يتمثّل فحص الاسم في التأكّد من أن السلسلة النصية غير فارغة، ثم إرجاع دليل على ذلك في صورة {anchorName Subtype}`Subtype`.
ويستعمل هذا نسخة {kw}`if` التي تربط الدليل باسم:

```anchor checkName
def checkName (name : String) :
    Validate (Field × String) {n : String // n ≠ ""} :=
  if h : name = "" then
    reportError "name" "Required"
  else pure ⟨name, h⟩
```
في فرع {kw}`then`، تُربط {anchorName checkName}`h` بدليل على أن {anchorTerm checkName}`name = ""`، بينما تُربط بدليل على أن {lit}`¬name = ""` في فرع {kw}`else`.

من المؤكّد أن بعض أخطاء التحقّق تجعل فحوصًا أخرى مستحيلة.
فمثلًا، لا معنى لفحص ما إذا كان حقل سنة الميلاد أكبر من 1900 إذا كتب مستعمل مرتبك الكلمة {anchorTerm checkDavidSyzygy}`"syzygy"` بدلًا من عدد.
ولا معنى لفحص المجال المسموح به للعدد إلا بعد التأكّد من أن الحقل يحتوي فعلًا على عدد.
ويمكن التعبير عن ذلك باستعمال الدالة {anchorName ValidateAndThen (show := andThen)}`Validate.andThen`:

```anchor ValidateAndThen
def Validate.andThen (val : Validate ε α)
    (next : α → Validate ε β) : Validate ε β :=
  match val with
  | .errors errs => .errors errs
  | .ok x => next x
```
مع أن {term "type signature"}[بصمة نوع] هذه الدالة تجعلها صالحة للاستعمال بوصفها {anchorName bindType}`bind` في مثيل {anchorTerm bindType}`Monad`، فهناك أسباب وجيهة لعدم فعل ذلك.
وهي موصوفة {ref "additional-stipulations"}[في القسم الذي يصف عقد {anchorName ApplicativeExcept}`Applicative`].

لفحص أن سنة الميلاد عدد، تفيد دالة مضمَّنة تُسمّى {anchorTerm CheckedInputEx}`String.Slice.toNat? : String.Slice → Option Nat`.
والأيسر للمستعمل إزالة {term "whitespace"}[الفواصل البيضاء] في البداية والنهاية أولًا باستعمال {anchorName CheckedInputEx}`String.trimAscii`:

```anchor checkYearIsNat
def checkYearIsNat (year : String) : Validate (Field × String) Nat :=
  match year.trimAscii.toNat? with
  | none => reportError "birth year" "Must be digits"
  | some n => pure n
```

:::paragraph
وللتحقّق من أن السنة المعطاة ضمن المجال المتوقَّع، يحين وقت الاستعمالات المتداخلة لشكل {kw}`if` الذي يوفّر الدليل:

```anchor checkBirthYear
def checkBirthYear (thisYear year : Nat) :
    Validate (Field × String) {y : Nat // y > 1900 ∧ y ≤ thisYear} :=
  if h : year > 1900 then
    if h' : year ≤ thisYear then
      pure ⟨year, by simp [*]⟩
    else reportError "birth year" s!"Must be no later than {thisYear}"
  else reportError "birth year" "Must be after 1900"
```
:::

:::paragraph
وأخيرًا، يمكن تركيب هذه المكوّنات الثلاثة باستعمال {anchorTerm checkInput}`<*>`:

```anchor checkInput
def checkInput (year : Nat) (input : RawInput) :
    Validate (Field × String) (CheckedInput year) :=
  pure CheckedInput.mk <*>
    checkName input.name <*>
    (checkYearIsNat input.birthYear).andThen fun birthYearAsNat =>
      checkBirthYear year birthYearAsNat
```
:::

:::paragraph
يُظهر اختبار {anchorName checkDavid1984}`checkInput` أنها تستطيع فعلًا إرجاع ملاحظات متعددة:
```anchor checkDavid1984
#eval checkInput 2023 {name := "David", birthYear := "1984"}
```
```anchorInfo checkDavid1984
Validate.ok { name := "David", birthYear := 1984 }
```
```anchor checkBlank2045
#eval checkInput 2023 {name := "", birthYear := "2045"}
```
```anchorInfo checkBlank2045
Validate.errors { head := ("name", "Required"), tail := [("birth year", "Must be no later than 2023")] }
```
```anchor checkDavidSyzygy
#eval checkInput 2023 {name := "David", birthYear := "syzygy"}
```
```anchorInfo checkDavidSyzygy
Validate.errors { head := ("birth year", "Must be digits"), tail := [] }
```
:::

يوضّح التحقّق من الاستمارات بـ {anchorName checkInput}`checkInput` مزيّة أساسية لـ {anchorName ApplicativeNames}`Applicative` على {anchorName MonadExtends}`Monad`.
فلأن {lit}`>>=` يوفّر من القوة ما يكفي لتعديل تنفيذ بقية البرنامج بناءً على القيمة الناتجة عن الخطوة الأولى، فإنه _يجب_ أن يتلقّى قيمة من الخطوة الأولى ليمرّرها.
وإذا لم يتلقَّ أي قيمة (لوقوع خطأ مثلًا)، فلا يستطيع {lit}`>>=` تنفيذ بقية البرنامج.
ويبيّن {anchorName Validate}`Validate` لماذا قد يفيد تشغيل بقية البرنامج على أي حال: ففي الحالات التي لا تكون فيها البيانات السابقة لازمة، قد ينتج تشغيل بقية البرنامج معلومات مفيدة (وهي في هذه الحالة مزيد من أخطاء التحقّق).
فالمؤثِّر {lit}`<*>` الخاص بـ {anchorName ApplicativeNames}`Applicative` يمكنه تشغيل وسيطَيه كليهما قبل إعادة تركيب النتائج.
وبالمثل، يفرض {lit}`>>=` التنفيذ المتتابع.
فيجب أن تكتمل كل خطوة قبل أن تُشغَّل التالية.
وهذا مفيد عمومًا، لكنه يجعل من المستحيل التنفيذ {term "parallelism"}[المتوازي] لخيوط مختلفة، وهو ما ينشأ طبيعيًا من تبعيات البيانات الفعلية في البرنامج.
فالتجريد الأقوى مثل {anchorName MonadExtends}`Monad` يزيد المرونة المتاحة لمستهلك واجهة البرمجة، لكنه ينقص المرونة المتاحة لمنفّذها.
