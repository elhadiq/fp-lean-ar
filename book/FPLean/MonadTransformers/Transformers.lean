module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Defs"

#doc (Manual) "عُدّة لبناء {term \"monad\"}[المونادات]" =>
%%%
file := "A-Monad-Construction-Kit"
%%%

ليس {anchorName m}`ReaderT` هو {term "monad transformer"}[محوِّل المونادات] المفيد الوحيد، بل هو أبعد ما يكون عن ذلك.
يصف هذا القسم عددًا من المحوِّلات الإضافية.
يتكوّن كل محوِّل مونادات مما يأتي:
 1. تعريف أو {term "datatype"}[نوع بيانات] {anchorName general}`T` يأخذ مونادًا {term "argument"}[وسيطًا].
    وينبغي أن يكون نوعه مثل {anchorTerm general}`(Type u → Type v) → Type u → Type v`، وإن كان يمكنه قبول وسائط إضافية قبل الموناد.
 2. {term "instance"}[مثيل] {anchorName general}`Monad` من أجل {anchorTerm general}`T m` يعتمد على مثيل {anchorTerm general}`Monad m`. وهذا يتيح استعمال الموناد المحوَّل مونادًا.
 3. مثيل {anchorName general}`MonadLift` ينقل الإجراءات من النوع {anchorTerm general}`m α` إلى إجراءات من النوع {anchorTerm general}`T m α`، من أجل مونادات اعتباطية {anchorName general}`m`. وهذا يتيح استعمال إجراءات من الموناد الأساسي في الموناد المحوَّل.

وفضلًا عن ذلك، ينبغي أن يلتزم مثيل {anchorName general}`Monad` الخاص بالمحوِّل بعقد {anchorName general}`Monad`، على الأقل إذا كان مثيل {anchorName general}`Monad` الأساسي يلتزم به.
وإضافة إلى ذلك، ينبغي أن يكون {anchorTerm general}`monadLift (pure x : m α)` مكافئًا لـ {anchorTerm general}`pure x` في الموناد المحوَّل، وينبغي أن تتوزّع {anchorName general}`monadLift` على {anchorName MonadStateT}`bind` بحيث يكون {anchorTerm general}`monadLift (x >>= f : m α)` مثل {anchorTerm general}`(monadLift x : m α) >>= fun y => monadLift (f y)`.

تعرّف محوِّلات مونادات كثيرة إضافةً إلى ذلك {term "type class"}[فئات أنواع] على نمط {anchorName m}`MonadReader` تصف {term "effect"}[الآثار] الفعلية المتاحة في الموناد.
ويمكن أن يوفّر هذا مرونة أكبر: فهو يسمح بكتابة برامج تعتمد على {term "interface"}[واجهة] فقط، ولا تفرض أن يكون الموناد الأساسي منفَّذًا بمحوِّل معيّن.
ففئات الأنواع وسيلة تعبّر بها البرامج عن متطلّباتها، ومحوِّلات المونادات وسيلة مريحة لتلبية هذه المتطلّبات.


# الفشل مع {lit}`OptionT`
%%%
tag := "OptionT"
file := "OptionT"
%%%

للفشل، الذي يمثّله الموناد {anchorName OptionExcept}`Option`، و{term "exception"}[للاستثناءات]، التي يمثّلها الموناد {anchorName M1eval}`Except`، محوِّلان مقابلان.
وفي حالة {anchorName OptionTdef}`Option`، يمكن إضافة الفشل إلى موناد بجعله يحتوي على قيم من النوع {anchorTerm OptionTdef}`Option α` حيث كان سيحتوي لولا ذلك على قيم من النوع {anchorName OptionTdef}`α`.
فمثلًا، يمثّل {anchorTerm m}`IO (Option α)` إجراءات {anchorName m}`IO` التي لا تُرجع دائمًا قيمة من النوع {anchorName m}`α`.
وهذا يوحي بتعريف محوِّل المونادات {anchorName OptionTdef}`OptionT`:

```anchor OptionTdef
def OptionT (m : Type u → Type v) (α : Type u) : Type v :=
  m (Option α)
```

مثالًا على عمل {anchorName OptionTdef}`OptionT`، خذ برنامجًا يطرح على المستعمل أسئلة.
تطلب الدالة {anchorName getSomeInput}`getSomeInput` سطرًا من {term "input"}[المُدخَل] وتزيل {term "whitespace"}[الفواصل البيضاء] من طرفيه.
فإذا كان المُدخَل المشذَّب الناتج غير فارغ، أُرجع، لكن الدالة تفشل إذا لم تكن هناك محارف غير الفواصل البيضاء:

```anchor getSomeInput
def getSomeInput : OptionT IO String := do
  let input ← (← IO.getStdin).getLine
  let trimmed := input.trimAscii
  if trimmed.isEmpty then
    failure
  else pure trimmed.copy
```
يتتبّع هذا التطبيق المعيّن المستعملين بأسمائهم وبأنواع الخنافس المفضّلة لديهم:

```anchor UserInfo
structure UserInfo where
  name : String
  favoriteBeetle : String
```
وطلب المُدخَل من المستعمل ليس أكثر إسهابًا مما كان سيكون في دالة تستعمل {anchorName m}`IO` وحده:

```anchor getUserInfo
def getUserInfo : OptionT IO UserInfo := do
  IO.println "What is your name?"
  let name ← getSomeInput
  IO.println "What is your favorite species of beetle?"
  let beetle ← getSomeInput
  pure ⟨name, beetle⟩
```
لكن لأن الدالة تعمل في سياق {anchorTerm getSomeInput}`OptionT IO` لا في {anchorName m}`IO` فحسب، فإن الفشل في الاستدعاء الأول لـ {anchorName getSomeInput}`getSomeInput` يجعل {anchorName getUserInfo}`getUserInfo` كلها تفشل، فلا يصل التحكّم أبدًا إلى السؤال عن الخنافس.
تستدعي الدالة الرئيسية {anchorName interact}`interact` الدالة {anchorName interact}`getUserInfo` في سياق {anchorName m}`IO` خالص، مما يسمح لها بفحص ما إذا كان الاستدعاء قد نجح أو فشل بمطابقة {anchorName m}`Option` الداخلي:

```anchor interact
def interact : IO Unit := do
  match ← getUserInfo with
  | none =>
    IO.eprintln "Missing info"
  | some ⟨name, beetle⟩ =>
    IO.println s!"Hello {name}, whose favorite beetle is {beetle}."
```

## مثيل الموناد
%%%
tag := "OptionT-monad-instance"
file := "OptionT-monad-instance"
%%%

تكشف كتابة مثيل الموناد صعوبة.
فبناءً على الأنواع، ينبغي أن تستعمل {anchorName MonadExceptT}`pure` الدالة {anchorName MonadMissingUni}`pure` من الموناد الأساسي {anchorName firstMonadOptionT}`m` مع {anchorName firstMonadOptionT}`some`.
وكما أن {anchorName firstMonadOptionT}`bind` من أجل {anchorName m}`Option` تتفرّع بحسب الوسيط الأول، ناشرةً {anchorName firstMonadOptionT}`none`، ينبغي لـ {anchorName firstMonadOptionT}`bind` من أجل {anchorName firstMonadOptionT}`OptionT` أن تشغّل الإجراء المونادي الذي يشكّل الوسيط الأول، ثم تتفرّع بحسب النتيجة، ثم تنشر {anchorName firstMonadOptionT}`none`.
واتّباع هذا المخطّط ينتج التعريف الآتي الذي لا يقبله Lean:
```anchor firstMonadOptionT
instance [Monad m] : Monad (OptionT m) where
  pure x := pure (some x)
  bind action next := do
    match (← action) with
    | none => pure none
    | some v => next v
```
تُظهر {term "error message"}[رسالة الخطأ] عدم تطابق غامضًا في الأنواع:
```anchorError firstMonadOptionT
Application type mismatch: The argument
  some x
has type
  Option α✝
but is expected to have type
  α✝
in the application
  pure (some x)
```
المشكلة هنا أن Lean يختار مثيل {anchorName firstMonadOptionT}`Monad` الخطأ للاستعمال المحيط لـ {anchorName firstMonadOptionT}`pure`.
وتقع أخطاء مماثلة لتعريف {anchorName firstMonadOptionT}`bind`.
ومن الحلول استعمال {term "type annotation"}[التصريحات بالنوع] لإرشاد Lean إلى مثيل {anchorName MonadOptionTAnnots}`Monad` الصحيح:

```anchor MonadOptionTAnnots
instance [Monad m] : Monad (OptionT m) where
  pure x := (pure (some x) : m (Option _))
  bind action next := (do
    match (← action) with
    | none => pure none
    | some v => next v : m (Option _))
```
مع أن هذا الحل يعمل، فإنه غير أنيق، وتصبح الشفرة مزدحمة قليلًا.

والحل البديل هو تعريف دوال ترشد {term "type signature"}[بصمات أنواعها] Lean إلى المثيلات الصحيحة.
بل كان يمكن تعريف {anchorName OptionTStructure}`OptionT` بوصفه {term "structure"}[بنية]:

```anchor OptionTStructure
structure OptionT (m : Type u → Type v) (α : Type u) : Type v where
  run : m (Option α)
```
وكان هذا سيحلّ المشكلة، لأن {term "constructor"}[المُنشئ] {anchorName OptionTStructuredefs}`OptionT.mk` و{term "accessor"}[دالة الوصول] إلى الحقل {anchorName OptionTStructuredefs}`OptionT.run` كانا سيرشدان استنتاج فئات الأنواع إلى المثيلات الصحيحة.
وعيب ذلك أن الشفرة الناتجة أكثر تعقيدًا، وأن هذه البنى قد تجعل قراءة {term "proof"}[البراهين] أصعب.
ويمكن الجمع بين المزيّتين بتعريف دوال تؤدّي دور المُنشئ {anchorName OptionTStructuredefs}`OptionT.mk` والحقل {anchorName OptionTStructuredefs}`OptionT.run` نفسه، لكنها تعمل مع التعريف المباشر:

```anchor FakeStructOptionT
def OptionT.mk (x : m (Option α)) : OptionT m α := x

def OptionT.run (x : OptionT m α) : m (Option α) := x
```
تُرجع كلتا الدالتين مُدخَلها دون تغيير، لكنهما تدلّان على الحدّ الفاصل بين الشفرة التي يُقصد بها تقديم واجهة {anchorName FakeStructOptionT}`OptionT` والشفرة التي يُقصد بها تقديم واجهة الموناد الأساسي {anchorName FakeStructOptionT}`m`.
وباستعمال هاتين {term "helper function"}[الدالتين المساعدتين]، يصبح مثيل {anchorName MonadOptionTFakeStruct}`Monad` أسهل قراءةً:

```anchor MonadOptionTFakeStruct
instance [Monad m] : Monad (OptionT m) where
  pure x := OptionT.mk (pure (some x))
  bind action next := OptionT.mk do
    match ← action with
    | none => pure none
    | some v => next v
```
هنا، يدلّ استعمال {anchorName FakeStructOptionT}`OptionT.mk` على أن وسائطه ينبغي أن تُعدّ شفرة تستعمل واجهة {anchorName MonadOptionTFakeStruct}`m`، مما يسمح لـ Lean باختيار مثيلات {anchorName MonadOptionTFakeStruct}`Monad` الصحيحة.

بعد تعريف مثيل الموناد، من الجيد التحقّق من أن عقد الموناد محقَّق.
الخطوة الأولى هي إظهار أن {anchorTerm OptionTFirstLaw}`bind (pure v) f` مثل {anchorTerm OptionTFirstLaw}`f v`.
وهذه هي الخطوات:

```anchorEqSteps OptionTFirstLaw
bind (pure v) f
={ /-- Unfolding the definitions of `bind` and `pure` -/
   by simp [bind, pure, OptionT.mk]
}=
OptionT.mk do
  match ← pure (some v) with
  | none => pure none
  | some x => f x
={
/-- Desugaring nested action syntax -/
}=
OptionT.mk do
  let y ← pure (some v)
  match y with
  | none => pure none
  | some x => f x
={
/-- Desugaring `do`-notation -/
by simp only [bind_pure, pure_bind]
}=
OptionT.mk
  (pure (some v) >>= fun y =>
    match y with
    | none => pure none
    | some x => f x)
={
  /-- Using the first monad rule for `m` -/
  by simp [LawfulMonad.pure_bind (m := m)]
}=
OptionT.mk
  (match some v with
   | none => pure none
   | some x => f x)
={
/-- Reduce `match` -/
}=
OptionT.mk (f v)
={
/-- Definition of `OptionT.mk` -/
}=
f v
```

وتنصّ القاعدة الثانية على أن {anchorTerm OptionTSecondLaw}`bind w pure` مثل {anchorName OptionTSecondLaw}`w`.
ولإثبات ذلك، {term "unfolding"}[ابسط] تعريفَي {anchorName OptionTSecondLaw}`bind` و{anchorName OptionTSecondLaw}`pure`، فينتج:
```anchorTerm OptionTSecondLaw
OptionT.mk do
    match ← w with
    | none => pure none
    | some v => pure (some v)
```
في {term "pattern matching"}[مطابقة الأنماط] هذه، نتيجة كلتا الحالتين هي نفسها النمط المطابَق، لكن محاطًا بـ {anchorName OptionTSecondLaw}`pure`.
وبعبارة أخرى، هذا مكافئ لـ {anchorTerm OptionTSecondLaw}`w >>= fun y => pure y`، وهو حالة خاصة من قاعدة الموناد الثانية لـ {anchorName OptionTFirstLaw}`m`.

وتنصّ القاعدة الأخيرة على أن {anchorTerm OptionTThirdLaw}`bind (bind v f) g` مثل {anchorTerm OptionTThirdLaw}`bind v (fun x => bind (f x) g)`.
ويمكن التحقّق منها بالطريقة نفسها، بتوسيع تعريفَي {anchorName OptionTThirdLaw}`bind` و{anchorName OptionTSecondLaw}`pure` ثم التفويض إلى الموناد الأساسي {anchorName OptionTFirstLaw}`m`.

## مثيل {lit}`Alternative`
%%%
tag := "OptionT-Alternative-instance"
file := "OptionT-Alternative-instance"
%%%

من الطرق المريحة لاستعمال {anchorName OptionTdef}`OptionT` استعماله عبر فئة الأنواع {anchorName AlternativeOptionT}`Alternative`.
فالإرجاع الناجح تدلّ عليه {anchorName AlternativeOptionT}`pure` أصلًا، وتوفّر {term "method"}[الطريقتان] {anchorName AlternativeOptionT}`failure` و{anchorName AlternativeOptionT}`orElse` من {anchorName AlternativeOptionT}`Alternative` وسيلة لكتابة برنامج يُرجع أول نتيجة ناجحة من عدد من البرامج الفرعية:

```anchor AlternativeOptionT
instance [Monad m] : Alternative (OptionT m) where
  failure := OptionT.mk (pure none)
  orElse x y := OptionT.mk do
    match ← x with
    | some result => pure (some result)
    | none => y ()
```


## {term "lifting"}[الرفع]
%%%
tag := "OptionT-lifting"
file := "OptionT-lifting"
%%%

