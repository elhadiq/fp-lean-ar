module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "البدائل" =>
%%%
tag := "alternative"
file := "alternative"
%%%


# التعافي من الفشل
%%%
tag := "alternative-recovery"
file := "alternative-recovery"
%%%

يمكن أيضًا استعمال {anchorName Validate}`Validate` في المواقف التي توجد فيها أكثر من طريقة واحدة ليكون المُدخَل مقبولًا.
فمن أجل استمارة الإدخال {anchorName RawInput}`RawInput`، قد تكون مجموعة بديلة من قواعد العمل تنفّذ أعراف نظام قديم كما يأتي:

 1. يجب على كل المستعملين من البشر تقديم سنة ميلاد من أربعة أرقام.
 2. لا يحتاج المستعملون المولودون قبل 1970 إلى تقديم أسمائهم، لأن السجلات الأقدم غير مكتملة.
 3. يجب على المستعملين المولودين بعد 1970 تقديم أسمائهم.
 4. ينبغي للشركات أن تُدخل {anchorTerm checkCompany}`"FIRM"` سنةَ ميلاد لها وأن تقدّم اسم شركة.

لم يُنصّ على شيء خاص بالمستعملين المولودين سنة 1970.
والمتوقَّع أنهم إما سيستسلمون، وإما سيكذبون بشأن سنة ميلادهم، وإما سيتّصلون هاتفيًا.
وتعدّ الشركة هذا كلفة مقبولة من كُلَف مزاولة الأعمال.

يعبّر {term "inductive type"}[النوع الاستقرائي] الآتي عن القيم التي يمكن إنتاجها من هذه القواعد المذكورة:

```anchor LegacyCheckedInput
abbrev NonEmptyString := {s : String // s ≠ ""}

inductive LegacyCheckedInput where
  | humanBefore1970 :
    (birthYear : {y : Nat // y > 999 ∧ y < 1970}) →
    String →
    LegacyCheckedInput
  | humanAfter1970 :
    (birthYear : {y : Nat // y > 1970}) →
    NonEmptyString →
    LegacyCheckedInput
  | company :
    NonEmptyString →
    LegacyCheckedInput
deriving Repr
```

لكن المتحقِّق الخاص بهذه القواعد أكثر تعقيدًا، إذ يجب أن يعالج الحالات الثلاث كلها.
ومع أنه يمكن كتابته سلسلةً من تعابير {kw}`if` المتداخلة، فمن الأسهل تصميم الحالات الثلاث مستقلةً ثم تركيبها.
وهذا يتطلّب وسيلة للتعافي من الفشل مع الحفاظ على {term "error message"}[رسائل الخطأ]:

```anchor ValidateorElse
def Validate.orElse
    (a : Validate ε α)
    (b : Unit → Validate ε α) :
    Validate ε α :=
  match a with
  | .ok x => .ok x
  | .errors errs1 =>
    match b () with
    | .ok x => .ok x
    | .errors errs2 => .errors (errs1 ++ errs2)
```

هذا النمط في التعافي من حالات الفشل شائع بما يكفي ليكون لدى Lean صياغة مضمَّنة له، مرتبطة {term "type class"}[بفئة أنواع] تُسمّى {anchorName OrElse}`OrElse`:

```anchor OrElse
class OrElse (α : Type) where
  orElse : α → (Unit → α) → α
```
التعبير {anchorTerm OrElseSugar}`E1 <|> E2` اختصار لـ {anchorTerm OrElseSugar}`OrElse.orElse E1 (fun () => E2)`.
ومثيل {anchorName OrElse}`OrElse` من أجل {anchorName Validate}`Validate` يسمح باستعمال هذه الصياغة للتعافي من الأخطاء:

```anchor OrElseValidate
instance : OrElse (Validate ε α) where
  orElse := Validate.orElse
```

يمكن بناء المتحقِّق الخاص بـ {anchorName LegacyCheckedInput}`LegacyCheckedInput` من متحقِّق لكل {term "constructor"}[مُنشئ].
تنصّ قواعد الشركة على أن تكون سنة الميلاد السلسلة النصية {anchorTerm checkCompany}`"FIRM"` وأن يكون الاسم غير فارغ.
لكن ليس في المُنشئ {anchorName names1}`LegacyCheckedInput.company` أي تمثيل لسنة الميلاد على الإطلاق، لذا لا توجد طريقة سهلة لإنجاز ذلك باستعمال {anchorTerm checkCompanyProv}`<*>`.
والحلّ هو أن تُستعمل مع {anchorTerm checkCompanyProv}`<*>` دالة تتجاهل وسيطها.

