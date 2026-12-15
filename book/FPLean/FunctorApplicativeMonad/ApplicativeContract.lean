module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "عقد {term \"applicative functor\"}[الدالي التطبيقي]" =>
%%%
tag := "applicative-laws"
file := "applicative-laws"
%%%

تمامًا مثل {anchorName ApplicativeLaws}`Functor` و{anchorName ApplicativeLaws}`Monad` والأنواع التي تنفّذ {anchorName SizedCreature}`BEq` و{anchorName MonstrousAssistantMore}`Hashable`، لـ {anchorName ApplicativeLaws}`Applicative` مجموعة من القواعد التي ينبغي أن تلتزم بها كل {term "instance"}[المثيلات].

هناك أربع قواعد ينبغي أن يتّبعها الدالي التطبيقي:
1. أن يحترم المطابقة، أي {anchorTerm ApplicativeLaws}`pure id <*> v = v`
2. أن يحترم {term "function composition"}[تركيب الدوال]، أي {anchorTerm ApplicativeLaws}`pure (· ∘ ·) <*> u <*> v <*> w = u <*> (v <*> w)`
3. أن يكون تسلسل العمليات النقية عملية بلا أثر، أي {anchorTerm ApplicativeLaws}`pure f <*> pure x`{lit}` = `{anchorTerm ApplicativeLaws}`pure (f x)`
4. ألا يهمّ ترتيب العمليات النقية، أي {anchorTerm ApplicativeLaws}`u <*> pure x = pure (fun f => f x) <*> u`

للتحقّق من هذه القواعد من أجل المثيل {anchorTerm ApplicativeOption}`Applicative Option`، ابدأ بتوسيع {anchorName ApplicativeLaws}`pure` إلى {anchorName ApplicativeOption}`some`.

تنصّ القاعدة الأولى على أن {anchorTerm ApplicativeOptionLaws1}`some id <*> v = v`.
وينصّ تعريف {anchorName fakeSeq}`seq` من أجل {anchorName ApplicativeOption}`Option` على أن هذا مثل {anchorTerm ApplicativeOptionLaws1}`id <$> v = v`، وهو إحدى قواعد {anchorName ApplicativeLaws}`Functor` التي سبق التحقّق منها.

وتنصّ القاعدة الثانية على أن {anchorTerm ApplicativeOptionLaws2}`some (· ∘ ·) <*> u <*> v <*> w = u <*> (v <*> w)`.
إذا كان أيٌّ من {anchorName ApplicativeOptionLaws2}`u` أو {anchorName ApplicativeOptionLaws2}`v` أو {anchorName ApplicativeOptionLaws2}`w` هو {anchorName ApplicativeOption}`none`، فكلا الطرفين {anchorName ApplicativeOption}`none`، فالخاصية محقَّقة.
وبافتراض أن {anchorName ApplicativeOptionLaws2}`u` هو {anchorTerm OptionHomomorphism1}`some f`، وأن {anchorName ApplicativeOptionLaws2}`v` هو {anchorTerm OptionHomomorphism1}`some g`، وأن {anchorName ApplicativeOptionLaws2}`w` هو {anchorTerm OptionHomomorphism1}`some x`، فإن هذا يكافئ القول إن {anchorTerm OptionHomomorphism}`some (· ∘ ·) <*> some f <*> some g <*> some x = some f <*> (some g <*> some x)`.
وتقييم الطرفين ينتج النتيجة نفسها:
```anchorEvalSteps OptionHomomorphism1
some (· ∘ ·) <*> some f <*> some g <*> some x
===>
some (f ∘ ·) <*> some g <*> some x
===>
some (f ∘ g) <*> some x
===>
some ((f ∘ g) x)
===>
some (f (g x))
```
```anchorEvalSteps OptionHomomorphism2
some f <*> (some g <*> some x)
===>
some f <*> (some (g x))
===>
some (f (g x))
```

وتنتج القاعدة الثالثة مباشرةً من تعريف {anchorName fakeSeq}`seq`:
```anchorEvalSteps OptionPureSeq
some f <*> some x
===>
f <$> some x
===>
some (f x)
```