لا يتطلّب رفع إجراء من {anchorName LiftOptionT}`m` إلى {anchorTerm LiftOptionT}`OptionT m` إلا وضع {anchorName LiftOptionT}`some` حول نتيجة {term "computation"}[الحساب]:

```anchor LiftOptionT
instance [Monad m] : MonadLift m (OptionT m) where
  monadLift action := OptionT.mk do
    pure (some (← action))
```


# {term "exception"}[الاستثناءات]
%%%
tag := "exceptions"
file := "exceptions"
%%%

نسخة محوِّل المونادات من {anchorName ExceptT}`Except` تشبه كثيرًا نسخة محوِّل المونادات من {anchorName m}`Option`.
ويمكن إضافة استثناءات من النوع {anchorName ExceptT}`ε` إلى إجراء مونادي من النوع {anchorTerm ExceptT}`m`{lit}` `{anchorTerm ExceptT}`α` بإضافة استثناءات إلى {anchorName MonadExcept}`α`، فينتج النوع {anchorTerm ExceptT}`m (Except ε α)`:

```anchor ExceptT
def ExceptT (ε : Type u) (m : Type u → Type v) (α : Type u) : Type v :=
  m (Except ε α)
```
يوفّر {anchorName OptionTdef}`OptionT` الدالتين {anchorName FakeStructOptionT}`OptionT.mk` و{anchorName FakeStructOptionT}`OptionT.run` لإرشاد {term "type checker"}[فاحص الأنواع] نحو مثيلات {anchorName MonadOptionTFakeStruct}`Monad` الصحيحة.
وهذه الحيلة مفيدة أيضًا لـ {anchorName ExceptTFakeStruct}`ExceptT`:

```anchor ExceptTFakeStruct
  def ExceptT.mk {ε α : Type u} (x : m (Except ε α)) : ExceptT ε m α := x

  def ExceptT.run {ε α : Type u} (x : ExceptT ε m α) : m (Except ε α) := x
```
مثيل {anchorName MonadExceptT}`Monad` من أجل {anchorName MonadExceptT}`ExceptT` يشبه كثيرًا أيضًا المثيل من أجل {anchorName MonadOptionTFakeStruct}`OptionT`.
والفرق الوحيد أنه ينشر قيمة خطأ معيّنة بدلًا من {anchorName MonadOptionTFakeStruct}`none`:

```anchor MonadExceptT
instance {ε : Type u} {m : Type u → Type v} [Monad m] :
    Monad (ExceptT ε m) where
  pure x := ExceptT.mk (pure (Except.ok x))
  bind result next := ExceptT.mk do
    match ← result with
    | .error e => pure (.error e)
    | .ok x => next x
```

تحتوي بصمتا نوعَي {anchorName ExceptTFakeStruct}`ExceptT.mk` و{anchorName ExceptTFakeStruct}`ExceptT.run` على تفصيل دقيق: فهما تصرّحان بمستويَي كونَي {anchorName ExceptTFakeStruct}`α` و{anchorName ExceptTFakeStruct}`ε` صراحةً.
فإذا لم يُصرَّح بهما، يولّد Lean بصمة نوع أعمّ يكون لهما فيها متغيّرا كون متمايزان.
لكن تعريف {anchorName ExceptTFakeStruct}`ExceptT` يتوقّع أن يكونا في {term "universe"}[الكون] نفسه، لأن كليهما يمكن أن يُعطى وسيطًا لـ {anchorName ExceptTFakeStruct}`m`.
وقد يؤدّي هذا إلى مشكلة في مثيل {anchorName MonadStateT}`Monad` حيث يفشل حالّ {term "universe level"}[مستويات الكون] في العثور على حلّ صالح:

```anchor ExceptTNoUnis
def ExceptT.mk (x : m (Except ε α)) : ExceptT ε m α := x
```
```anchor MonadMissingUni
instance {ε : Type u} {m : Type u → Type v} [Monad m] :
    Monad (ExceptT ε m) where
  pure x := ExceptT.mk (pure (Except.ok x))
  bind result next := ExceptT.mk do
    match (← result) with
    | .error e => pure (.error e)
    | .ok x => next x
```
```anchorError MonadMissingUni
stuck at solving universe constraint
  max ?u.10439 ?u.10440 =?= u
while trying to unify
  ExceptT ε m β✝ : Type v
with
  ExceptT.{max ?u.10440 ?u.10439, v} ε m β✝ : Type v
```
ينشأ هذا النوع من رسائل الخطأ عادةً عن متغيّرات كون ليست عليها قيود كافية.
وقد يكون تشخيصه صعبًا، لكن من الخطوات الأولى الجيدة البحث عن متغيّرات كون أُعيد استعمالها في بعض التعريفات ولم يُعَد استعمالها في غيرها.