يمكن التحقّق من أن شرطًا {term "Boolean"}[منطقيًا] محقَّق دون تسجيل أي {term "evidence"}[دليل] على ذلك في نوع، وذلك باستعمال {anchorName checkThat}`checkThat`:

```anchor checkThat
def checkThat (condition : Bool)
    (field : Field) (msg : String) :
    Validate (Field × String) Unit :=
  if condition then pure () else reportError field msg
```
يستعمل هذا التعريف لـ {anchorName checkCompanyProv}`checkCompany` الدالة {anchorName checkCompanyProv}`checkThat`، ثم يتخلّص من قيمة {anchorName checkThat}`Unit` الناتجة:

```anchor checkCompanyProv
def checkCompany (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  pure (fun () name => .company name) <*>
    checkThat (input.birthYear == "FIRM")
      "birth year" "FIRM if a company" <*>
    checkName input.name
```

لكن هذا التعريف مزدحم جدًا.
ويمكن تبسيطه بطريقتين.
الأولى هي استبدال نسخة متخصّصة تتجاهل تلقائيًا القيمة التي يُرجعها الوسيط الأول، تُسمّى {anchorTerm checkCompany}`*>`، بالاستعمال الأول لـ {anchorTerm checkCompanyProv}`<*>`.
وهذا المؤثِّر تتحكّم فيه أيضًا فئة أنواع، تُسمّى {anchorName ClassSeqRight}`SeqRight`، و{anchorTerm seqRightSugar}`E1 *> E2` {term "syntactic sugar"}[سكر نحوي] لـ {anchorTerm seqRightSugar}`SeqRight.seqRight E1 (fun () => E2)`:

```anchor ClassSeqRight
class SeqRight (f : Type → Type) where
  seqRight : f α → (Unit → f β) → f β
```
ولـ {anchorName ClassSeqRight}`seqRight` تنفيذ افتراضي بدلالة {anchorName fakeSeq}`seq`: {lit}`seqRight (a : f α) (b : Unit → f β) : f β := pure (fun _ x => x) <*> a <*> b ()`.

وباستعمال {anchorName ClassSeqRight}`seqRight`، تصبح {anchorName checkCompanyProv2}`checkCompany` أبسط:

```anchor checkCompanyProv2
def checkCompany (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  checkThat (input.birthYear == "FIRM")
    "birth year" "FIRM if a company" *>
  pure .company <*> checkName input.name
```
وهناك تبسيط آخر ممكن.
فمن أجل كل {anchorName ApplicativeExcept}`Applicative`، {anchorTerm ApplicativeLaws}`pure f <*> E` مكافئ لـ {anchorTerm ApplicativeLaws}`f <$> E`.
وبعبارة أخرى، استعمال {anchorName fakeSeq}`seq` لتطبيق دالة وُضعت في نوع {anchorName ApplicativeExtendsFunctorOne}`Applicative` باستعمال {anchorName ApplicativeExtendsFunctorOne}`pure` أكثر مما يلزم، وكان يمكن تطبيق الدالة باستعمال {anchorName ApplicativeLaws}`Functor.map` فحسب.
وهذا التبسيط ينتج:

```anchor checkCompany
def checkCompany (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  checkThat (input.birthYear == "FIRM")
    "birth year" "FIRM if a company" *>
  .company <$> checkName input.name
```

يستعمل المُنشئان المتبقّيان لـ {anchorName LegacyCheckedInput}`LegacyCheckedInput` {term "subtype"}[أنواعًا فرعية] لحقولهما.
وستجعل أداة عامة الغرض لفحص الأنواع الفرعية قراءتهما أسهل:

```anchor checkSubtype
def checkSubtype {α : Type} (v : α) (p : α → Prop) [Decidable (p v)]
    (err : ε) : Validate ε {x : α // p x} :=
  if h : p v then
    pure ⟨v, h⟩
  else
    .errors { head := err, tail := [] }
```
في قائمة وسائط الدالة، من المهم أن تقع فئة الأنواع {anchorTerm checkSubtype}`[Decidable (p v)]` بعد تحديد الوسيطين {anchorName checkSubtype}`v` و{anchorName checkSubtype}`p`.
وإلا فإنها ستشير إلى مجموعة إضافية من {term "implicit argument"}[الوسائط الضمنية] التلقائية، لا إلى القيم المعطاة يدويًا.
ومثيل {anchorName checkSubtype}`Decidable` هو ما يسمح بفحص القضية {anchorTerm checkSubtype}`p v` باستعمال {kw}`if`.