وفي الحالة الرابعة، افترض أن {anchorName ApplicativeLaws}`u` هو {anchorTerm OptionPureSeq}`some f`، لأنه إذا كان {anchorName AlternativeOption}`none`، فكلا طرفَي المساواة {anchorName AlternativeOption}`none`.
يُقيَّم {anchorTerm OptionPureSeq}`some f <*> some x` مباشرةً إلى {anchorTerm OptionPureSeq}`some (f x)`، وكذلك {anchorTerm OptionPureSeq2}`some (fun g => g x) <*> some f`.


# كل الداليات التطبيقية {term "functor"}[داليات]
%%%
tag := "applicatives-are-functors"
file := "applicatives-are-functors"
%%%

مؤثِّرا {anchorName ApplicativeMap}`Applicative` كافيان لتعريف {anchorName ApplicativeMap}`map`:

```anchor ApplicativeMap
def map [Applicative f] (g : α → β) (x : f α) : f β :=
  pure g <*> x
```

لكن لا يمكن استعمال هذا لتنفيذ {anchorName ApplicativeLaws}`Functor` إلا إذا كان عقد {anchorName ApplicativeLaws}`Applicative` يضمن عقد {anchorName ApplicativeLaws}`Functor`.
القاعدة الأولى لـ {anchorName ApplicativeLaws}`Functor` هي أن {anchorTerm AppToFunTerms}`id <$> x = x`، وهي تنتج مباشرةً من القاعدة الأولى لـ {anchorName ApplicativeLaws}`Applicative`.
والقاعدة الثانية لـ {anchorName ApplicativeLaws}`Functor` هي أن {anchorTerm AppToFunTerms}`map (f ∘ g) x = map f (map g x)`.
و{term "unfolding"}[بسط] تعريف {anchorName AppToFunTerms}`map` هنا ينتج {anchorTerm AppToFunTerms}`pure (f ∘ g) <*> x = pure f <*> (pure g <*> x)`.
وباستعمال القاعدة القائلة إن تسلسل العمليات النقية عملية بلا أثر، يمكن {term "rewriting"}[إعادة كتابة] الطرف الأيسر إلى {anchorTerm AppToFunTerms}`pure (· ∘ ·) <*> pure f <*> pure g <*> x`.
وهذه حالة خاصة من القاعدة التي تنصّ على أن الداليات التطبيقية تحترم تركيب الدوال.

وهذا يسوّغ تعريفًا لـ {anchorName ApplicativeMap}`Applicative` يوسّع {anchorName ApplicativeLaws}`Functor`، مع تعريف افتراضي لـ {anchorTerm ApplicativeExtendsFunctorOne}`map` بدلالة {anchorName ApplicativeExtendsFunctorOne}`pure` و{anchorName ApplicativeExtendsFunctorOne}`seq`:

```anchor ApplicativeExtendsFunctorOne
class Applicative (f : Type → Type) extends Functor f where
  pure : α → f α
  seq : f (α → β) → (Unit → f α) → f β
  map g x := seq (pure g) (fun () => x)
```

# كل {term "monad"}[المونادات] {term "applicative functor"}[داليات تطبيقية]
%%%
tag :="monads-are-applicative"
file := "monads-are-applicative"
%%%

يتطلّب مثيل {anchorName MonadExtends}`Monad` أصلًا تنفيذًا لـ {anchorName MonadSeq}`pure`.
ومع {anchorName MonadExtends}`bind`، يكفي هذا لتعريف {anchorName MonadSeq}`seq`:

```anchor MonadSeq
def seq [Monad m] (f : m (α → β)) (x : Unit → m α) : m β := do
  let g ← f
  let y ← x ()
  pure (g y)
```
مرة أخرى، التحقّق من أن عقد {anchorName MonadSeq}`Monad` يستلزم عقد {anchorName MonadExtends}`Applicative` سيسمح باستعمال هذا تعريفًا افتراضيًا لـ {anchorTerm MonadExtends}`seq` إذا كان {anchorName MonadSeq}`Monad` يوسّع {anchorName MonadExtends}`Applicative`.

يتألّف باقي هذا القسم من حجّة على أن هذا التنفيذ لـ {anchorTerm MonadExtends}`seq` المبني على {anchorName MonadExtends}`bind` يحقّق فعلًا عقد {anchorName MonadExtends}`Applicative`.
ومن محاسن {term "functional programming"}[البرمجة الدالية] أن هذا النوع من الحجج يمكن إنجازه على ورقة بقلم رصاص، باستعمال قواعد التقييم الواردة في {ref "evaluating"}[القسم الأول عن تقييم التعابير].
وقد يساعد على الفهم أحيانًا التفكير في معاني العمليات في أثناء قراءة هذه الحجج.

