module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "التحكم في {term \"instance search\"}[البحث عن المثيلات]" =>
%%%
tag := "out-params"
file := "out-params"
%%%

يكفي {term "instance"}[مثيل] للفئة {moduleName}`Add` للسماح بجمع {term "expression"}[تعبيرين] من النوع {moduleName}`Pos` جمعًا مريحًا، ينتج {moduleName}`Pos` آخر.
لكن في حالات كثيرة، قد يكون من المفيد أن نكون أكثر مرونة ونسمح {term "operator overloading"}[بالتحميل الزائد للمؤثِّرات] تحميلًا _غير متجانس_، حيث يمكن أن تكون {term "argument"}[الوسائط] من أنواع مختلفة.
فمثلًا، جمع {moduleName}`Nat` مع {moduleName}`Pos` أو {moduleName}`Pos` مع {moduleName}`Nat` ينتج دائمًا {moduleName}`Pos`:

```anchor addNatPos
def addNatPos : Nat → Pos → Pos
  | 0, p => p
  | n + 1, p => Pos.succ (addNatPos n p)

def addPosNat : Pos → Nat → Pos
  | p, 0 => p
  | p, n + 1 => Pos.succ (addPosNat p n)
```
تسمح هذه {term "function"}[الدوال] بجمع الأعداد الطبيعية مع الأعداد الموجبة، لكن لا يمكن استعمالها مع {term "type class"}[فئة الأنواع] {moduleName}`Add`، التي تتوقّع أن يكون وسيطا {moduleName}`add` من النوع نفسه.

# {term "overloading"}[التحميلات الزائدة] {term "heterogeneous"}[غير المتجانسة]
%%%
tag := "heterogeneous-operators"
file := "heterogeneous-operators"
%%%

كما ذُكر في القسم الخاص {ref "overloaded-addition"}[بالجمع المحمَّل تحميلًا زائدًا]، يوفّر Lean فئة أنواع اسمها {anchorName chapterIntro}`HAdd` للتحميل الزائد للجمع تحميلًا غير متجانس.
تأخذ الفئة {anchorName chapterIntro}`HAdd` ثلاثة {term "type parameter"}[معاملات نوعية]: نوعَي الوسيطين و{term "return type"}[نوع الإرجاع].
ومثيلا {anchorTerm haddInsts}`HAdd Nat Pos Pos` و{anchorTerm haddInsts}`HAdd Pos Nat Pos` يسمحان باستعمال ترميز الجمع العادي لخلط الأنواع:

```anchor haddInsts
instance : HAdd Nat Pos Pos where
  hAdd := addNatPos

instance : HAdd Pos Nat Pos where
  hAdd := addPosNat
```
وبهذين المثيلين، تعمل الأمثلة الآتية:
```anchor posNatEx
#eval (3 : Pos) + (5 : Nat)
```
```anchorInfo posNatEx
8
```
```anchor natPosEx
#eval (3 : Nat) + (5 : Pos)
```
```anchorInfo natPosEx
8
```

:::paragraph
يشبه تعريف فئة الأنواع {anchorName chapterIntro}`HAdd` كثيرًا التعريف الآتي لـ {moduleName}`HPlus` مع المثيلات المقابلة:

```anchor HPlus
class HPlus (α : Type) (β : Type) (γ : Type) where
  hPlus : α → β → γ
```

```anchor HPlusInstances
instance : HPlus Nat Pos Pos where
  hPlus := addNatPos

instance : HPlus Pos Nat Pos where
  hPlus := addPosNat
```
لكن مثيلات {moduleName}`HPlus` أقل فائدة بكثير من مثيلات {anchorName chapterIntro}`HAdd`.
فعند محاولة استعمال هذه المثيلات مع {kw}`#eval`، يقع خطأ:
```anchor hPlusOops
#eval toString (HPlus.hPlus (3 : Pos) (5 : Nat))
```
```anchorError hPlusOops
typeclass instance problem is stuck
  HPlus Pos Nat ?m.6

Note: Lean will not try to resolve this typeclass instance problem because the third type argument to `HPlus` is a metavariable. This argument must be fully determined before Lean will try to resolve the typeclass.

Hint: Adding type annotations and supplying implicit arguments to functions can give Lean more information for typeclass resolution. For example, if you have a variable `x` that you intend to be a `Nat`, but Lean reports it as having an unresolved type like `?m`, replacing `x` with `(x : Nat)` can get typeclass resolution un-stuck.
```
وتدلّ الرسالة على أن هذا يحدث لأن في النوع {term "metavariable"}[متغيّرًا وصفيًا]، وليس لدى Lean سبيل إلى حلّه.
:::

