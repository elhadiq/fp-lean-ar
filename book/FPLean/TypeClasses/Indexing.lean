module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "{term \"array\"}[المصفوفات] و{term \"indexing\"}[الفهرسة]" =>


يصف {ref "props-proofs-indexing"}[الفاصل] كيفية استعمال ترميز {term "indexing"}[الفهرسة] للبحث عن عناصر في قائمة بحسب موضعها.
وهذه الصياغة تحكمها أيضًا {term "type class"}[فئة أنواع]، ويمكن استعمالها مع أنواع مختلفة متنوّعة.

# {term "array"}[المصفوفات]
%%%
tag := "array-indexing"
file := "array-indexing"
%%%

فمثلًا، {term "array"}[المصفوفات] في Lean أكفأ بكثير من {term "linked list"}[القوائم المترابطة] في معظم الأغراض.
في Lean، النوع {anchorTerm arrVsList}`Array α` مصفوفة ذات حجم ديناميكي تحمل قيمًا من النوع {anchorName arrVsList}`α`، مثل {java}`ArrayList` في Java، أو {cpp}`std::vector` في C++‎، أو {rust}`Vec` في Rust.
وخلافًا لـ {anchorTerm arrVsList}`List`، التي فيها {term "pointer"}[مؤشّر] غير مباشر عند كل استعمال للمُنشئ {anchorName arrVsList}`cons`، تشغل المصفوفات منطقة متّصلة من {term "memory"}[الذاكرة]، وهذا أفضل بكثير {term "cache"}[لذواكر المعالج المخبئية].
وكذلك، البحث عن قيمة في مصفوفة يستغرق وقتًا ثابتًا، بينما يستغرق البحث في قائمة مترابطة وقتًا متناسبًا مع {term "index"}[الفهرس] المطلوب الوصول إليه.

في اللغات الدالية النقية مثل Lean، لا يمكن تغيير موضع معيّن في {term "data structure"}[بنية بيانات].
بل تُنشأ نسخة فيها التعديلات المطلوبة.
لكن النسخ ليس ضروريًا دائمًا: فمترجم Lean ونظام وقت التنفيذ فيه يتضمّنان {term "optimization"}[تحسينًا] يمكن أن يسمح بتنفيذ التعديلات تغييراتٍ في الموضع خلف الكواليس حين لا يوجد إلا {term "reference"}[مرجع] وحيد إلى المصفوفة.

تُكتب المصفوفات على نحو مشابه للقوائم، لكن مع {lit}`#` في بدايتها:

```anchor northernTrees
def northernTrees : Array String :=
  #["sloe", "birch", "elm", "oak"]
```
يمكن معرفة عدد القيم في مصفوفة باستعمال {anchorName arrVsList}`Array.size`.
فمثلًا، يُقيَّم {anchorTerm northernTreesSize}`northernTrees.size` إلى {anchorTerm northernTreesSize}`4`.
ومن أجل الفهارس الأصغر من حجم المصفوفة، يمكن استعمال ترميز الفهرسة لإيجاد القيمة المقابلة، تمامًا كما مع القوائم.
أي إن {anchorTerm northernTreesTwo}`northernTrees[2]` يُقيَّم إلى {anchorTerm northernTreesTwo}`"elm"`.
وبالمثل، يتطلّب المترجم {term "proof"}[برهانًا] على أن الفهرس ضمن الحدود، ومحاولة البحث عن قيمة خارج حدود المصفوفة تؤدّي إلى خطأ في وقت الترجمة، تمامًا كما مع القوائم.
فمثلًا، يؤدّي {anchorTerm northernTreesEight}`northernTrees[8]` إلى:
```anchorError northernTreesEight
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
⊢ 8 < northernTrees.size
```

# القوائم غير الفارغة
%%%
tag := "non-empty-list-indexing"
file := "non-empty-list-indexing"
%%%

يمكن تعريف {term "datatype"}[نوع بيانات] يمثّل القوائم غير الفارغة على أنه {term "structure"}[بنية] فيها {term "field"}[حقل] لرأس القائمة وحقل لذيلها، الذي هو قائمة عادية قد تكون فارغة:

```anchor NonEmptyList
structure NonEmptyList (α : Type) : Type where
  head : α
  tail : List α
```
فمثلًا، تتألّف القائمة غير الفارغة {moduleName}`idahoSpiders` (التي تحتوي على بعض أنواع العناكب الأصلية في ولاية أيداهو الأمريكية) من {anchorTerm firstSpider}`"Banded Garden Spider"` تليها أربعة عناكب أخرى، فيكون المجموع خمسة عناكب:

```anchor idahoSpiders
def idahoSpiders : NonEmptyList String := {
  head := "Banded Garden Spider",
  tail := [
    "Long-legged Sac Spider",
    "Wolf Spider",
    "Hobo Spider",
    "Cat-faced Spider"
  ]
}
```