واستبدال استعمالات صريحة لـ {lit}`>>=` {term "do notation"}[بترميز] {kw}`do` يسهّل تطبيق قواعد {anchorName MonadSeqDesugar}`Monad`:

```anchor MonadSeqDesugar
def seq [Monad m] (f : m (α → β)) (x : Unit → m α) : m β :=
  f >>= fun g =>
  x () >>= fun y =>
  pure (g y)
```


للتحقّق من أن هذا التعريف يحترم المطابقة، تحقّق من أن {anchorTerm mSeqRespIdInit}`seq (pure id) (fun () => v) = v`.
الطرف الأيسر يكافئ {anchorTerm mSeqRespIdInit}`pure id >>= fun g => (fun () => v) () >>= fun y => pure (g y)`.
ويمكن حذف دالة الوحدة (unit) التي في الوسط على الفور، فينتج {anchorTerm mSeqRespIdInit}`pure id >>= fun g => v >>= fun y => pure (g y)`.
وباستعمال كون {anchorName mSeqRespIdInit}`pure` {term "identity element"}[عنصرًا محايدًا] من اليسار لـ {anchorTerm mSeqRespIdInit}`>>=`، فإن هذا مثل {anchorTerm mSeqRespIdInit}`v >>= fun y => pure (id y)`، وهو {anchorTerm mSeqRespIdInit}`v >>= fun y => pure y`.
ولأن {anchorTerm mSeqRespIdInit}`fun x => f x` مثل {anchorName mSeqRespIdInit}`f`، فإن هذا مثل {anchorTerm mSeqRespIdInit}`v >>= pure`، ويمكن استعمال كون {anchorName mSeqRespIdInit}`pure` عنصرًا محايدًا من اليمين لـ {anchorTerm mSeqRespIdInit}`>>=` للحصول على {anchorName mSeqRespIdInit}`v`.

يمكن جعل هذا النوع من الاستدلال غير الصوري أسهل قراءةً بقليل من إعادة التنسيق.
في المخطّط الآتي، اقرأ «{lit}`EXPR1 ={ REASON }= EXPR2`» على أنها «{lit}`EXPR1` مثل {lit}`EXPR2` لأن {lit}`REASON`»:

```anchorEqSteps mSeqRespId
pure id >>= fun g => v >>= fun y => pure (g y)
={
/-- `pure` is a left identity of `>>=` -/
by simp [LawfulMonad.pure_bind]
}=
v >>= fun y => pure (id y)
={
/-- Reduce the call to `id` -/
}=
v >>= fun y => pure y
={
/-- `fun x => f x` is the same as `f` -/
by
  have {α β } {f : α → β} : (fun x => f x) = (f) := rfl
  rfl
}=
v >>= pure
={
/-- `pure` is a right identity of `>>=` -/
by simp
}=
v
```