خلافًا لـ {anchorName m}`Option`، لا يُستعمل نوع البيانات {anchorName m}`Except` عادةً {term "data structure"}[بنيةَ بيانات].
بل يُستعمل دائمًا {term "control structure"}[بنيةَ تحكّم] مع مثيل {anchorName MonadExceptT}`Monad` الخاص به.
وهذا يعني أن من المعقول رفع إجراءات {anchorTerm ExceptTLiftExcept}`Except ε` إلى {anchorTerm ExceptTLiftExcept}`ExceptT ε m`، وكذلك رفع الإجراءات من الموناد الأساسي {anchorName ExceptTLiftExcept}`m`.
يُرفع إجراء {anchorName ExceptTLiftExcept}`Except` إلى إجراء {anchorName ExceptTLiftExcept}`ExceptT` بتغليفه في {anchorName ExceptTLiftExcept}`pure` الخاصة بـ {anchorName ExceptTLiftExcept}`m`، لأن الإجراء الذي ليس له إلا آثار الاستثناءات لا يمكن أن تكون له أي آثار من الموناد {anchorName ExceptTLiftExcept}`m`:

```anchor ExceptTLiftExcept
instance [Monad m] : MonadLift (Except ε) (ExceptT ε m) where
  monadLift action := ExceptT.mk (pure action)
```
ولأن إجراءات {anchorName ExceptTLiftExcept}`m` ليست فيها أي استثناءات، ينبغي تغليف قيمتها في {anchorName MonadExceptT}`Except.ok`.
ويمكن إنجاز ذلك بالاستفادة من كون {anchorName various}`Functor` فئة أبًا لـ {anchorName various}`Monad`، فيمكن تطبيق دالة على نتيجة أي حساب مونادي باستعمال {anchorName various}`Functor.map`:

```anchor ExceptTLiftM
instance [Monad m] : MonadLift m (ExceptT ε m) where
  monadLift action := ExceptT.mk (.ok <$> action)
```

## {term "type class"}[فئات أنواع] للاستثناءات
%%%
tag := "exceptions-type-classes"
file := "exceptions-type-classes"
%%%

تتكوّن {term "exception handling"}[معالجة الاستثناءات] في أساسها من عمليتين: القدرة على {term "throw"}[رمي] الاستثناءات، والقدرة على التعافي منها.
وحتى الآن، أُنجز ذلك باستعمال مُنشئات {anchorName m}`Except` و{term "pattern matching"}[مطابقة الأنماط] على الترتيب.
لكن هذا يربط البرنامج الذي يستعمل الاستثناءات بترميز معيّن واحد لأثر معالجة الاستثناءات.
واستعمال فئة أنواع للتعبير عن هاتين العمليتين يسمح باستعمال البرنامج الذي يستعمل الاستثناءات في _أي_ موناد يدعم الرمي والالتقاط.

ينبغي أن يأخذ رمي استثناء استثناءً وسيطًا، وأن يُسمح به في أي سياق يُطلب فيه إجراء مونادي.
ويمكن كتابة جزء «أي سياق» من {term "specification"}[التوصيف] نوعًا هو {anchorTerm MonadExcept}`m α`؛ فلأنه لا توجد طريقة لإنتاج قيمة من أي نوع اعتباطي، لا بدّ أن العملية {anchorName MonadExcept}`throw` تفعل شيئًا يجعل التحكّم يغادر ذلك الجزء من البرنامج.
وينبغي أن يقبل التقاط استثناء أي إجراء مونادي مع {term "handler"}[معالِج]، وأن يوضّح المعالِج كيفية العودة من استثناء إلى نوع الإجراء:

```anchor MonadExcept
class MonadExcept (ε : outParam (Type u)) (m : Type v → Type w) where
  throw : ε → m α
  tryCatch : m α → (ε → m α) → m α
```

تختلف مستويات الكون في {anchorName MonadExcept}`MonadExcept` عنها في {anchorName ExceptT}`ExceptT`.
ففي {anchorName ExceptT}`ExceptT`، لـ {anchorName ExceptT}`ε` و{anchorName ExceptT}`α` المستوى نفسه، بينما لا تفرض {anchorName MonadExcept}`MonadExcept` قيدًا كهذا.
وسبب ذلك أن {anchorName MonadExcept}`MonadExcept` لا تضع أبدًا قيمة استثناء داخل {anchorName MonadExcept}`m`.
وتراعي أعمّ بصمة للأكوان كون {anchorName MonadExcept}`ε` و{anchorName MonadExcept}`α` مستقلين تمامًا في هذا التعريف.
وكونها أعمّ يعني أنه يمكن إنشاء مثيلات لفئة الأنواع من أجل أنواع أكثر تنوّعًا.

من أمثلة البرامج التي تستعمل {anchorName MonadExcept}`MonadExcept` خدمة {term "division"}[قسمة] بسيطة.
ينقسم البرنامج إلى جزأين: واجهة أمامية (frontend) توفّر واجهة مستعمل مبنية على {term "string"}[السلاسل النصية] وتعالج الأخطاء، وواجهة خلفية (backend) تُجري القسمة فعليًا.
وتستطيع كلتا الواجهتين الأمامية والخلفية رمي استثناءات، الأولى بسبب مُدخَل غير سليم الصياغة، والثانية بسبب أخطاء القسمة على الصفر.
والاستثناءات {term "inductive type"}[نوع استقرائي]:

```anchor ErrEx
inductive Err where
  | divByZero
  | notANumber : String → Err
```
تفحص الواجهة الخلفية وجود الصفر، وتقسم إن أمكنها ذلك:

```anchor divBackend
def divBackend [Monad m] [MonadExcept Err m] (n k : Int) : m Int :=
  if k == 0 then
    throw .divByZero
  else pure (n / k)
```
ترمي الدالة المساعدة {anchorName asNumber}`asNumber` الخاصة بالواجهة الأمامية استثناءً إذا لم تكن السلسلة النصية الممرَّرة إليها عددًا.
وتحوّل الواجهة الأمامية في مجملها مُدخَلاتها إلى قيم {anchorName asNumber}`Int` وتستدعي الواجهة الخلفية، وتعالج الاستثناءات بإرجاع رسالة خطأ نصية ودّية:

```anchor asNumber
def asNumber [Monad m] [MonadExcept Err m] (s : String) : m Int :=
  match s.toInt? with
  | none => throw (.notANumber s)
  | some i => pure i
```

```anchor divFrontend
def divFrontend [Monad m] [MonadExcept Err m] (n k : String) : m String :=
  tryCatch (do pure (toString (← divBackend (← asNumber n) (← asNumber k))))
    fun
      | .divByZero => pure "Division by zero!"
      | .notANumber s => pure s!"Not a number: \"{s}\""
```
رمي الاستثناءات والتقاطها شائعان بما يكفي ليوفّر Lean {term "syntax"}[صياغة] خاصة لاستعمال {anchorName divFrontendSugary}`MonadExcept`.
وكما أن {lit}`+` اختصار لـ {anchorName various}`HAdd.hAdd`، يمكن استعمال {kw}`try` و{kw}`catch` اختصارًا للطريقة {anchorName MonadExcept}`tryCatch`:

```anchor divFrontendSugary
def divFrontend [Monad m] [MonadExcept Err m] (n k : String) : m String :=
  try
    pure (toString (← divBackend (← asNumber n) (← asNumber k)))
  catch
    | .divByZero => pure "Division by zero!"
    | .notANumber s => pure s!"Not a number: \"{s}\""
```

إضافة إلى {anchorName m}`Except` و{anchorName ExceptT}`ExceptT`، هناك مثيلات {anchorName MonadExcept}`MonadExcept` مفيدة لأنواع أخرى قد لا تبدو استثناءات للوهلة الأولى.
فمثلًا، يمكن النظر إلى الفشل الناتج عن {anchorName m}`Option` على أنه رمي لاستثناء لا يحتوي على أي بيانات، لذا هناك مثيل {anchorTerm OptionExcept}`MonadExcept Unit Option` يسمح باستعمال صياغة {kw}`try`{lit}` ...`{kw}`catch`{lit}` ...` مع {anchorName m}`Option`.

# {term "state"}[الحالة]
%%%
tag := "state-monad"
file := "state-monad"
%%%

تُضاف محاكاة {term "mutable state"}[للحالة القابلة للتغيير] إلى موناد بجعل الإجراءات المونادية تقبل حالة بداية وسيطًا وتُرجع حالة نهائية مع نتيجتها.
ويوفّر مؤثِّر الربط في موناد الحالة الحالة النهائية لإجراء ما وسيطًا للإجراء التالي، فتنتقل الحالة عبر البرنامج كالخيط.
ويمكن أيضًا التعبير عن هذا النمط بمحوِّل مونادات:

```anchor DefStateT
def StateT (σ : Type u)
    (m : Type u → Type v) (α : Type u) : Type (max u v) :=
  σ → m (α × σ)
```


مرة أخرى، مثيل الموناد يشبه كثيرًا مثيل {anchorName State (module := Examples.Monads)}`State`.
والفرق الوحيد أن حالتَي الدخول والخروج تُمرَّران وتُرجَعان في الموناد الأساسي، لا بشفرة نقية:

```anchor MonadStateT
instance [Monad m] : Monad (StateT σ m) where
  pure x := fun s => pure (x, s)
  bind result next := fun s => do
    let (v, s') ← result s
    next v s'
```

لفئة الأنواع المقابلة الطريقتان {anchorName MonadState}`get` و{anchorName MonadState}`set`.
ومن عيوب {anchorName MonadState}`get` و{anchorName MonadState}`set` أنه يصبح من السهل جدًا استعمال {anchorName MonadState}`set` للحالة الخطأ عند تحديثها.
وسبب ذلك أن استخراج الحالة وتحديثها ثم حفظ الحالة المحدَّثة طريقة طبيعية لكتابة بعض البرامج.
فمثلًا، يعدّ البرنامج الآتي عدد الحروف الصائتة والصامتة الإنجليزية الخالية من علامات التشكيل في سلسلة نصية من الحروف:

```anchor countLetters
structure LetterCounts where
  vowels : Nat
  consonants : Nat
deriving Repr

inductive Err where
  | notALetter : Char → Err
deriving Repr

def vowels :=
  let lowerVowels := "aeiuoy"
  lowerVowels ++ lowerVowels.map (·.toUpper)

def consonants :=
  let lowerConsonants := "bcdfghjklmnpqrstvwxz"
  lowerConsonants ++ lowerConsonants.map (·.toUpper )

def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      let st ← get
      let st' ←
        if c.isAlpha then
          if vowels.contains c then
            pure {st with vowels := st.vowels + 1}
          else if consonants.contains c then
            pure {st with consonants := st.consonants + 1}
          else -- modified or non-English letter
            pure st
        else throw (.notALetter c)
      set st'
      loop cs
  loop str.toList
```
من السهل جدًا كتابة {lit}`set st` بدلًا من {anchorTerm countLetters}`set st'`.
وفي برنامج كبير، قد يؤدّي هذا النوع من الأخطاء إلى {term "bug"}[أخطاء برمجية] يصعب تشخيصها.

