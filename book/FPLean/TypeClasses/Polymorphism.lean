module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true



#doc (Manual) "{term \"type class\"}[فئات الأنواع] و{term \"polymorphism\"}[تعدد الأشكال]" =>
%%%
tag := "tc-polymorphism"
file := "tc-polymorphism"
%%%

قد يكون من المفيد كتابة {term "function"}[دوال] تعمل مع _أي_ {term "overloading"}[تحميل زائد] لدالة معيّنة.
فمثلًا، تعمل {anchorTerm printlnType}`IO.println` مع أي {term "type"}[نوع] له {term "instance"}[مثيل] لـ {anchorTerm printlnType}`ToString`.
ويُشار إلى ذلك بوضع {term "square brackets"}[قوسين مربّعين] حول المثيل المطلوب: نوع {anchorTerm printlnType}`IO.println` هو {anchorTerm printlnType}`{α : Type} → [ToString α] → α → IO Unit`.
ويقول هذا النوع إن {anchorTerm printlnType}`IO.println` تقبل {term "argument"}[وسيطًا] من النوع {anchorTerm printlnType}`α`، الذي ينبغي أن يحدّده Lean تلقائيًا، وإنه يجب أن يكون هناك مثيل {anchorTerm printlnType}`ToString` متاح من أجل {anchorTerm printlnType}`α`.
وهي تُرجع {term "IO action"}[إجراء] {anchorTerm printlnType}`IO`.


# فحص أنواع {term "polymorphic function"}[الدوال متعددة الأشكال]
%%%
tag := "checking-polymorphic-types"
file := "checking-polymorphic-types"
%%%

يتطلّب فحص نوع دالة تأخذ {term "implicit argument"}[وسائط ضمنية] أو تستعمل {term "type class"}[فئات أنواع] استعمال بعض الصياغة الإضافية.
فمجرد كتابة
```anchor printlnMetas
#check (IO.println)
```
ينتج نوعًا فيه {term "metavariable"}[متغيّرات وصفية]:
```anchorInfo printlnMetas
IO.println : ?m.2620 → IO Unit
```
وذلك لأن Lean يبذل قصارى جهده لاكتشاف الوسائط الضمنية، ووجود المتغيّرات الوصفية يدلّ على أنه لم يكتشف بعدُ ما يكفي من معلومات الأنواع ليفعل ذلك.
ولفهم {term "type signature"}[بصمة] دالة، يمكن تعطيل هذه الميزة بوضع علامة {anchorTerm printlnNoMetas}`@` قبل اسم الدالة:
```anchor printlnNoMetas
#check @IO.println
```
```anchorInfo printlnNoMetas
@IO.println : {α : Type u_1} → [ToString α] → α → IO Unit
```
هناك {lit}`u_1` بعد {lit}`Type`، وهو يستعمل ميزة من ميزات Lean لم تُقدَّم بعد.
تجاهل في الوقت الحالي هذه {term "parameter"}[المعاملات] لـ {lit}`Type`.

# تعريف {term "polymorphic function"}[دوال متعددة الأشكال] {term "instance implicit"}[بوسائط المثيلات الضمنية]
%%%
tag := "defining-polymorphic-functions-with-instance-implicits"
file := "defining-polymorphic-functions-with-instance-implicits"
%%%

:::paragraph
تحتاج الدالة التي تجمع كل عناصر قائمة إلى مثيلين: {moduleName}`Add` يسمح بجمع العناصر، ومثيل {moduleName}`OfNat` من أجل {anchorTerm ListSum}`0` يوفّر قيمة معقولة تُرجَع من أجل القائمة الفارغة:

```anchor ListSum
def List.sumOfContents [Add α] [OfNat α 0] : List α → α
  | [] => 0
  | x :: xs => x + xs.sumOfContents
```
ويمكن أيضًا تعريف هذه الدالة باشتراط {anchorTerm ListSumZ}`Zero α` بدلًا من {anchorTerm ListSum}`OfNat α 0`.
والصيغتان متكافئتان، لكن {anchorTerm ListSumZ}`Zero α` قد تكون أسهل قراءةً:

```anchor ListSumZ
def List.sumOfContents [Add α] [Zero α] : List α → α
  | [] => 0
  | x :: xs => x + xs.sumOfContents
```
:::

:::paragraph

يمكن استعمال هذه الدالة مع قائمة من قيم {anchorTerm fourNats}`Nat`:

```anchor fourNats
def fourNats : List Nat := [1, 2, 3, 4]
```
```anchor fourNatsSum
#eval fourNats.sumOfContents
```
```anchorInfo fourNatsSum
10
```
لكن ليس مع قائمة من أعداد {anchorTerm fourPos}`Pos`:

```anchor fourPos
def fourPos : List Pos := [1, 2, 3, 4]
```
```anchor fourPosSum
#eval fourPos.sumOfContents
```
```anchorError fourPosSum
failed to synthesize instance of type class
  Zero Pos

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
وتتضمّن {term "standard library"}[المكتبة المعيارية] في Lean هذه الدالة، واسمها فيها {moduleName}`List.sum`.

:::

تُسمّى مواصفات المثيلات المطلوبة بين قوسين مربّعين _وسائط المثيلات الضمنية_ (instance implicits).
وخلف الكواليس، تعرّف كل فئة أنواع {term "structure"}[بنية] فيها {term "field"}[حقل] لكل عملية محمّلة تحميلًا زائدًا.
والمثيلات قيم من نوع تلك البنية، يحتوي كل حقل فيها على {term "implementation"}[تنفيذ].
وفي موضع الاستدعاء، يتولّى Lean مسؤولية إيجاد قيمة مثيل تُمرَّر لكل وسيط مثيل ضمني.
وأهم فرق بين الوسائط الضمنية العادية ووسائط المثيلات الضمنية هو الاستراتيجية التي يستعملها Lean لإيجاد قيمة الوسيط.
ففي حالة الوسائط الضمنية العادية، يستعمل Lean تقنية تُسمّى _{term "unification"}[التوحيد]_ لإيجاد قيمة وسيط وحيدة تسمح للبرنامج باجتياز {term "type checker"}[فاحص الأنواع].
وهذه العملية لا تعتمد إلا على الأنواع المحدّدة الداخلة في تعريف الدالة وفي موضع الاستدعاء.
أما في وسائط المثيلات الضمنية، فإن Lean يرجع بدلًا من ذلك إلى جدول مدمج من قيم المثيلات.

وكما أخذ مثيل {anchorTerm OfNatPos}`OfNat` من أجل {anchorName OfNatPos}`Pos` عددًا طبيعيًا {anchorName OfNatPos}`n` وسيطًا ضمنيًا تلقائيًا، يمكن للمثيلات نفسها أيضًا أن تأخذ وسائط مثيلات ضمنية.
وقد عرض {ref "polymorphism"}[القسم الخاص بتعدد الأشكال] نوع نقطة متعدد الأشكال:

```anchor PPoint
structure PPoint (α : Type) where
  x : α
  y : α
```
وينبغي أن يجمع جمعُ النقاط الحقلين الأساسيين {anchorName PPoint}`x` و{anchorName PPoint}`y`.
ومن ثَمّ، يتطلّب مثيل {anchorName AddPPoint}`Add` من أجل {anchorName AddPPoint}`PPoint` مثيل {anchorName AddPPoint}`Add` من أجل أيّ نوع كان لهذين الحقلين.
وبعبارة أخرى، يتطلّب مثيل {anchorName AddPPoint}`Add` من أجل {anchorName AddPPoint}`PPoint` مثيل {anchorName AddPPoint}`Add` إضافيًا من أجل {anchorName AddPPoint}`α`:

```anchor AddPPoint
instance [Add α] : Add (PPoint α) where
  add p1 p2 := { x := p1.x + p2.x, y := p1.y + p2.y }