للتحقّق من أنه يحترم تركيب الدوال، تحقّق من أن {anchorTerm ApplicativeLaws}`pure (· ∘ ·) <*> u <*> v <*> w = u <*> (v <*> w)`.
الخطوة الأولى هي استبدال هذا التعريف لـ {anchorName MonadSeqDesugar}`seq` بـ {lit}`<*>`.
وبعد ذلك، تكفي سلسلة (طويلة بعض الشيء) من الخطوات التي تستعمل قاعدتَي العنصر المحايد و{term "associative property"}[التجميعية] من عقد {anchorName ApplicativeLaws}`Monad` للانتقال من أحدهما إلى الآخر:
```anchorEqSteps mSeqRespComp
seq (seq (seq (pure (· ∘ ·)) (fun _ => u))
      (fun _ => v))
  (fun _ => w)
={
/-- Definition of `seq` -/
}=
((pure (· ∘ ·) >>= fun f =>
   u >>= fun x =>
   pure (f x)) >>= fun g =>
  v >>= fun y =>
  pure (g y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- `pure` is a left identity of `>>=` -/
by simp only [LawfulMonad.pure_bind]
}=
((u >>= fun x =>
   pure (x ∘ ·)) >>= fun g =>
   v >>= fun y =>
  pure (g y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- Insertion of parentheses for clarity -/
}=
((u >>= fun x =>
   pure (x ∘ ·)) >>= (fun g =>
   v >>= fun y =>
  pure (g y))) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- Associativity of `>>=` -/
by simp only [LawfulMonad.bind_assoc]
}=
(u >>= fun x =>
  pure (x ∘ ·) >>= fun g =>
 v  >>= fun y => pure (g y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- `pure` is a left identity of `>>=` -/
by simp only [LawfulMonad.pure_bind]
}=
(u >>= fun x =>
  v >>= fun y =>
  pure (x ∘ y)) >>= fun h =>
 w >>= fun z =>
 pure (h z)
={
/-- Associativity of `>>=` -/
by simp only [LawfulMonad.bind_assoc]
}=
u >>= fun x =>
v >>= fun y =>
pure (x ∘ y) >>= fun h =>
w >>= fun z =>
pure (h z)
={
/-- `pure` is a left identity of `>>=` -/
by simp [bind_pure_comp]; rfl
}=
u >>= fun x =>
v >>= fun y =>
w >>= fun z =>
pure ((x ∘ y) z)
={
/-- Definition of function composition -/
}=
u >>= fun x =>
v >>= fun y =>
w >>= fun z =>
pure (x (y z))
={
/--
Time to start moving backwards!
`pure` is a left identity of `>>=`
-/
by simp
}=
u >>= fun x =>
v >>= fun y =>
w >>= fun z =>
pure (y z) >>= fun q =>
pure (x q)
={
/-- Associativity of `>>=` -/
by simp
}=
u >>= fun x =>
v >>= fun y =>
 (w >>= fun p =>
  pure (y p)) >>= fun q =>
 pure (x q)
={
/-- Associativity of `>>=` -/
by simp
}=
u >>= fun x =>
 (v >>= fun y =>
  w >>= fun q =>
  pure (y q)) >>= fun z =>
 pure (x z)
={
/-- This includes the definition of `seq` -/
}=
u >>= fun x =>
seq v (fun () => w) >>= fun q =>
pure (x q)
={
/-- This also includes the definition of `seq` -/
}=
seq u (fun () => seq v (fun () => w))
```


للتحقّق من أن تسلسل العمليات النقية عملية بلا أثر:
```anchorEqSteps mSeqPureNoOp
seq (pure f) (fun () => pure x)
={
/-- Replacing `seq` with its definition -/
}=
pure f >>= fun g =>
pure x >>= fun y =>
pure (g y)
={
/-- `pure` is a left identity of `>>=` -/
by simp
}=
pure f >>= fun g =>
pure (g x)
={
/-- `pure` is a left identity of `>>=` -/
by simp
}=
pure (f x)
```


وأخيرًا، للتحقّق من أن ترتيب العمليات النقية لا يهمّ:
```anchorEqSteps mSeqPureNoOrder
seq u (fun () => pure x)
={
/-- Definition of `seq` -/
}=
u >>= fun f =>
pure x >>= fun y =>
pure (f y)
={
/-- `pure` is a left identity of `>>=` -/
by simp
}=
u >>= fun f =>
pure (f x)
={
/-- Clever replacement of one expression by an equivalent one that makes the rule match -/
}=
u >>= fun f =>
pure ((fun g => g x) f)
={
/-- `pure` is a left identity of `>>=` -/
by simp [LawfulMonad.pure_bind]
}=
pure (fun g => g x) >>= fun h =>
u >>= fun f =>
pure (h f)
={
/-- Definition of `seq` -/
}=
seq (pure (fun f => f x)) (fun () => u)
```


وهذا يسوّغ تعريفًا لـ {anchorName ApplicativeLaws}`Monad` يوسّع {anchorName ApplicativeLaws}`Applicative`، مع تعريف افتراضي لـ {anchorTerm MonadExtends}`seq`:

```anchor MonadExtends
class Monad (m : Type → Type) extends Applicative m where
  bind : m α → (α → m β) → m β
  seq f x :=
    bind f fun g =>
    bind (x ()) fun y =>
    pure (g y)
```
والتعريف الافتراضي الخاص بـ {anchorName MonadExtends}`Applicative` نفسه لـ {anchorTerm ApplicativeExtendsFunctorOne}`map` يعني أن كل مثيل {anchorName MonadExtends}`Monad` يولّد تلقائيًا مثيلَي {anchorName MonadExtends}`Applicative` و{anchorName ApplicativeExtendsFunctorOne}`Functor` أيضًا.