البحث عن القيمة عند فهرس معيّن في هذه القائمة بدالة عودية ينبغي أن يأخذ في الحسبان ثلاثة احتمالات:
 1. الفهرس هو {anchorTerm NEListGetHuh}`0`، وفي هذه الحالة ينبغي إرجاع رأس القائمة.
 2. الفهرس هو {anchorTerm NEListGetHuh}`n + 1` والذيل فارغ، وفي هذه الحالة يكون الفهرس خارج الحدود.
 3. الفهرس هو {anchorTerm NEListGetHuh}`n + 1` والذيل غير فارغ، وفي هذه الحالة يمكن استدعاء الدالة عوديًا على الذيل و{anchorTerm NEListGetHuh}`n`.

فمثلًا، يمكن كتابة دالة بحث تُرجع {moduleName}`Option` كما يأتي:

```anchor NEListGetHuh
def NonEmptyList.get? : NonEmptyList α → Nat → Option α
  | xs, 0 => some xs.head
  | {head := _, tail := []}, _ + 1 => none
  | {head := _, tail := h :: t}, n + 1 => get? {head := h, tail := t} n
```
وكل حالة في {term "pattern matching"}[مطابقة الأنماط] تقابل أحد الاحتمالات أعلاه.
والاستدعاء العودي لـ {anchorName NEListGetHuh}`get?` لا يتطلّب تأهيله بفضاء الأسماء {moduleName}`NonEmptyList` لأن جسم التعريف يقع ضمنيًا في فضاء أسماء التعريف.
وطريقة أخرى لكتابة هذه الدالة تستعمل البحث في القائمة {anchorTerm NEListGetHuhList}`xs.tail[n]?` حين يكون الفهرس أكبر من الصفر:

```anchor NEListGetHuhList
def NonEmptyList.get? : NonEmptyList α → Nat → Option α
  | xs, 0 => some xs.head
  | xs, n + 1 => xs.tail[n]?
```

إذا كانت القائمة تحتوي على عنصر واحد، فلا يكون فهرسًا صالحًا إلا {anchorTerm nats}`0`.
وإذا كانت تحتوي على عنصرين، فكلٌّ من {anchorTerm nats}`0` و{anchorTerm nats}`1` فهرس صالح.
وإذا كانت تحتوي على ثلاثة عناصر، فإن {anchorTerm nats}`0` و{anchorTerm nats}`1` و{anchorTerm nats}`2` فهارس صالحة.
وبعبارة أخرى، الفهارس الصالحة في قائمة غير فارغة هي الأعداد الطبيعية الأصغر تمامًا من طول القائمة، أي الأصغر من طول الذيل أو المساوية له.

ينبغي أن يُكتب تعريف معنى أن يكون الفهرس ضمن الحدود باستعمال {kw}`abbrev`، لأن {term "tactic"}[التكتيكات] المستعملة لإيجاد دليل على أن الفهارس مقبولة تستطيع حلّ متباينات الأعداد، لكنها لا تعرف شيئًا عن الاسم {moduleName}`NonEmptyList.inBounds`:

```anchor inBoundsNEList
abbrev NonEmptyList.inBounds (xs : NonEmptyList α) (i : Nat) : Prop :=
  i ≤ xs.tail.length
```
تُرجع هذه الدالة {term "proposition"}[قضية] قد تكون صحيحة أو خاطئة.
فمثلًا، {anchorTerm spiderBoundsChecks}`2` ضمن الحدود من أجل {moduleName}`idahoSpiders`، بينما {anchorTerm spiderBoundsChecks}`5` ليس كذلك:

```anchor spiderBoundsChecks
theorem atLeastThreeSpiders : idahoSpiders.inBounds 2 := by decide

theorem notSixSpiders : ¬idahoSpiders.inBounds 5 := by decide
```
لمؤثِّر {term "negation"}[النفي] المنطقي {term "precedence"}[أسبقية] منخفضة جدًا، مما يعني أن {anchorTerm spiderBoundsChecks}`¬idahoSpiders.inBounds 5` مكافئ لـ {anchorTerm spiderBoundsChecks'}`¬(idahoSpiders.inBounds 5)`.


يمكن استعمال هذه الحقيقة لكتابة دالة بحث تتطلّب دليلًا على أن الفهرس صالح، ومن ثَمّ لا حاجة بها إلى إرجاع {moduleName}`Option`، وذلك بتفويض العمل إلى النسخة الخاصة بالقوائم التي تفحص الدليل في وقت الترجمة:

```anchor NEListGet
def NonEmptyList.get (xs : NonEmptyList α)
    (i : Nat) (ok : xs.inBounds i) : α :=
  match i with
  | 0 => xs.head
  | n + 1 => xs.tail[n]
```
ومن الممكن طبعًا كتابة هذه الدالة بحيث تستعمل الدليل مباشرةً، بدلًا من تفويض العمل إلى دالة من {term "standard library"}[المكتبة المعيارية] تتصادف قدرتها على استعمال الدليل نفسه.
وهذا يتطلّب تقنيات للعمل مع البراهين والقضايا تُوصف لاحقًا في هذا الكتاب.


# {term "overloading"}[التحميل الزائد] {term "indexing"}[للفهرسة]
%%%
tag := "overloading-indexing"
file := "overloading-indexing"
%%%

يمكن تحميل ترميز الفهرسة لنوع مجموعة تحميلًا زائدًا بتعريف {term "instance"}[مثيل] لفئة الأنواع {anchorName GetElem}`GetElem`.
ومن أجل المرونة، لـ {anchorName GetElem}`GetElem` أربعة {term "parameter"}[معاملات]:
 * نوع المجموعة
 * نوع الفهرس
 * نوع العناصر المستخرجة من المجموعة
 * دالة تحدّد ما يُعدّ دليلًا على أن الفهرس ضمن الحدود

ونوع العنصر ودالة الدليل كلاهما معاملا خرج.
لـ {anchorName GetElem}`GetElem` {term "method"}[طريقة] واحدة، هي {anchorName GetElem}`getElem`، تأخذ قيمة مجموعة، وقيمة فهرس، ودليلًا على أن الفهرس ضمن الحدود {term "argument"}[وسائطَ]، وتُرجع عنصرًا:

```anchor GetElem
class GetElem
    (coll : Type)
    (idx : Type)
    (item : outParam Type)
    (inBounds : outParam (coll → idx → Prop)) where
  getElem : (c : coll) → (i : idx) → inBounds c i → item
```

في حالة {anchorTerm GetElemNEList}`NonEmptyList α`، هذه المعاملات هي:
 * المجموعة هي {anchorTerm GetElemNEList}`NonEmptyList α`
 * الفهارس من النوع {anchorName GetElemNEList}`Nat`
 * نوع العناصر هو {anchorName GetElemNEList}`α`
 * يكون الفهرس ضمن الحدود إذا كان أصغر من طول الذيل أو مساويًا له

في الواقع، يستطيع مثيل {anchorTerm GetElemNEList}`GetElem` تفويض العمل مباشرةً إلى {anchorTerm GetElemNEList}`NonEmptyList.get`:

```anchor GetElemNEList
instance : GetElem (NonEmptyList α) Nat α NonEmptyList.inBounds where
  getElem := NonEmptyList.get
```
وبهذا المثيل، يصبح استعمال {anchorTerm GetElemNEList}`NonEmptyList` مريحًا تمامًا كاستعمال {moduleName}`List`.
فتقييم {anchorTerm firstSpider}`idahoSpiders.head` ينتج {anchorTerm firstSpider}`"Banded Garden Spider"`، بينما يؤدّي {anchorTerm tenthSpider}`idahoSpiders[9]` إلى خطأ وقت الترجمة الآتي:
```anchorError tenthSpider
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
⊢ idahoSpiders.inBounds 9
```

ولأن نوع المجموعة ونوع الفهرس كليهما معاملا دخل لفئة الأنواع {anchorTerm ListPosElem}`GetElem`، يمكن استعمال أنواع جديدة للفهرسة في مجموعات موجودة.
فنوع الأعداد الموجبة {anchorTerm ListPosElem}`Pos` فهرس معقول تمامًا في {anchorTerm ListPosElem}`List`، مع التحفّظ بأنه لا يستطيع الإشارة إلى العنصر الأول.
ويسمح مثيل {anchorTerm ListPosElem}`GetElem` الآتي باستعمال {anchorTerm ListPosElem}`Pos` لإيجاد عنصر في قائمة بالراحة نفسها التي يُستعمل بها {moduleName}`Nat`:

```anchor ListPosElem
instance : GetElem (List α) Pos α
    (fun list n => list.length > n.toNat) where
  getElem (xs : List α) (i : Pos) ok := xs[i.toNat]
```

وقد يكون للفهرسة معنى أيضًا مع فهارس غير عددية.
فمثلًا، يمكن استعمال {moduleName}`Bool` للاختيار بين حقلَي نقطة، حيث يقابل {moduleName}`false` الحقل {anchorTerm PPointBoolGetElem}`x` ويقابل {moduleName}`true` الحقل {anchorTerm PPointBoolGetElem}`y`:

```anchor PPointBoolGetElem
instance : GetElem (PPoint α) Bool α (fun _ _ => True) where
  getElem (p : PPoint α) (i : Bool) _ :=
    if not i then p.x else p.y
```
في هذه الحالة، كلتا القيمتين المنطقيتين فهرس صالح.
ولأن كل قيمة ممكنة من {moduleName}`Bool` ضمن الحدود، فإن الدليل هو ببساطة القضية الصحيحة {moduleName}`True`.