ومع أن استعمال {term "nested action"}[إجراء متداخل] لاستدعاء {anchorName countLetters}`get` سيحلّ هذه المشكلة، فإنه لا يستطيع حلّ كل المشكلات المشابهة.
فمثلًا، قد تحدّث دالة حقلًا في بنية بناءً على قيمتَي حقلين آخرين.
وسيتطلّب هذا استدعاءين منفصلين لـ {anchorName countLetters}`get` بإجراءين متداخلين.
ولأن {term "compiler"}[مترجِم] Lean يحتوي على {term "optimization"}[تحسينات] لا تكون فعّالة إلا حين يكون هناك {term "reference"}[مرجع] واحد إلى القيمة، فقد يؤدّي تكرار المراجع إلى الحالة إلى شفرة أبطأ بكثير.
ويمكن تجنّب مشكلة الأداء المحتملة والخطأ البرمجي المحتمل كليهما باستعمال {anchorName countLettersModify}`modify`، التي تحوّل الحالة باستعمال دالة:

```anchor countLettersModify
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
        else -- modified or non-English letter
          pure ()
      else throw (.notALetter c)
      loop cs
  loop str.toList
```
تحتوي فئة الأنواع على دالة شبيهة بـ {anchorName modify}`modify` تُسمّى {anchorName modify}`modifyGet`، تسمح للدالة المعطاة بأن تحسب {term "return value"}[قيمة إرجاع] وتحوّل الحالة القديمة معًا في خطوة واحدة.
وتُرجع الدالة {term "pair"}[زوجًا] عنصره الأول قيمة الإرجاع، وعنصره الثاني الحالة الجديدة؛ ولا تفعل {anchorName modify}`modify` سوى إضافة مُنشئ {anchorName modify}`Unit` إلى الزوج المستعمل في {anchorName modify}`modifyGet`:

```anchor modify
def modify [MonadState σ m] (f : σ → σ) : m Unit :=
  modifyGet fun s => ((), f s)
```

وتعريف {anchorName MonadState}`MonadState` كما يأتي:

```anchor MonadState
class MonadState (σ : outParam (Type u)) (m : Type u → Type v) :
    Type (max (u+1) v) where
  get : m σ
  set : σ → m PUnit
  modifyGet : (σ → α × σ) → m α
```
{anchorName MonadState}`PUnit` نسخة من النوع {anchorName modify}`Unit` متعددة الأكوان كي يمكن أن تقع في {anchorTerm MonadState}`Type u` بدلًا من {anchorTerm MonadState}`Type`.
ومع أنه كان يمكن توفير تنفيذ افتراضي لـ {anchorName MonadState}`modifyGet` بدلالة {anchorName MonadState}`get` و{anchorName MonadState}`set`، فإنه لن يسمح بالتحسينات التي تجعل {anchorName MonadState}`modifyGet` مفيدة أصلًا، مما يجعل الطريقة عديمة الفائدة.

# فئات {lit}`Of` ودوال {lit}`The`
%%%
tag := "of-and-the"
file := "of-and-the"
%%%

حتى الآن، كل فئة أنواع مونادية تأخذ معلومات إضافية، مثل نوع الاستثناءات في {anchorName MonadExcept}`MonadExcept` أو نوع الحالة في {anchorName MonadState}`MonadState`، يكون فيها نوع المعلومات الإضافية هذا {term "output parameter"}[معامل خرج].
وهذا مريح عمومًا في البرامج البسيطة، لأن الموناد الذي يجمع استعمالًا واحدًا لكلٍّ من {anchorName MonadStateT}`StateT` و{anchorName m}`ReaderT` و{anchorName ExceptT}`ExceptT` ليس له إلا نوع حالة واحد ونوع {term "environment"}[بيئة] واحد ونوع استثناء واحد.
لكن مع تزايد تعقيد المونادات، قد تتضمّن أنواعًا متعددة من الحالات أو الأخطاء.
وفي هذه الحالة، يجعل استعمال معامل الخرج من المستحيل استهداف كلتا الحالتين في {term "do block"}[كتلة] {kw}`do` نفسها.

ومن أجل هذه الحالات، هناك فئات أنواع إضافية لا تكون فيها المعلومات الإضافية معامل خرج.
وتستعمل هذه النسخ من فئات الأنواع الكلمة {lit}`Of` في أسمائها.
فمثلًا، {anchorName getTheType}`MonadStateOf` مثل {anchorName MonadState}`MonadState`، لكن دون المعدِّل {anchorName MonadState}`outParam`.