لا تحتاج حالتا البشر إلى أي أدوات إضافية:

```anchor checkHumanBefore1970
def checkHumanBefore1970 (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  (checkYearIsNat input.birthYear).andThen fun y =>
    .humanBefore1970 <$>
      checkSubtype y (fun x => x > 999 ∧ x < 1970)
        ("birth year", "less than 1970") <*>
      pure input.name
```

```anchor checkHumanAfter1970
def checkHumanAfter1970 (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  (checkYearIsNat input.birthYear).andThen fun y =>
    .humanAfter1970 <$>
      checkSubtype y (· > 1970)
        ("birth year", "greater than 1970") <*>
      checkName input.name
```

ويمكن تركيب المتحقِّقات الخاصة بالحالات الثلاث باستعمال {anchorTerm OrElseSugar}`<|>`:

```anchor checkLegacyInput
def checkLegacyInput (input : RawInput) :
    Validate (Field × String) LegacyCheckedInput :=
  checkCompany input <|>
  checkHumanBefore1970 input <|>
  checkHumanAfter1970 input
```

تُرجع الحالات الناجحة مُنشئات {anchorName LegacyCheckedInput}`LegacyCheckedInput`، كما هو متوقَّع:
```anchor trollGroomers
#eval checkLegacyInput ⟨"Johnny's Troll Groomers", "FIRM"⟩
```
```anchorInfo trollGroomers
Validate.ok (LegacyCheckedInput.company "Johnny's Troll Groomers")
```
```anchor johnny
#eval checkLegacyInput ⟨"Johnny", "1963"⟩
```
```anchorInfo johnny
Validate.ok (LegacyCheckedInput.humanBefore1970 1963 "Johnny")
```
```anchor johnnyAnon
#eval checkLegacyInput ⟨"", "1963"⟩
```
```anchorInfo johnnyAnon
Validate.ok (LegacyCheckedInput.humanBefore1970 1963 "")
```

وأسوأ مُدخَل ممكن يُرجع كل الإخفاقات الممكنة:
```anchor allFailures
#eval checkLegacyInput ⟨"", "1970"⟩
```
```anchorInfo allFailures
Validate.errors
  { head := ("birth year", "FIRM if a company"),
    tail := [("name", "Required"),
             ("birth year", "less than 1970"),
             ("birth year", "greater than 1970"),
             ("name", "Required")] }
```


# الفئة {lit}`Alternative`
%%%
tag := "Alternative"
file := "Alternative"
%%%

تدعم أنواع كثيرة فكرة الفشل والتعافي.
الموناد {anchorName AlternativeMany}`Many` من القسم عن {ref "nondeterministic-search"}[تقييم التعابير الحسابية في مونادات متنوّعة] واحد من هذه الأنواع، وكذلك {anchorName AlternativeOption}`Option`.
وكلاهما يدعم الفشل دون ذكر سبب (خلافًا لـ {anchorName ApplicativeExcept}`Except` و{anchorName Validate}`Validate` مثلًا، اللذين يتطلّبان إشارة ما إلى الخطأ الذي وقع).

تصف الفئة {anchorName FakeAlternative}`Alternative` {term "applicative functor"}[الداليات التطبيقية] التي لها مؤثِّرات إضافية للفشل والتعافي:

```anchor FakeAlternative
class Alternative (f : Type → Type) extends Applicative f where
  failure : f α
  orElse : f α → (Unit → f α) → f α
```
وكما يحصل منفّذو {anchorTerm misc}`Add α` على مثيلات {anchorTerm misc}`HAdd α α α` مجانًا، يحصل منفّذو {anchorName FakeAlternative}`Alternative` على مثيلات {anchorName OrElse}`OrElse` مجانًا:

```anchor AltOrElse
instance [Alternative f] : OrElse (f α) where
  orElse := Alternative.orElse
```

يُبقي تنفيذ {anchorName FakeAlternative}`Alternative` من أجل {anchorName ApplicativeOption}`Option` الوسيط الأول الذي ليس {anchorName ApplicativeOption}`none`:

```anchor AlternativeOption
instance : Alternative Option where
  failure := none
  orElse
    | some x, _ => some x
    | none, y => y ()
```
وبالمثل، يتّبع التنفيذ من أجل {anchorName AlternativeMany}`Many` البنية العامة لـ {moduleName (module := Examples.Monads.Many)}`Many.union`، مع فروق طفيفة سببها أن معاملات {anchorName guard}`Unit` التي تُحدث {term "lazy evaluation"}[التقييم الكسول] موضوعة في مكان مختلف:

```anchor AlternativeMany
def Many.orElse : Many α → (Unit → Many α) → Many α
  | .none, ys => ys ()
  | .more x xs, ys => .more x (fun () => orElse (xs ()) ys)

instance : Alternative Many where
  failure := .none
  orElse := Many.orElse
```

ومثل فئات الأنواع الأخرى، تتيح {anchorName FakeAlternative}`Alternative` تعريف عمليات متنوّعة تعمل مع _أي_ دالي تطبيقي ينفّذ {anchorName FakeAlternative}`Alternative`.
ومن أهمها {anchorName guard}`guard`، التي تسبّب {anchorName guard}`failure` حين تكون {term "proposition"}[قضية] {term "decidable"}[قابلة للتقرير] كاذبة:

```anchor guard
def guard [Alternative f] (p : Prop) [Decidable p] : f Unit :=
  if p then
    pure ()
  else failure
```
وهي مفيدة جدًا في البرامج المونادية لإنهاء التنفيذ مبكرًا.
وفي {anchorName evenDivisors}`Many`، يمكن استعمالها لاستبعاد {term "branch"}[فرع] كامل من البحث، كما في البرنامج الآتي الذي يحسب كل القواسم الزوجية {term "natural numbers"}[لعدد طبيعي]:

```anchor evenDivisors
def Many.countdown : Nat → Many Nat
  | 0 => .none
  | n + 1 => .more n (fun () => countdown n)

def evenDivisors (n : Nat) : Many Nat := do
  let k ← Many.countdown (n + 1)
  guard (k % 2 = 0)
  guard (n % k = 0)
  pure k
```
وتشغيله على {anchorTerm evenDivisors20}`20` ينتج النتائج المتوقَّعة:
```anchor evenDivisors20
#eval (evenDivisors 20).takeAll
```
```anchorInfo evenDivisors20
[20, 10, 4, 2]
```


# تمارين
%%%
tag := "Alternative-exercises"
file := "Alternative-exercises"
%%%

## تحسين سهولة استعمال التحقّق
%%%
tag := none
%%%

قد تصعب قراءة الأخطاء التي تُرجعها برامج {anchorName Validate}`Validate` التي تستعمل {anchorTerm OrElseSugar}`<|>`، لأن وجود خطأ في قائمة الأخطاء لا يعني إلا أنه يمكن بلوغه عبر _مسار ما_ في الشفرة.
ويمكن استعمال تقرير أخطاء أكثر تنظيمًا لإرشاد المستعمل في العملية على نحو أدقّ:

 * استبدل {term "type variable"}[متغيّرًا نوعيًا] مجردًا بـ {anchorName Validate}`NonEmptyList` في {anchorName misc}`Validate.errors`، ثم حدّث تعريفَي المثيلين {anchorTerm ApplicativeValidate}`Applicative (Validate ε)` و{anchorTerm OrElseValidate}`OrElse (Validate ε α)` بحيث لا يتطلّبان إلا توفّر مثيل {anchorTerm misc}`Append ε`.
 * عرّف دالة {anchorTerm misc}`Validate.mapErrors : Validate ε α → (ε → ε') → Validate ε' α` تحوّل كل الأخطاء في عملية تحقّق.
 * باستعمال {term "datatype"}[نوع البيانات] {anchorName TreeError}`TreeError` لتمثيل الأخطاء، أعِد كتابة نظام التحقّق القديم بحيث يتتبّع مساره عبر البدائل الثلاثة.
 * اكتب دالة {anchorTerm misc}`report : TreeError → String` تُخرج عرضًا سهل القراءة للمستعمل لما تراكم في {anchorName TreeError}`TreeError` من {term "warning"}[تحذيرات] وأخطاء.

```anchor TreeError
inductive TreeError where
  | field : Field → String → TreeError
  | path : String → TreeError → TreeError
  | both : TreeError → TreeError → TreeError

instance : Append TreeError where
  append := .both
```
