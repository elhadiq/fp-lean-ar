module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Universes"

#doc (Manual) "{term \"universe\"}[الأكوان]" =>
%%%
tag := "universe-levels"
file := "universe-levels"
%%%

توخّيًا للبساطة، تغاضى هذا الكتاب حتى الآن عن ميزة مهمّة في Lean: _{term "universe"}[الأكوان]_.
الكون {term "type"}[نوع] يصنّف أنواعًا أخرى.
واثنان منها مألوفان: {anchorTerm TypeType}`Type` و{anchorTerm PropType}`Prop`.
يصنّف {anchorTerm SomeTypes}`Type` الأنواع العادية، مثل {anchorName SomeTypes}`Nat` و{anchorTerm SomeTypes}`String` و{anchorTerm SomeTypes}`Int → String × Char` و{anchorTerm SomeTypes}`IO Unit`.
ويصنّف {anchorTerm PropType}`Prop` {term "proposition"}[القضايا] التي قد تكون صادقة أو كاذبة، مثل {anchorTerm SomeTypes}`"nisse" = "elf"` أو {anchorTerm SomeTypes}`3 > 2`.
ونوع {anchorTerm PropType}`Prop` هو {anchorTerm SomeTypes}`Type`:
```anchor PropType
#check Prop
```
```anchorInfo PropType
Prop : Type
```

لأسباب تقنية، تلزم أكوان أكثر من هذين الكونين.
وعلى وجه الخصوص، لا يمكن أن يكون {anchorTerm SomeTypes}`Type` نفسه من النوع {anchorTerm SomeTypes}`Type`.
فذلك سيسمح ببناء {term "paradox"}[مفارقة] منطقية ويقوّض فائدة Lean بوصفه {term "theorem prover"}[مُثبِتًا للمبرهنات].