وبدلًا من {anchorName MonadState}`outParam`، تستعمل هذه الفئات {anchorName various}`semiOutParam` لأنواع الحالة أو البيئة أو الاستثناءات الخاصة بكلٍّ منها.
ومثل {anchorName MonadState}`outParam`، لا يُشترط أن يكون {anchorName various}`semiOutParam` معروفًا قبل أن يبدأ Lean عملية {term "instance search"}[البحث عن مثيل].
لكن هناك فرقًا مهمًّا: معاملات {anchorName MonadState}`outParam` تُتجاهَل في أثناء البحث عن مثيل، ومن ثَمّ فهي مُخرَجات حقًا.
فإذا كان {anchorName MonadState}`outParam` معروفًا قبل البحث، لا يفعل Lean سوى التحقّق من أن نتيجة البحث هي نفسها ما كان معروفًا.
ومن جهة أخرى، يمكن استعمال {anchorName various}`semiOutParam` المعروف قبل بدء البحث لتضييق نطاق المرشّحين، تمامًا مثل معامل دخل.

حين يكون نوع الحالة في موناد حالة ما {anchorName MonadState}`outParam`، لا يمكن أن يكون لكل موناد إلا نوع حالة واحد على الأكثر.
وهذا مريح، لأنه يحسّن {term "type inference"}[استنتاج الأنواع]: إذ يمكن استنتاج نوع الحالة في ظروف أكثر.
وهو غير مريح أيضًا، لأن الموناد المبني من استعمالات متعددة لـ {anchorName countLetters}`StateT` لا يستطيع توفير مثيل {anchorName modify}`MonadState` مفيد.
أما استعمال {anchorName modifyTheType}`MonadStateOf` فيجعل Lean يأخذ نوع الحالة في الحسبان حين يكون متاحًا لاختيار المثيل المطلوب استعماله، فيستطيع موناد واحد توفير أنواع متعددة من الحالة.
وعيب ذلك أن المثيل الناتج قد لا يكون المقصود حين لا يكون نوع الحالة محدَّدًا بوضوح كافٍ، مما قد يؤدّي إلى رسائل خطأ مُربكة.

وبالمثل، هناك نسخ من طرائق فئات الأنواع تقبل نوع المعلومات الإضافية وسيطًا _صريحًا_ بدلًا من ضمني.
فمن أجل {anchorName modifyTheType}`MonadStateOf`، هناك {anchorTerm getTheType}`getThe` التي نوعها
```anchorTerm getTheType
(σ : Type u) → {m : Type u → Type v} → [MonadStateOf σ m] → m σ
```
و{anchorTerm modifyTheType}`modifyThe` التي نوعها
```anchorTerm modifyTheType
(σ : Type u) → {m : Type u → Type v} → [MonadStateOf σ m] → (σ → σ) → m PUnit
```
ولا توجد {lit}`setThe` لأن نوع الحالة الجديدة يكفي لتحديد أي محوِّل موناد حالة محيط ينبغي استعماله.

في مكتبة Lean المعيارية، هناك مثيلات للنسخ التي ليست {lit}`Of` من الفئات معرَّفة بدلالة مثيلات النسخ التي فيها {lit}`Of`.
وبعبارة أخرى، ينتج عن تنفيذ نسخة {lit}`Of` تنفيذ للنسختين كلتيهما.
ومن الجيد عمومًا تنفيذ نسخة {lit}`Of`، ثم البدء بكتابة البرامج باستعمال نسخ الفئة التي ليست {lit}`Of`، والانتقال إلى نسخة {lit}`Of` إذا أصبح معامل الخرج غير مريح.

# المحوِّلات و{lit}`Id`
%%%
tag := "transformers-and-Id"
file := "transformers-and-Id"
%%%

{term "identity monad"}[موناد الهوية] {anchorName various}`Id` هو الموناد الذي ليس له أي آثار على الإطلاق، ويُستعمل في السياقات التي تتوقّع مونادًا لسبب ما دون أن يكون أي موناد ضروريًا فعلًا.
ومن الاستعمالات الأخرى لـ {anchorName various}`Id` أن يكون في أسفل {term "stack"}[مكدّس] من محوِّلات المونادات.
فمثلًا، يعمل {anchorTerm StateTDoubleB}`StateT σ Id` تمامًا مثل {anchorTerm set (module:=Examples.Monads)}`State σ`.


# تمارين
%%%
tag := "monad-transformer-exercises"
file := "monad-transformer-exercises"
%%%

## عقد الموناد
%%%
tag := none
%%%

باستعمال قلم رصاص وورقة، تحقّق من أن قواعد عقد محوِّل المونادات محقَّقة لكل محوِّل مونادات في هذا القسم.

## محوِّل {term "logging"}[التسجيل]
%%%
tag := none
%%%

عرّف نسخة محوِّل مونادات من {anchorName WithLog (module:=Examples.Monads)}`WithLog`.
وعرّف أيضًا فئة الأنواع المقابلة {lit}`MonadWithLog`، واكتب برنامجًا يجمع بين التسجيل والاستثناءات.

## عدّ الملفات
%%%
tag := none
%%%

عدّل موناد {lit}`doug` بـ {anchorName MonadStateT}`StateT` بحيث يعدّ الأدلّة والملفات التي مرّ بها.
وفي نهاية التنفيذ، ينبغي أن يعرض تقريرًا مثل:
```
  Viewed 38 files in 5 directories.
```