```
وحين يصادف Lean جمع نقطتين، فإنه يبحث عن هذا المثيل ويجده.
ثم يُجري بحثًا إضافيًا عن المثيل {anchorTerm AddPPoint}`Add α`.

وقيم المثيلات المُنشأة بهذه الطريقة قيم من نوع بنية فئة الأنواع.
والبحث العودي الناجح عن مثيل ينتج قيمة بنية فيها {term "reference"}[مرجع] إلى قيمة بنية أخرى.
فمثيل {anchorTerm AddPPointNat}`Add (PPoint Nat)` يحتوي على مرجع إلى مثيل {anchorTerm AddPPointNat}`Add Nat` الذي عُثر عليه.

وعملية البحث العودي هذه تعني أن فئات الأنواع توفّر قوة أكبر بكثير من الدوال المحمّلة تحميلًا زائدًا البسيطة.
فمكتبة من المثيلات متعددة الأشكال مجموعةٌ من لبنات بناء الشفرة سيجمّعها {term "compiler"}[المترجم] بنفسه، دون أن يُعطى سوى النوع المطلوب.
والدوال متعددة الأشكال التي تأخذ وسائط مثيلات طلباتٌ كامنة إلى آلية فئات الأنواع لتجميع دوال مساعدة خلف الكواليس.
ويتحرّر عملاء {term "API"}[واجهة البرمجة] من عبء وصل كل الأجزاء اللازمة معًا يدويًا.


# {term "method"}[الطرائق] و{term "implicit argument"}[الوسائط الضمنية]
%%%
tag := "method-implicit-params"
file := "method-implicit-params"
%%%

قد يكون نوع {anchorTerm ofNatType}`OfNat.ofNat` مفاجئًا.
فهو {anchorTerm ofNatType}`: {α : Type} → (n : Nat) → [OfNat α n] → α`، حيث يظهر الوسيط {anchorTerm ofNatType}`n` من النوع {anchorTerm ofNatType}`Nat` معاملًا صريحًا للدالة.
لكن في {term "declaration"}[تصريح] {term "method"}[الطريقة]، نوع {anchorName OfNat}`ofNat` هو ببساطة {anchorName ofNatType}`α`.
وسبب هذا التناقض الظاهري أن التصريح بفئة أنواع ينتج في الحقيقة ما يأتي:

 * نوع بنية يحتوي على تنفيذ كل عملية محمّلة تحميلًا زائدًا
 * {term "namespace"}[فضاء أسماء] يحمل اسم الفئة نفسه
 * لكل طريقة، دالة في فضاء أسماء الفئة تستخرج تنفيذها من مثيل

وهذا مماثل للطريقة التي يصرّح بها التصريحُ ببنية جديدة أيضًا بدوال {term "accessor"}[الوصول].
والفرق الأساسي أن دوال الوصول في البنية تأخذ قيمة البنية معاملًا صريحًا، بينما تأخذ طرائق فئة الأنواع قيمة المثيل وسيطَ مثيل ضمنيًا يجده Lean تلقائيًا.

ولكي يجد Lean مثيلًا، يجب أن تكون معاملاته متاحة.
وهذا يعني أن كل معامل لفئة الأنواع يجب أن يكون معاملًا للطريقة يقع قبل المثيل.
ويكون الأمر أكثر راحة حين تكون هذه المعاملات ضمنية، لأن Lean يتولّى عمل اكتشاف قيمها.
فمثلًا، نوع {anchorTerm addType}`Add.add` هو {anchorTerm addType}`{α : Type} → [Add α] → α → α → α`.
وفي هذه الحالة، يمكن أن يكون معامل النوع {anchorTerm addType}`α` ضمنيًا لأن وسائط {anchorTerm addType}`Add.add` توفّر معلومات عن النوع الذي قصده المستعمل.
ثم يمكن استعمال هذا النوع للبحث عن مثيل {anchorTerm addType}`Add`.

أما في حالة {anchorName ofNatType}`OfNat.ofNat`، فإن {term "literal"}[القيمة الحرفية] المعيّنة من النوع {moduleName}`Nat` المراد فكّها لا تظهر جزءًا من نوع أي معامل آخر.
وهذا يعني أن Lean لن تكون لديه أي معلومات يستعملها حين يحاول استنتاج المعامل الضمني {anchorName ofNatType}`n`.
وستكون النتيجة واجهة برمجة غير مريحة إطلاقًا.
ولذلك، في هذه الحالات، يستعمل Lean معاملًا صريحًا لطريقة الفئة.



# تمارين
%%%
tag := "type-class-polymorphism-exercises"
file := "type-class-polymorphism-exercises"
%%%

## {term "literal"}[القيم الحرفية] للأعداد الزوجية
%%%
tag := none
%%%


اكتب مثيلًا لـ {anchorName ofNatType}`OfNat` من أجل نوع بيانات الأعداد الزوجية من {ref "even-numbers-ex"}[تمارين القسم السابق] يستعمل البحث العودي عن المثيلات.

## عمق {term "instance search"}[البحث العودي عن المثيلات]
%%%
tag := none
%%%

هناك حدّ لعدد المرّات التي سيحاول فيها مترجم Lean إجراء بحث عودي عن مثيل.
وهذا يضع حدًّا لحجم القيم الحرفية للأعداد الزوجية المعرَّفة في التمرين السابق.
حدّد تجريبيًا ما هذا الحدّ.
