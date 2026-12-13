module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Conveniences"

#doc (Manual) "تسهيلات إضافية" =>
%%%
tag := "monads-conveniences"
file := "monads-conveniences"
%%%

# أنواع {term "argument"}[الوسائط] المشتركة
%%%
tag := "shared-argument-types"
file := "shared-argument-types"
%%%

عند تعريف دالة تأخذ عدة وسائط لها النوع نفسه، يمكن كتابتها كلها قبل النقطتين الرأسيتين نفسها.
فمثلًا،

```anchor equalHuhOld
def equal? [BEq α] (x : α) (y : α) : Option α :=
  if x == y then
    some x
  else
    none
```
يمكن كتابتها

```anchor equalHuhNew
def equal? [BEq α] (x y : α) : Option α :=
  if x == y then
    some x
  else
    none
```
وهذا مفيد خصوصًا حين تكون {term "type signature"}[بصمة النوع] كبيرة.

# {term "leading dot notation"}[ترميز النقطة البادئة]
%%%
tag := "leading-dot-notation"
file := "leading-dot-notation"
%%%

{term "constructor"}[مُنشئات] {term "inductive type"}[النوع الاستقرائي] موجودة في {term "namespace"}[فضاء أسماء].
وهذا يسمح لعدة أنواع استقرائية مترابطة باستعمال أسماء المُنشئات نفسها، لكنه قد يجعل البرامج مُسهَبة.
وفي السياقات التي يكون فيها النوع الاستقرائي المعنيّ معروفًا، يمكن حذف فضاء الأسماء بوضع نقطة قبل اسم المُنشئ، ويستعمل Lean النوع المتوقَّع لتحديد أسماء المُنشئات.
فمثلًا، يمكن كتابة دالة تعكس {term "binary tree"}[شجرة ثنائية] هكذا:

```anchor mirrorOld
def BinTree.mirror : BinTree α → BinTree α
  | BinTree.leaf => BinTree.leaf
  | BinTree.branch l x r => BinTree.branch (mirror r) x (mirror l)
```
وحذف فضاءات الأسماء يجعلها أقصر بكثير، على حساب جعل البرنامج أصعب قراءةً في سياقات مثل أدوات مراجعة الشفرة التي لا تتضمّن {term "compiler"}[مترجِم] Lean:

```anchor mirrorNew
def BinTree.mirror : BinTree α → BinTree α
  | .leaf => .leaf
  | .branch l x r => .branch (mirror r) x (mirror l)
```

واستعمال النوع المتوقَّع لتعبير لرفع الالتباس عن فضاء أسماء ينطبق أيضًا على أسماء غير المُنشئات.
فإذا عُرِّفت {anchorName BinTreeEmpty}`BinTree.empty` طريقةً بديلة لإنشاء قيم {anchorName BinTreeEmpty}`BinTree`، فيمكن أيضًا استعمالها مع ترميز النقطة:

```anchor BinTreeEmpty
def BinTree.empty : BinTree α := .leaf
```
```anchor emptyDot
#check (.empty : BinTree Nat)
```
```anchorInfo emptyDot
BinTree.empty : BinTree Nat
```

# {term "or-pattern"}[أنماط «أو»]
%%%
tag := "or-patterns"
file := "or-patterns"
%%%

في السياقات التي تسمح بأنماط متعددة، مثل تعابير {kw}`match`، يمكن لأنماط متعددة أن تشترك في تعابير نتيجتها.
نوع البيانات {anchorName Weekday}`Weekday` الذي يمثّل أيام الأسبوع:

```anchor Weekday
inductive Weekday where
  | monday
  | tuesday
  | wednesday
  | thursday
  | friday
  | saturday
  | sunday
deriving Repr
```

يمكن استعمال {term "pattern matching"}[مطابقة الأنماط] لفحص ما إذا كان يوم ما يوم عطلة نهاية الأسبوع:

```anchor isWeekendA
def Weekday.isWeekend (day : Weekday) : Bool :=
  match day with
  | Weekday.saturday => true
  | Weekday.sunday => true
  | _ => false
```
ويمكن تبسيط هذا من الآن باستعمال ترميز النقطة للمُنشئات:

```anchor isWeekendB
def Weekday.isWeekend (day : Weekday) : Bool :=
  match day with
  | .saturday => true
  | .sunday => true
  | _ => false
```
ولأن لنمطَي عطلة نهاية الأسبوع تعبير النتيجة نفسه ({anchorName isWeekendC}`true`)، يمكن دمجهما في نمط واحد:

```anchor isWeekendC
def Weekday.isWeekend (day : Weekday) : Bool :=
  match day with
  | .saturday | .sunday => true
  | _ => false
```
ويمكن تبسيط هذا أكثر إلى نسخة لا يُسمّى فيها الوسيط:

```anchor isWeekendD
def Weekday.isWeekend : Weekday → Bool
  | .saturday | .sunday => true
  | _ => false
```

خلف الكواليس، يُكرَّر تعبير النتيجة ببساطة في كل نمط.
وهذا يعني أن الأنماط تستطيع ربط متغيّرات، كما في هذا المثال الذي يزيل المُنشئين {anchorName SumNames}`inl` و{anchorName SumNames}`inr` من {term "sum type"}[نوع مجموع] يحتوي كلاهما فيه على النوع نفسه من القيم:

```anchor condense
def condense : α ⊕ α → α
  | .inl x | .inr x => x
```
ولأن تعبير النتيجة مكرَّر، لا يُشترط أن يكون للمتغيّرات التي تربطها الأنماط الأنواع نفسها.
ويمكن استعمال الدوال {term "overloading"}[المحمَّلة تحميلًا زائدًا] التي تعمل مع أنواع متعددة لكتابة تعبير نتيجة واحد يعمل مع أنماط تربط متغيّرات من أنواع مختلفة:

```anchor stringy
def stringy : Nat ⊕ Weekday → String
  | .inl x | .inr x => s!"It is {repr x}"
```
وعمليًا، لا يمكن الإشارة في تعبير النتيجة إلا إلى المتغيّرات المشتركة في كل الأنماط، لأن النتيجة يجب أن يكون لها معنى من أجل كل نمط.
ففي {anchorName getTheNat}`getTheNat`، لا يمكن الوصول إلا إلى {anchorName getTheNat}`n`، ومحاولات استعمال {anchorName getTheNat}`x` أو {anchorName getTheNat}`y` تؤدّي إلى أخطاء.

```anchor getTheNat
def getTheNat : (Nat × α) ⊕ (Nat × β) → Nat
  | .inl (n, x) | .inr (n, y) => n
```
ومحاولة الوصول إلى {anchorName getTheAlpha}`x` في تعريف مماثل تسبّب خطأً لأنه لا يوجد {anchorName getTheAlpha}`x` متاح في النمط الثاني:
```anchor getTheAlpha
def getTheAlpha : (Nat × α) ⊕ (Nat × α) → α
  | .inl (n, x) | .inr (n, y) => x
```
```anchorError getTheAlpha
Unknown identifier `x`
```

وكون تعبير النتيجة يُنسخ ويُلصق في جوهره في كل فرع من فروع مطابقة الأنماط قد يؤدّي إلى سلوك مفاجئ.
فمثلًا، التعريفات الآتية مقبولة لأن نسخة {anchorName SumNames}`inr` من تعبير النتيجة تشير إلى التعريف العام لـ {anchorName getTheString}`str`:

```anchor getTheString
def str := "Some string"

def getTheString : (Nat × String) ⊕ (Nat × β) → String
  | .inl (n, str) | .inr (n, y) => str
```
واستدعاء هذه الدالة على المُنشئين كليهما يكشف السلوك المُربك.
في الحالة الأولى، يلزم {term "type annotation"}[تعليق نوع] لإخبار Lean بما ينبغي أن يكون عليه النوع {anchorName getTheString}`β`:
```anchor getOne
#eval getTheString (.inl (20, "twenty") : (Nat × String) ⊕ (Nat × String))
```
```anchorInfo getOne
"twenty"
```
وفي الحالة الثانية، يُستعمل التعريف العام:
```anchor getTwo
#eval getTheString (.inr (20, "twenty"))
```
```anchorInfo getTwo
"Some string"
```

يمكن لاستعمال أنماط «أو» أن يبسّط بعض التعريفات كثيرًا ويزيد وضوحها، كما في {anchorName isWeekendD}`Weekday.isWeekend`.
ولأن هناك احتمالًا لسلوك مُربك، فمن الجيد الحذر عند استعمالها، خصوصًا حين يتعلّق الأمر بمتغيّرات من أنواع متعددة أو بمجموعات منفصلة من المتغيّرات.