كما نوقش في {ref "polymorphism"}[الوصف الأولي لتعدد الأشكال]، تمثّل المتغيّرات الوصفية أجزاءً مجهولة من البرنامج تعذّر {term "type inference"}[استنتاجها].
وحين يُكتب تعبير بعد {kw}`#eval`، يحاول Lean تحديد نوعه تلقائيًا.
وفي هذه الحالة، لم يستطع ذلك.
فلأن المعامل النوعي الثالث لـ {anchorName HPlusInstances}`HPlus` كان مجهولًا، لم يستطع Lean إجراء البحث عن مثيل فئة الأنواع، مع أن البحث عن المثيل هو السبيل الوحيد الذي كان يمكن أن يحدّد به Lean نوع التعبير.
أي إن المثيل {anchorTerm HPlusInstances}`HPlus Pos Nat Pos` لا يمكن أن ينطبق إلا إذا كان ينبغي أن يكون نوع التعبير {moduleName}`Pos`، لكن لا شيء في البرنامج سوى المثيل نفسه يدلّ على أنه ينبغي أن يكون له هذا النوع.

من حلول المشكلة ضمان أن الأنواع الثلاثة كلها متاحة بإضافة {term "type annotation"}[تصريح بالنوع] إلى التعبير كله:
```anchor hPlusLotsaTypes
#eval (HPlus.hPlus (3 : Pos) (5 : Nat) : Pos)
```
```anchorInfo hPlusLotsaTypes
8
```
لكن هذا الحل ليس مريحًا جدًا لمستعملي {term "library"}[مكتبة] الأعداد الموجبة.


# {term "output parameter"}[معاملات الخرج]
%%%
tag := "output-parameters"
file := "output-parameters"
%%%

يمكن أيضًا حلّ هذه المشكلة بالتصريح بأن {anchorName HPlus}`γ` _معامل خرج_ (output parameter).
فمعظم معاملات فئات الأنواع مُدخَلات إلى خوارزمية البحث: تُستعمل لاختيار مثيل.
فمثلًا، في مثيل {moduleName}`OfNat`، يُستعمل كلٌّ من النوع والعدد الطبيعي لاختيار تفسير معيّن لقيمة حرفية لعدد طبيعي.
لكن في بعض الحالات، قد يكون من المريح بدء عملية البحث حتى حين لا تكون بعض المعاملات النوعية معروفة بعد، واستعمال المثيلات المكتشفة في البحث لتحديد قيم المتغيّرات الوصفية.
والمعاملات التي لا حاجة إليها لبدء البحث عن المثيل مُخرَجات للعملية، ويُصرَّح بها باستعمال المُعدِّل {moduleName}`outParam`:

```anchor HPlusOut
class HPlus (α : Type) (β : Type) (γ : outParam Type) where
  hPlus : α → β → γ
```

وبمعامل الخرج هذا، يستطيع البحث عن مثيل فئة الأنواع اختيار مثيل دون معرفة {anchorName HPlusOut}`γ` مسبقًا.
فمثلًا:
```anchor hPlusWorks
#eval HPlus.hPlus (3 : Pos) (5 : Nat)
```
```anchorInfo hPlusWorks
8
```

قد يفيد التفكير في معاملات الخرج على أنها تعرّف نوعًا من الدوال.
فكل مثيل لفئة أنواع لها معامل خرج واحد أو أكثر يزوّد Lean بتعليمات لتحديد المُخرَجات من المُدخَلات.
وعملية البحث عن مثيل، ربما عوديًا، تصبح في النهاية أقوى من مجرد {term "overloading"}[التحميل الزائد].
فمعاملات الخرج يمكن أن تحدّد أنواعًا أخرى في البرنامج، والبحث عن المثيلات يستطيع تجميع مجموعة من المثيلات الأساسية في برنامج له هذا النوع.

# {term "default instance"}[المثيلات الافتراضية]
%%%
tag := "default-instances"
file := "default-instances"
%%%

تحديد ما إذا كان المعامل مُدخَلًا أو مُخرَجًا يتحكّم في الظروف التي سيبدأ فيها Lean البحث في فئات الأنواع.
وعلى وجه التحديد، لا يقع البحث في فئات الأنواع حتى تُعرف كل المُدخَلات.
لكن في بعض الحالات، لا تكفي معاملات الخرج، وينبغي أن يقع البحث عن المثيلات أيضًا حين تكون بعض المُدخَلات مجهولة.
وهذا يشبه قليلًا القيم الافتراضية لوسائط الدوال الاختيارية في Python أو Kotlin، إلا أن ما يُختار هنا _أنواع_ افتراضية.

_المثيلات الافتراضية_ (default instances) مثيلات متاحة للبحث عن المثيلات _حتى حين لا تكون كل مُدخَلاتها معروفة_.
وحين يمكن استعمال أحد هذه المثيلات، فإنه سيُستعمل.
وهذا قد يجعل البرامج تجتاز {term "type checking"}[فحص الأنواع] بنجاح، بدلًا من أن تفشل بأخطاء متعلّقة بأنواع مجهولة ومتغيّرات وصفية.
ومن جهة أخرى، قد تجعل المثيلات الافتراضية اختيار المثيلات أقل قابلية للتنبّؤ.
وعلى وجه التحديد، إذا اختير مثيل افتراضي غير مرغوب فيه، فقد يكون للتعبير نوع غير النوع المتوقَّع، وهذا قد يسبّب وقوع أخطاء أنواع مربكة في مواضع أخرى من البرنامج.
فكن انتقائيًا في المواضع التي تستعمل فيها المثيلات الافتراضية!