# اشتراطات إضافية
%%%
tag := "additional-stipulations"
file := "additional-stipulations"
%%%

إضافة إلى الالتزام بالعقود الفردية المرتبطة بكل {term "type class"}[فئة أنواع]، ينبغي أن تعمل التنفيذات المجتمعة لـ {anchorName ApplicativeLaws}`Functor` و{anchorName ApplicativeLaws}`Applicative` و{anchorName ApplicativeLaws}`Monad` على نحو مكافئ لهذه التنفيذات الافتراضية.
وبعبارة أخرى، النوع الذي يوفّر مثيلَي {anchorName ApplicativeLaws}`Applicative` و{anchorName ApplicativeLaws}`Monad` معًا لا ينبغي أن يكون له تنفيذ لـ {anchorTerm MonadExtends}`seq` يعمل على نحو مختلف عن النسخة التي يولّدها مثيل {anchorName MonadSeq}`Monad` تنفيذًا افتراضيًا.
وهذا مهمّ لأن {term "polymorphic function"}[الدوال متعدّدة الأشكال] قد {term "refactoring"}[تُعاد هيكلتها] ليحلّ استعمال مكافئ لـ {lit}`<*>` محلّ استعمال لـ {lit}`>>=`، أو ليحلّ استعمال مكافئ لـ {lit}`>>=` محلّ استعمال لـ {lit}`<*>`.
وينبغي ألا تغيّر إعادة الهيكلة هذه معنى البرامج التي تستعمل هذه الشفرة.

تفسّر هذه القاعدة لماذا لا ينبغي استعمال {anchorName ValidateAndThen}`Validate.andThen` لتنفيذ {anchorName MonadExtends}`bind` في مثيل {anchorName ApplicativeLaws}`Monad`.
فهي في حدّ ذاتها تلتزم بعقد الموناد.
لكن حين تُستعمل لتنفيذ {anchorTerm MonadExtends}`seq`، لا يكون السلوك مكافئًا لـ {anchorTerm MonadExtends}`seq` نفسها.
ولرؤية موضع الاختلاف، خذ مثال حسابين يُرجع كلاهما أخطاء.
ابدأ بمثال على حالة ينبغي أن يُرجع فيها خطآن، أحدهما من {term "validation"}[التحقّق] من دالة (وكان يمكن أيضًا أن ينتج عن وسيط سابق للدالة)، والآخر من التحقّق من وسيط:

```anchor counterexample
def notFun : Validate String (Nat → String) :=
  .errors { head := "First error", tail := [] }

def notArg : Validate String Nat :=
  .errors { head := "Second error", tail := [] }
```

تركيبهما بنسخة {lit}`<*>` من مثيل {anchorName ApplicativeValidate}`Applicative` الخاص بـ {anchorName Validate}`Validate` يؤدّي إلى إبلاغ المستعمل بكلا الخطأين:
```anchorEvalSteps realSeq
notFun <*> notArg
===>
match notFun with
| .ok g => g <$> notArg
| .errors errs =>
  match notArg with
  | .ok _ => .errors errs
  | .errors errs' => .errors (errs ++ errs')
===>
match notArg with
| .ok _ =>
  .errors { head := "First error", tail := [] }
| .errors errs' =>
  .errors ({ head := "First error", tail := [] } ++ errs')
===>
.errors
  ({ head := "First error", tail := [] } ++
   { head := "Second error", tail := []})
===>
.errors {
  head := "First error",
  tail := ["Second error"]
}
```

أما استعمال نسخة {anchorName MonadSeqDesugar}`seq` التي نُفّذت بـ {lit}`>>=`، والمعاد كتابتها هنا إلى {anchorName fakeSeq}`andThen`، فيؤدّي إلى أن يكون الخطأ الأول وحده متاحًا:
```anchorEvalSteps fakeSeq
seq notFun (fun () => notArg)
===>
notFun.andThen fun g =>
notArg.andThen fun y =>
pure (g y)
===>
match notFun with
| .errors errs => .errors errs
| .ok val =>
  (fun g =>
    notArg.andThen fun y =>
    pure (g y)) val
===>
.errors { head := "First error", tail := [] }
```