تُعرف الحجّة الصورية على ذلك باسم _مفارقة جيرار_ (Girard's Paradox).
وهي مرتبطة بمفارقة أشهر تُعرف باسم _مفارقة راسل_ (Russell's Paradox)، استُعملت لإظهار أن النسخ الأولى من {term "set theory"}[نظرية المجموعات] غير متّسقة.
في نظريات المجموعات هذه، يمكن تعريف {term "set"}[مجموعة] بخاصية.
فمثلًا، قد تكون لدينا مجموعة كل الأشياء الحمراء، أو مجموعة كل الفواكه، أو مجموعة كل {term "natural numbers"}[الأعداد الطبيعية]، أو حتى مجموعة كل المجموعات.
وبمعلومية مجموعة، يمكن السؤال عما إذا كان {term "element"}[عنصر] معيّن محتوًى فيها.
فمثلًا، الطائر الأزرق ليس محتوًى في مجموعة كل الأشياء الحمراء، لكن مجموعة كل الأشياء الحمراء محتواة في مجموعة كل المجموعات.
بل إن مجموعة كل المجموعات تحتوي حتى على نفسها.

فماذا عن مجموعة كل المجموعات التي لا تحتوي على نفسها؟
إنها تحتوي على مجموعة كل الأشياء الحمراء، لأن مجموعة كل الأشياء الحمراء ليست هي نفسها حمراء.
ولا تحتوي على مجموعة كل المجموعات، لأن مجموعة كل المجموعات تحتوي على نفسها.
لكن هل تحتوي على نفسها؟
إن كانت تحتوي على نفسها، فلا يمكن أن تحتوي على نفسها.
وإن كانت لا تحتوي على نفسها، فيجب أن تحتوي على نفسها.

هذا {term "contradiction"}[تناقض]، وهو يبيّن أن هناك خللًا في الافتراضات الأولية.
وعلى وجه الخصوص، السماح ببناء المجموعات بإعطاء خاصية اعتباطية أقوى مما ينبغي.
وتقيّد النسخ اللاحقة من نظرية المجموعات تكوين المجموعات لإزالة المفارقة.

يمكن بناء مفارقة مرتبطة بها في نسخ من {term "dependent type theory"}[نظرية الأنواع المعتمدة] تُسند النوع {anchorTerm SomeTypes}`Type` إلى {anchorTerm SomeTypes}`Type`.
ولضمان أن تكون لـ Lean أسس منطقية متّسقة وأن يمكن استعماله أداةً للرياضيات، يلزم أن يكون لـ {anchorTerm SomeTypes}`Type` نوع آخر.
ويُسمّى هذا النوع {anchorTerm SomeTypes}`Type 1`:
```anchor TypeType
#check Type
```
```anchorInfo TypeType
Type : Type 1
```
وبالمثل، نوع {anchorTerm Type1Type}`Type 1` هو {anchorTerm Type1Type}`Type 2`،
ونوع {anchorTerm Type2Type}`Type 2` هو {anchorTerm Type2Type}`Type 3`،
ونوع {anchorTerm Type3Type}`Type 3` هو {anchorTerm Type3Type}`Type 4`، وهكذا.

تقع {term "function type"}[أنواع الدوال] في أصغر كون يمكنه احتواء نوع {term "argument"}[الوسيط] و{term "return type"}[نوع الإرجاع] معًا.
وهذا يعني أن نوع {anchorTerm NatNatType}`Nat → Nat` هو {anchorTerm NatNatType}`Type`، ونوع {anchorTerm Fun00Type}`Type → Type` هو {anchorTerm Fun00Type}`Type 1`، ونوع {anchorTerm Fun12Type}`Type 1 → Type 2` هو {anchorTerm Fun12Type}`Type 3`.

ولهذه القاعدة استثناء واحد.
إذا كان نوع إرجاع دالة ما {anchorTerm PropType}`Prop`، فإن نوع الدالة كله يقع في {anchorTerm PropType}`Prop`، حتى لو كان الوسيط في كون أكبر مثل {anchorTerm SomeTypes}`Type` أو حتى {anchorTerm SomeTypes}`Type 1`.
وعلى وجه الخصوص، يعني هذا أن {term "predicate"}[المحمولات] على القيم ذات الأنواع العادية تقع في {anchorTerm PropType}`Prop`.
فمثلًا، يمثّل النوع {anchorTerm FunPropType}`(n : Nat) → n = n + 0` دالة من {anchorTerm SomeTypes}`Nat` إلى {term "evidence"}[دليل] على أنه يساوي نفسه زائد صفر.
ومع أن {anchorTerm SomeTypes}`Nat` يقع في {anchorTerm SomeTypes}`Type`، فإن نوع الدالة هذا يقع في {anchorTerm FunPropType}`Prop` بسبب هذه القاعدة.
وبالمثل، مع أن {anchorTerm SomeTypes}`Type` يقع في {anchorTerm SomeTypes}`Type 1`، فإن نوع الدالة {anchorTerm FunTypePropType}`Type → 2 + 2 = 4` يظلّ في {anchorTerm FunTypePropType}`Prop`.

# الأنواع التي يعرّفها المستعمل
%%%
tag := "inductive-type-universes"
file := "inductive-type-universes"
%%%

يمكن التصريح بأن {term "structure"}[البنى] و{term "inductive datatype"}[أنواع البيانات الاستقرائية] تقع في أكوان معيّنة.
ثم يفحص Lean ما إذا كان كل نوع بيانات يتجنّب المفارقات بوجوده في كون كبير بما يكفي لمنعه من احتواء نوعه نفسه.
فمثلًا، في التصريح الآتي، صُرِّح بأن {anchorName MyList1}`MyList` يقع في {anchorTerm SomeTypes}`Type`، وكذلك {term "type argument"}[وسيطه النوعي] {anchorName MyList1}`α`:

```anchor MyList1
inductive MyList (α : Type) : Type where
  | nil : MyList α
  | cons : α → MyList α → MyList α
```
و{anchorTerm MyList1Type}`MyList` نفسه من النوع {anchorTerm MyList1Type}`Type → Type`.
وهذا يعني أنه لا يمكن استعماله لاحتواء أنواع فعلية، لأن وسيطه سيكون عندئذ {anchorTerm SomeTypes}`Type`، الذي هو من النوع {anchorTerm SomeTypes}`Type 1`:
```anchor myListNat1Err
def myListOfNat : MyList Type :=
  .cons Nat .nil
```
```anchorError myListNat1Err
Application type mismatch: The argument
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  MyList Type
```

وتعديل {anchorName MyList2}`MyList` بحيث يكون وسيطه من {anchorTerm MyList2}`Type 1` يؤدّي إلى تعريف يرفضه Lean:
```anchor MyList2
inductive MyList (α : Type 1) : Type where
  | nil : MyList α
  | cons : α → MyList α → MyList α
```
```anchorError MyList2
Invalid universe level in constructor `MyList.cons`: Parameter has type
  α
at universe level
  2
which is not less than or equal to the inductive type's resulting universe level
  1
```
يقع هذا الخطأ لأن وسيط {anchorTerm MyList2}`cons` الذي نوعه {anchorName MyList2}`α` من كون أكبر من كون {anchorName MyList2}`MyList`.
ووضع {anchorName MyList2}`MyList` نفسه في {anchorTerm SomeTypes}`Type 1` يحلّ هذه المشكلة، لكن على حساب أن يصبح {anchorName MyList2}`MyList` نفسه غير مريح للاستعمال في السياقات التي تتوقّع {anchorTerm SomeTypes}`Type`.

القواعد المحدّدة التي تحكم ما إذا كان نوع البيانات مسموحًا به معقّدة بعض الشيء.
وعمومًا، الأسهل أن تبدأ بنوع البيانات في الكون نفسه الذي فيه أكبر وسائطه.
ثم إذا رفض Lean التعريف، فارفع مستواه بواحد، وعادةً ما ينجح ذلك.

# {term "universe polymorphism"}[تعددية الأكوان]
%%%
tag := "universe-polymorphism"
file := "universe-polymorphism"
%%%

قد يؤدّي تعريف نوع بيانات في كون معيّن إلى تكرار الشفرة.
فوضع {anchorName MyList1}`MyList` في {anchorTerm MyList1Type}`Type → Type` يعني أنه لا يمكن استعماله من أجل قائمة فعلية من الأنواع.
ووضعه في {anchorTerm MyList15Type}`Type 1 → Type 1` يعني أنه لا يمكن استعماله من أجل قائمة من قوائم الأنواع.
وبدلًا من نسخ نوع البيانات ولصقه لإنشاء نسخ في {anchorTerm SomeTypes}`Type` و{anchorTerm SomeTypes}`Type 1` و{anchorTerm Type2Type}`Type 2` وهكذا، يمكن استعمال ميزة تُسمّى _{term "universe polymorphism"}[تعددية الأكوان]_ لكتابة تعريف واحد يمكن استعماله في أيٍّ من هذه الأكوان.

تستعمل {term "polymorphic type"}[الأنواع متعدّدة الأشكال] العادية متغيّرات تنوب عن الأنواع في التعريف.
وهذا يسمح لـ Lean بملء المتغيّرات بطرق مختلفة، مما يتيح استعمال هذه التعريفات مع أنواع متنوّعة.
وبالمثل، تسمح تعددية الأكوان لمتغيّرات بأن تنوب عن الأكوان في التعريف، مما يتيح لـ Lean ملأها بطرق مختلفة بحيث يمكن استعمالها مع أكوان متنوّعة.
وكما جرى العُرف على تسمية الوسائط النوعية بحروف يونانية، جرى العُرف على تسمية وسائط الأكوان {lit}`u` و{lit}`v` و{lit}`w`.

لا يحدّد هذا التعريف لـ {anchorName MyList3}`MyList` {term "universe level"}[مستوى كون] معيّنًا، بل يستعمل متغيّرًا {anchorTerm MyList3}`u` ينوب عن أي مستوى.
فإذا استُعمل نوع البيانات الناتج مع {anchorTerm SomeTypes}`Type`، فإن {anchorTerm MyList3}`u` هو {lit}`0`، وإذا استُعمل مع {anchorTerm Fun12Type}`Type 3`، فإن {anchorTerm MyList3}`u` هو {lit}`3`:

```anchor MyList3
inductive MyList (α : Type u) : Type u where
  | nil : MyList α
  | cons : α → MyList α → MyList α
```

وبهذا التعريف، يمكن استعمال التعريف نفسه لـ {anchorName MyList3}`MyList` لاحتواء أعداد طبيعية فعلية ولاحتواء نوع الأعداد الطبيعية نفسه:

```anchor myListOfNat3
def myListOfNumbers : MyList Nat :=
  .cons 0 (.cons 1 .nil)

def myListOfNat : MyList Type :=
  .cons Nat .nil
```
ويمكنه حتى احتواء نفسه:

```anchor myListOfList3
def myListOfList : MyList (Type → Type) :=
  .cons MyList .nil
```

قد يبدو أن هذا يجعل كتابة مفارقة منطقية ممكنة.
ففي النهاية، الغاية كلها من نظام الأكوان هي استبعاد الأنواع التي تشير إلى نفسها.
لكن خلف الكواليس، يُزوَّد كل ورود لـ {anchorName MyList3}`MyList` بوسيط هو مستوى كون.
وفي الجوهر، أنشأ التعريف متعدد الأكوان لـ {anchorName MyList3}`MyList` _نسخة_ من نوع البيانات في كل مستوى، ووسيط المستوى يختار النسخة المطلوب استعمالها.
وتُكتب وسائط المستوى هذه بنقطة و{term "curly braces"}[أقواس معقوصة]، أي {anchorTerm MyListDotZero}`MyList.{0} : Type → Type` و{anchorTerm MyListDotOne}`MyList.{1} : Type 1 → Type 1` و{anchorTerm MyListDotTwo}`MyList.{2} : Type 2 → Type 2`.

وبكتابة المستويات صراحةً، يصبح المثال السابق:

```anchor myListOfList3Expl
def myListOfNumbers : MyList.{0} Nat :=
  .cons 0 (.cons 1 .nil)

def myListOfNat : MyList.{1} Type :=
  .cons Nat .nil

def myListOfList : MyList.{1} (Type → Type) :=
  .cons MyList.{0} .nil
```

حين يأخذ تعريف متعدد الأكوان عدة أنواع وسائط، من الجيد إعطاء كل وسيط متغيّر مستوى خاصًا به لتحقيق أكبر قدر من المرونة.
فمثلًا، يمكن كتابة نسخة من {anchorName SumNoMax}`Sum` بوسيط مستوى واحد كما يأتي:

```anchor SumNoMax
inductive Sum (α : Type u) (β : Type u) : Type u where
  | inl : α → Sum α β
  | inr : β → Sum α β
```
ويمكن استعمال هذا التعريف في مستويات متعددة:

```anchor SumPoly
def stringOrNat : Sum String Nat := .inl "hello"

def typeOrType : Sum Type Type := .inr Nat
```
لكنه يتطلّب أن يكون كلا الوسيطين في الكون نفسه:
```anchor stringOrTypeLevels
def stringOrType : Sum String Type := .inr Nat
```
```anchorError stringOrTypeLevels
Application type mismatch: The argument
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  Sum String Type
```

يمكن جعل نوع البيانات هذا أكثر مرونة باستعمال متغيّرين مختلفين لمستويَي كونَي الوسيطين النوعيين، ثم التصريح بأن نوع البيانات الناتج يقع في أكبرهما:

```anchor SumMax
inductive Sum (α : Type u) (β : Type v) : Type (max u v) where
  | inl : α → Sum α β
  | inr : β → Sum α β
```
وهذا يسمح باستعمال {anchorName SumMax}`Sum` مع وسائط من أكوان مختلفة:

```anchor stringOrTypeSum
def stringOrType : Sum String Type := .inr Nat
```

في المواضع التي يتوقّع فيها Lean مستوى كون، يُسمح بأيٍّ مما يأتي:
 * مستوى معيّن، مثل {lit}`0` أو {lit}`1`
 * متغيّر ينوب عن مستوى، مثل {anchorTerm SumMax}`u` أو {anchorTerm SumMax}`v`
 * أكبر مستويين، ويُكتب {anchorTerm SumMax}`max` مطبَّقًا على المستويين
 * زيادة في المستوى، وتُكتب بـ {anchorTerm someTrueProps}`+ 1`

## كتابة تعريفات متعددة الأكوان
%%%
tag := none
%%%

حتى الآن، كان كل نوع بيانات عُرِّف في هذا الكتاب في {anchorTerm SomeTypes}`Type`، وهو أصغر كون للبيانات.
وعند عرض أنواع بيانات متعددة الأشكال من {term "standard library"}[المكتبة المعيارية] في Lean، مثل {anchorName SomeTypes}`List` و{anchorName SumMax}`Sum`، أنشأ هذا الكتاب نسخًا منها ليست متعددة الأكوان.
أما النسخ الحقيقية فتستعمل تعددية الأكوان لإتاحة إعادة استعمال الشفرة بين البرامج على مستوى الأنواع والبرامج التي ليست على مستوى الأنواع.

هناك بضعة إرشادات عامة تُتَّبع عند كتابة أنواع متعددة الأكوان.
أولًا، ينبغي أن تكون للوسائط النوعية المستقلة متغيّرات كون مختلفة، مما يتيح استعمال التعريف متعدد الأشكال مع وسائط أكثر تنوّعًا، ويزيد إمكان إعادة استعمال الشفرة.
ثانيًا، يقع النوع كله عادةً إما في أكبر متغيّرات الكون كلها، وإما في ما يزيد على هذا الأكبر بواحد.
جرّب أصغر الاثنين أولًا.
وأخيرًا، من الجيد وضع النوع الجديد في أصغر كون ممكن، مما يسمح باستعماله بمرونة أكبر في سياقات أخرى.
أما الأنواع غير متعددة الأشكال، مثل {anchorTerm SomeTypes}`Nat` و{anchorName SomeTypes}`String`، فيمكن وضعها مباشرةً في {anchorTerm Type0Type}`Type 0`.

## {anchorTerm PropType}`Prop` وتعدد الأشكال
%%%
tag := none
%%%


وكما يصف {anchorTerm SomeTypes}`Type` و{anchorTerm SomeTypes}`Type 1` وهكذا أنواعًا تصنّف البرامج والبيانات، يصنّف {anchorTerm PropType}`Prop` القضايا المنطقية.
والنوع الواقع في {anchorTerm PropType}`Prop` يصف ما يُعدّ دليلًا مقنعًا على صدق عبارة ما.
والقضايا تشبه الأنواع العادية من وجوه كثيرة: فيمكن التصريح بها استقرائيًا، ويمكن أن تكون لها {term "constructor"}[مُنشئات]، ويمكن للدوال أن تأخذ القضايا وسائط.
لكن خلافًا لأنواع البيانات، لا يهمّ عادةً _أي_ دليل يُقدَّم على صدق العبارة، بل يهمّ فقط _أن_ يُقدَّم دليل.
وفي المقابل، من المهم جدًا ألا يكتفي البرنامج بإرجاع {anchorTerm SomeTypes}`Nat`، بل أن يكون هو {anchorTerm SomeTypes}`Nat` _الصحيح_.

يقع {anchorTerm PropType}`Prop` في أسفل {term "hierarchy"}[هرمية] الأكوان، ونوع {anchorTerm PropType}`Prop` هو {anchorTerm SomeTypes}`Type`.
وهذا يعني أن {anchorTerm PropType}`Prop` وسيط مناسب يُعطى لـ {anchorName SomeTypes}`List`، للسبب نفسه الذي يجعل {anchorTerm SomeTypes}`Nat` مناسبًا.
وقوائم القضايا نوعها {anchorTerm SomeTypes}`List Prop`:

```anchor someTrueProps
def someTruePropositions : List Prop := [
  1 + 1 = 2,
  "Hello, " ++ "world!" = "Hello, world!"
]
```
وملء وسيط الكون صراحةً يبيّن أن {anchorTerm PropType}`Prop` من النوع {anchorTerm SomeTypes}`Type`:

```anchor someTruePropsExp
def someTruePropositions : List.{0} Prop := [
  1 + 1 = 2,
  "Hello, " ++ "world!" = "Hello, world!"
]
```

خلف الكواليس، يتّحد {anchorTerm PropType}`Prop` و{anchorTerm SomeTypes}`Type` في هرمية واحدة تُسمّى {anchorTerm SomeTypes}`Sort`.
فـ {anchorTerm PropType}`Prop` هو نفسه {anchorTerm sorts}`Sort 0`، و{anchorTerm Type0Type}`Type 0` هو {anchorTerm sorts}`Sort 1`، و{anchorTerm SomeTypes}`Type 1` هو {anchorTerm sorts}`Sort 2`، وهكذا.
بل إن {anchorTerm sorts}`Type u` هو نفسه {anchorTerm sorts}`Sort (u+1)`.
وعند كتابة برامج بـ Lean، لا يكون هذا مهمًّا عادةً، لكنه قد يظهر في رسائل الخطأ من حين إلى آخر، وهو يفسّر اسم الفئة {anchorName sorts}`CoeSort`.
وإضافة إلى ذلك، فإن كون {anchorTerm PropType}`Prop` هو {anchorTerm sorts}`Sort 0` يجعل مؤثِّر كون آخر مفيدًا.
فمستوى الكون {lit}`imax u v` هو {lit}`0` حين يكون {anchorTerm sorts}`v` هو {lit}`0`، وإلا فهو الأكبر من بين {anchorTerm sorts}`u` و{anchorTerm sorts}`v`.
ومع {anchorTerm sorts}`Sort`، يسمح هذا باستعمال القاعدة الخاصة بالدوال التي تُرجع {anchorTerm PropType}`Prop` عند كتابة شفرة ينبغي أن تكون قابلة للنقل قدر الإمكان بين كونَي {anchorTerm PropType}`Prop` و{anchorTerm SomeTypes}`Type`.

# تعدد الأشكال في التطبيق العملي
%%%
tag := none
%%%

في بقية الكتاب، ستستعمل تعريفات أنواع البيانات والبنى والفئات متعددة الأشكال تعددية الأكوان كي تكون متّسقة مع مكتبة Lean المعيارية.
وسيتيح ذلك أن يكون العرض الكامل للفئات {moduleName}`Functor` و{anchorName next}`Applicative` و{anchorName next}`Monad` متّسقًا تمامًا مع تعريفاتها الفعلية.