من الأمثلة على المواضع التي قد تفيد فيها المثيلات الافتراضية مثيلٌ لـ {anchorName HPlusOut}`HPlus` يمكن اشتقاقه من مثيل {moduleName}`Add`.
وبعبارة أخرى، الجمع العادي حالة خاصة من الجمع غير المتجانس تتصادف فيها الأنواع الثلاثة كلها أن تكون متماثلة.
ويمكن تنفيذ ذلك باستعمال المثيل الآتي:

```anchor notDefaultAdd
instance [Add α] : HPlus α α α where
  hPlus := Add.add
```
وبهذا المثيل، يمكن استعمال {anchorName notDefaultAdd}`hPlus` مع أي نوع قابل للجمع، مثل {moduleName}`Nat`:
```anchor hPlusNatNat
#eval HPlus.hPlus (3 : Nat) (5 : Nat)
```
```anchorInfo hPlusNatNat
8
```

لكن هذا المثيل لن يُستعمل إلا في الحالات التي يكون فيها نوعا الوسيطين كلاهما معروفين.
فمثلًا،
```anchor plusFiveThree
#check HPlus.hPlus (5 : Nat) (3 : Nat)
```
ينتج النوع
```anchorInfo plusFiveThree
HPlus.hPlus 5 3 : Nat
```
كما هو متوقَّع، لكن
```anchor plusFiveMeta
#check HPlus.hPlus (5 : Nat)
```
ينتج نوعًا فيه متغيّران وصفيان، أحدهما للوسيط المتبقّي والآخر لنوع الإرجاع:
```anchorInfo plusFiveMeta
HPlus.hPlus 5 : ?m.15752 → ?m.15754
```

في الغالبية العظمى من الحالات، حين يعطي أحدٌ وسيطًا واحدًا للجمع، يكون الوسيط الآخر من النوع نفسه.
ولجعل هذا المثيل مثيلًا افتراضيًا، طبّق عليه {term "attribute"}[السِّمة] {anchorTerm defaultAdd}`default_instance`:

```anchor defaultAdd
@[default_instance]
instance [Add α] : HPlus α α α where
  hPlus := Add.add
```
وبهذا المثيل الافتراضي، يصبح للمثال نوع أكثر فائدة:
```anchor plusFive
#check HPlus.hPlus (5 : Nat)
```
ينتج
```anchorInfo plusFive
HPlus.hPlus 5 : Nat → Nat
```

كل {term "operator"}[مؤثِّر] موجود بنسختين قابلتين للتحميل الزائد، غير متجانسة ومتجانسة، يتبع نمط مثيل افتراضي يسمح باستعمال النسخة المتجانسة في سياقات يُتوقَّع فيها النسخة غير المتجانسة.
فيُستبدل بالمؤثِّر {term "infix"}[الوسطي] استدعاءٌ للنسخة غير المتجانسة، ويُختار المثيل الافتراضي المتجانس حين يكون ذلك ممكنًا.

وبالمثل، مجرد كتابة {anchorTerm fiveType}`5` يعطي {anchorTerm fiveType}`Nat` بدلًا من نوع فيه متغيّر وصفي ينتظر مزيدًا من المعلومات لاختيار مثيل {moduleName}`OfNat`.
وذلك لأن مثيل {moduleName}`OfNat` من أجل {moduleName}`Nat` مثيل افتراضي.

ويمكن أيضًا أن تُسنَد إلى المثيلات الافتراضية _أولويات_ تؤثّر في أيّها سيُختار في الحالات التي قد ينطبق فيها أكثر من مثيل واحد.
ولمزيد من المعلومات عن أولويات المثيلات الافتراضية، يُرجى الرجوع إلى دليل Lean.


# تمارين
%%%
tag := "out-params-exercises"
file := "out-params-exercises"
%%%

عرّف مثيلًا لـ {anchorTerm MulPPoint}`HMul (PPoint α) α (PPoint α)` يضرب كلا الإسقاطين في {term "scalar"}[العدد القياسي].
وينبغي أن يعمل من أجل أي نوع {anchorName MulPPoint}`α` يوجد له مثيل {anchorTerm MulPPoint}`Mul α`.
فمثلًا،
```anchor HMulPPoint
#eval {x := 2.5, y := 3.7 : PPoint Float} * 2.0
```
ينبغي أن ينتج
```anchorInfo HMulPPoint
{ x := 5.000000, y := 7.400000 }
```
