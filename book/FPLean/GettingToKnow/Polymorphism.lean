module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "{term \"polymorphism\"}[تعدد الأشكال]" =>
%%%
tag := "polymorphism"
file := "polymorphism"
%%%

وكما في معظم اللغات، يمكن أن تأخذ {term "type"}[الأنواع] في Lean {term "argument"}[وسائط].
فمثلًا، يصف {term "type"}[النوع] {anchorTerm fragments}`List Nat` {term "list"}[قوائم] {term "natural numbers"}[الأعداد الطبيعية]، ويصف {anchorTerm fragments}`List String` قوائم {term "string"}[السلاسل النصية]، ويصف {anchorTerm fragments}`List (List Point)` قوائم من قوائم النقاط.
وهذا يشبه كثيرًا {CSharp}`List<Nat>` أو {CSharp}`List<String>` أو {CSharp}`List<List<Point>>` في لغة مثل C# أو Java.
وكما يستعمل Lean مسافة لتمرير {term "argument"}[وسيط] إلى {term "function"}[دالة]، فإنه يستعمل مسافة لتمرير {term "argument"}[وسيط] إلى {term "type"}[نوع].

في {term "functional programming"}[البرمجة الدالية]، يشير مصطلح _{term "polymorphism"}[تعدد الأشكال]_ (polymorphism) عادةً إلى {term "datatype"}[أنواع البيانات] و{term "definition"}[التعريفات] التي تأخذ أنواعًا {term "argument"}[وسائطَ].
وهذا يختلف عن مجتمع {term "object-oriented programming"}[البرمجة كائنية التوجه]، حيث يشير المصطلح عادةً إلى {term "subclass"}[الأصناف الفرعية] التي قد {term "override"}[تتجاوز] بعض سلوك {term "superclass"}[صنفها الأب].
وفي هذا الكتاب، يشير «{term "polymorphism"}[تعدد الأشكال]» دائمًا إلى المعنى الأول للكلمة.
ويمكن استعمال هذه {term "type argument"}[الوسائط النوعية] في {term "datatype"}[نوع البيانات] أو {term "definition"}[التعريف]، مما يسمح باستعمال نوع البيانات أو التعريف نفسه مع أي {term "type"}[نوع] ينتج عن وضع أنواع أخرى مكان أسماء {term "argument"}[الوسائط].

:::paragraph
تتطلّب {term "structure"}[البنية] {anchorName Point}`Point` أن يكون كلا {term "field"}[الحقلين] {anchorName Point}`x` و {anchorName Point}`y` من النوع {anchorName Point}`Float`.
غير أنه لا شيء في النقاط يتطلّب {term "representation"}[تمثيلًا] محدّدًا لكل إحداثي.
ويمكن لنسخة {term "polymorphic type"}[متعدّدة الأشكال] من {anchorName Point}`Point`، تُسمّى {anchorName PPoint}`PPoint`، أن تأخذ {term "type"}[نوعًا] {term "argument"}[وسيطًا]، ثم تستعمل هذا {term "type"}[النوع] لكلا {term "field"}[الحقلين]:

```anchor PPoint
structure PPoint (α : Type) where
  x : α
  y : α
```

:::

وكما تُكتب {term "argument"}[وسائط] {term "definition"}[تعريف] {term "function"}[الدالة] مباشرةً بعد الاسم الذي يجري تعريفه، تُكتب {term "argument"}[وسائط] {term "structure"}[البنية] مباشرةً بعد اسم البنية.
ومن المعتاد في Lean استعمال الحروف اليونانية لتسمية {term "type argument"}[الوسائط النوعية] حين لا يوحي اسم أكثر تحديدًا بنفسه.
و {anchorTerm PPoint}`Type` {term "type"}[نوعٌ] يصف أنواعًا أخرى، لذا فإن {anchorName Nat}`Nat` و {anchorTerm fragments}`List String` و {anchorTerm fragments}`PPoint Int` كلها من {term "type"}[النوع] {anchorTerm PPoint}`Type`.

:::paragraph
وكما في {anchorName fragments}`List`، يمكن استعمال {anchorName PPoint}`PPoint` بإعطائه {term "type"}[نوعًا] محدّدًا {term "argument"}[وسيطًا] له:

```anchor natPoint
def natOrigin : PPoint Nat :=
  { x := Nat.zero, y := Nat.zero }
```

في هذا المثال، يُتوقَّع أن يكون كلا {term "field"}[الحقلين] من النوع {anchorName natPoint}`Nat`.
وكما تُستدعى {term "function"}[الدالة] بوضع {term "value"}[قيم] {term "argument"}[وسائطها] مكان {term "variable"}[متغيّرات] وسائطها، فإن إعطاء {anchorName PPoint}`PPoint` {term "type"}[النوعَ] {anchorName fragments}`Nat` {term "argument"}[وسيطًا] يعطي {term "structure"}[بنية] يكون فيها {term "field"}[الحقلان] {anchorName PPoint}`x` و {anchorName PPoint}`y` من النوع {anchorName fragments}`Nat`، لأن النوع الوسيط {anchorName fragments}`Nat` قد حلّ محلّ اسم {term "argument"}[الوسيط] {anchorName PPoint}`α`.
و{term "type"}[الأنواع] في Lean {term "expression"}[تعابير] عادية، لذا لا يتطلّب تمرير {term "argument"}[الوسائط] إلى {term "polymorphic type"}[الأنواع متعدّدة الأشكال] (مثل {anchorName PPoint}`PPoint`) أي {term "syntax"}[صياغة] خاصة.
:::

:::paragraph
ويمكن {term "definition"}[للتعريفات] أيضًا أن تأخذ أنواعًا {term "argument"}[وسائطَ]، مما يجعلها {term "polymorphic function"}[متعدّدة الأشكال].
تضع {term "function"}[الدالة] {anchorName replaceX}`replaceX` {term "value"}[قيمة] جديدة مكان {term "field"}[الحقل] {anchorName replaceX}`x` في {anchorName replaceX}`PPoint`.
ولكي تعمل {anchorName replaceX}`replaceX` مع _أي_ نقطة متعدّدة الأشكال، يجب أن تكون هي نفسها {term "polymorphic function"}[متعدّدة الأشكال].
ويتحقّق ذلك بجعل {term "argument"}[وسيطها] الأول نوعَ {term "field"}[حقول] النقطة، مع إشارة {term "argument"}[الوسائط] اللاحقة إلى اسم الوسيط الأول.

```anchor replaceX
def replaceX (α : Type) (point : PPoint α) (newX : α) : PPoint α :=
  { point with x := newX }
```

بعبارة أخرى، حين يذكر نوعا {term "argument"}[الوسيطين] {anchorName replaceX}`point` و {anchorName replaceX}`newX` الحرف {anchorName replaceX}`α`، فإنهما يشيران إلى _أيّ نوع أُعطي وسيطًا أول_.
وهذا يشبه الطريقة التي تشير بها أسماء {term "argument"}[وسائط] {term "function"}[الدالة] إلى {term "value"}[القيم] المعطاة حين تظهر في {term "function body"}[متن] {term "function"}[الدالة].
:::

:::paragraph

ويمكن رؤية ذلك بأن نطلب من Lean فحص {term "type"}[نوع] {anchorName replaceX}`replaceX`، ثم نطلب منه فحص نوع {anchorTerm replaceXNatOriginFiveT}`replaceX Nat`.

```anchorTerm replaceXT
#check (replaceX)
```

```anchorInfo replaceXT
replaceX : (α : Type) → PPoint α → α → PPoint α
```

يتضمّن {term "function type"}[نوع الدالة] هذا _اسم_ {term "argument"}[الوسيط] الأول، وتشير {term "argument"}[الوسائط] اللاحقة في {term "type"}[النوع] إلى هذا الاسم.
وكما تُوجد {term "value"}[قيمة] {term "function application"}[تطبيق الدالة] بوضع قيمة {term "argument"}[الوسيط] المعطاة مكان اسم الوسيط في {term "function body"}[متن] {term "function"}[الدالة]، يُوجد {term "type"}[نوع] {term "function application"}[تطبيق الدالة] بوضع القيمة المعطاة مكان اسم الوسيط في {term "return type"}[نوع إرجاع] الدالة.
وإعطاء {term "argument"}[الوسيط] الأول، {anchorName replaceXNatT}`Nat`، يؤدّي إلى وضع {anchorName replaceXNatT}`Nat` مكان كل ظهور لـ {anchorName replaceX}`α` في بقية {term "type"}[النوع]:

```anchorTerm replaceXNatT
#check replaceX Nat
```

```anchorInfo replaceXNatT
replaceX Nat : PPoint Nat → Nat → PPoint Nat
```

ولأن {term "argument"}[الوسائط] الباقية غير مسمّاة صراحةً، فلا يحدث أي {term "substitution"}[تعويض] آخر مع إعطاء مزيد من الوسائط:

```anchorTerm replaceXNatOriginT
#check replaceX Nat natOrigin
```

```anchorInfo replaceXNatOriginT
replaceX Nat natOrigin : Nat → PPoint Nat
```

```anchorTerm replaceXNatOriginFiveT
#check replaceX Nat natOrigin 5
```

```anchorInfo replaceXNatOriginFiveT
replaceX Nat natOrigin 5 : PPoint Nat
```

:::

:::paragraph
وكون {term "type"}[نوع] {term "expression"}[تعبير] {term "function application"}[تطبيق الدالة] كله قد تحدّد بتمرير نوع {term "argument"}[وسيطًا] لا أثر له في إمكانية {term "evaluation"}[تقييمه].

```anchorTerm replaceXNatOriginFiveV
#eval replaceX Nat natOrigin 5
```

```anchorInfo replaceXNatOriginFiveV
{ x := 5, y := 0 }
```

:::

:::paragraph
تعمل {term "polymorphic function"}[الدوال متعدّدة الأشكال] بأخذ {term "type argument"}[وسيط نوعي] مسمّى وجعل الأنواع اللاحقة تشير إلى اسم {term "argument"}[الوسيط].
لكن ليس في {term "type argument"}[الوسائط النوعية] ما يميّزها في إمكان تسميتها.
فإذا كان لدينا {term "datatype"}[نوع بيانات] يمثّل الإشارتين الموجبة والسالبة:

```anchor Sign
inductive Sign where
  | pos
  | neg
```

:::

:::paragraph
أمكن كتابة {term "function"}[دالة] {term "argument"}[وسيطها] إشارة.
فإن كان {term "argument"}[الوسيط] موجبًا، تُرجع الدالة {anchorName posOrNegThree}`Nat`، وإن كان سالبًا، تُرجع {anchorName posOrNegThree}`Int`:

```anchor posOrNegThree
def posOrNegThree (s : Sign) :
    match s with | Sign.pos => Nat | Sign.neg => Int :=
  match s with
  | Sign.pos => (3 : Nat)
  | Sign.neg => (-3 : Int)
```

ولأن {term "type"}[الأنواع] {term "first-class"}[من الدرجة الأولى] ويمكن حسابها بالقواعد العادية للغة Lean، فيمكن حسابها {term "pattern matching"}[بمطابقة الأنماط] على {term "datatype"}[نوع بيانات].
وحين يفحص Lean هذه {term "function"}[الدالة]، يستعمل كون {term "expression"}[تعبير] {kw}`match` في {term "function body"}[متن] الدالة مقابلًا لتعبير {kw}`match` في {term "type"}[النوع] ليجعل {anchorName posOrNegThree}`Nat` النوعَ المتوقَّع للحالة {anchorName Sign}`pos`، و {anchorName posOrNegThree}`Int` النوعَ المتوقَّع للحالة {anchorName Sign}`neg`.

:::

:::paragraph
تطبيق {anchorName posOrNegThree}`posOrNegThree` على {anchorName Sign}`pos` يؤدّي إلى وضع {anchorName Sign}`pos` مكان اسم {term "argument"}[الوسيط] {anchorName posOrNegThree}`s` في كلٍّ من {term "function body"}[متن] {term "function"}[الدالة] و{term "return type"}[نوع إرجاعها].
ويمكن أن يحدث {term "evaluation"}[التقييم] في {term "expression"}[التعبير] وفي {term "type"}[نوعه] معًا:

```anchorEvalSteps posOrNegThreePos
(posOrNegThree Sign.pos :
 match Sign.pos with | Sign.pos => Nat | Sign.neg => Int)
===>
((match Sign.pos with
  | Sign.pos => (3 : Nat)
  | Sign.neg => (-3 : Int)) :
 match Sign.pos with | Sign.pos => Nat | Sign.neg => Int)
===>
((3 : Nat) : Nat)
===>
3
```

:::

# {term "linked list"}[القوائم المترابطة]
%%%
tag := "linked-lists"
file := "linked-lists"
%%%

:::paragraph
تتضمّن {term "standard library"}[المكتبة المعيارية] في Lean {term "datatype"}[نوع بيانات] قياسيًا {term "linked list"}[للقوائم المترابطة]، يُسمّى {anchorName fragments}`List`، و{term "syntax"}[صياغة] خاصة تجعل استعماله أيسر.
تُكتب {term "list"}[القوائم] بين {term "square brackets"}[أقواس مربّعة].
فمثلًا، يمكن كتابة {term "list"}[قائمة] تحتوي على {term "prime number"}[الأعداد الأولية] الأصغر من 10 هكذا:

```anchor primesUnder10
def primesUnder10 : List Nat := [2, 3, 5, 7]
```

:::

:::paragraph
وخلف الكواليس، {anchorName List}`List` {term "inductive datatype"}[نوع بيانات استقرائي]، معرَّف هكذا:

```anchor List
inductive List (α : Type) where
  | nil : List α
  | cons : α → List α → List α
```

و{term "definition"}[التعريف] الفعلي في {term "standard library"}[المكتبة المعيارية] مختلف قليلًا، لأنه يستعمل ميزات لم تُعرض بعد، لكنه مشابه في جوهره.
يقول هذا {term "definition"}[التعريف] إن {anchorName List}`List` يأخذ {term "type"}[نوعًا] واحدًا {term "argument"}[وسيطًا] له، كما فعل {anchorName PPoint}`PPoint`.
وهذا {term "type"}[النوع] هو نوع {term "element"}[العناصر] المخزَّنة في {term "list"}[القائمة].
وبحسب {term "constructor"}[المُنشئات]، يمكن بناء {anchorTerm List}`List α` إما بـ {anchorName List}`nil` وإما بـ {anchorName List}`cons`.
يمثّل {term "constructor"}[المُنشئ] {anchorName List}`nil` {term "empty list"}[القوائم الفارغة]، ويُستعمل {term "constructor"}[المُنشئ] {anchorName List}`cons` للقوائم غير الفارغة.
و{term "argument"}[الوسيط] الأول لـ {anchorName List}`cons` هو {term "head (of list)"}[رأس] القائمة، والوسيط الثاني {term "tail (of list)"}[ذيلها].
و{term "list"}[القائمة] التي تحتوي على $`n` {term "element"}[عنصرًا] تحتوي على $`n` من {term "constructor"}[المُنشئات] {anchorName List}`cons`، آخرها {term "tail (of list)"}[ذيله] {anchorName List}`nil`.

:::

:::paragraph
يمكن كتابة المثال {anchorName primesUnder10}`primesUnder10` بصورة أكثر صراحة باستعمال {term "constructor"}[مُنشئات] {anchorName List}`List` مباشرةً:

```anchor explicitPrimesUnder10
def explicitPrimesUnder10 : List Nat :=
  List.cons 2 (List.cons 3 (List.cons 5 (List.cons 7 List.nil)))
```

هذان {term "definition"}[التعريفان] متكافئان تمامًا، لكن قراءة {anchorName primesUnder10}`primesUnder10` أسهل بكثير من قراءة {anchorName explicitPrimesUnder10}`explicitPrimesUnder10`.
:::

:::paragraph
يمكن تعريف {term "function"}[الدوال] التي تستهلك قيمًا من النوع {anchorName List}`List` بالطريقة نفسها تقريبًا التي تُعرَّف بها الدوال التي تستهلك قيمًا من النوع {anchorName Nat}`Nat`.
بل إن إحدى طرق التفكير في {term "linked list"}[القائمة المترابطة] أنها {anchorName Nat}`Nat` له {term "field"}[حقل] بيانات إضافي متدلٍّ من كل {term "constructor"}[مُنشئ] {anchorName Nat}`succ`.
ومن هذا المنظور، يكون حساب {term "length"}[طول] القائمة عملية وضع {anchorName Nat}`succ` مكان كل {anchorName List}`cons`، ووضع {anchorName Nat}`zero` مكان {anchorName List}`nil` الأخير.
وكما أخذت {anchorName replaceX}`replaceX` نوع {term "field"}[حقول] النقطة {term "argument"}[وسيطًا]، تأخذ {anchorName length1EvalSummary}`length` نوع {term "element"}[عناصر] القائمة.
فمثلًا، إن كانت القائمة تحتوي على {term "string"}[سلاسل نصية]، فالوسيط الأول هو {anchorName length1EvalSummary}`String`: {anchorEvalStep length1EvalSummary 0}`length String ["Sourdough", "bread"]`.
وينبغي أن يجري الحساب هكذا:

```anchorEvalSteps length1EvalSummary
length String ["Sourdough", "bread"]
===>
length String (List.cons "Sourdough" (List.cons "bread" List.nil))
===>
Nat.succ (length String (List.cons "bread" List.nil))
===>
Nat.succ (Nat.succ (length String List.nil))
===>
Nat.succ (Nat.succ Nat.zero)
===>
2
```

:::

:::paragraph

{term "definition"}[تعريف] {anchorName length1}`length` {term "polymorphic function"}[متعدّد الأشكال] (لأنه يأخذ نوع عناصر القائمة {term "argument"}[وسيطًا]) و{term "recursive function"}[عودي] (لأنه يشير إلى نفسه) معًا.
وعمومًا، تتبع {term "function"}[الدوال] شكل البيانات: {term "recursive datatype"}[أنواع البيانات العودية] تقود إلى {term "recursive function"}[دوال عودية]، وأنواع البيانات {term "polymorphic type"}[متعدّدة الأشكال] تقود إلى {term "polymorphic function"}[دوال متعدّدة الأشكال].

```anchor length1
def length (α : Type) (xs : List α) : Nat :=
  match xs with
  | List.nil => Nat.zero
  | List.cons y ys => Nat.succ (length α ys)
```

:::

تُستعمل عادةً أسماء مثل {lit}`xs` و {lit}`ys` للدلالة على {term "list"}[قوائم] من {term "value"}[قيم] مجهولة.
ويدلّ الحرف {lit}`s` في الاسم على الجمع، لذا تُنطق «إكسز» و«وايز» لا «إكس إس» و«واي إس».

:::paragraph
ولتسهيل قراءة {term "function"}[الدوال] على {term "list"}[القوائم]، يمكن استعمال {term "notation"}[ترميز] الأقواس {anchorTerm length2}`[]` {term "pattern matching"}[لمطابقة النمط] مع {anchorName List}`nil`، ويمكن استعمال {anchorTerm length2}`::` {term "infix notation"}[بالترميز الوسطي] بدلًا من {anchorName List}`cons`:

```anchor length2
def length (α : Type) (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length α ys)
```

:::

# {term "implicit argument"}[الوسائط الضمنية]
%%%
tag := "implicit-parameters"
file := "implicit-parameters"
%%%

:::paragraph
في استعمال كلٍّ من {anchorName replaceX}`replaceX` و {anchorName length1}`length` شيء من البيروقراطية، لأن {term "type argument"}[الوسيط النوعي] يتحدّد عادةً تحديدًا وحيدًا من {term "value"}[القيم] اللاحقة.
بل إن {term "compiler"}[المترجم] في معظم اللغات قادر تمامًا على تحديد {term "type argument"}[الوسائط النوعية] بنفسه، ولا يحتاج إلا أحيانًا إلى مساعدة المستخدمين.
وهذا هو الحال أيضًا في Lean.
ويمكن التصريح بأن {term "argument"}[الوسائط] _{term "implicit argument"}[ضمنية]_ (implicit) بإحاطتها {term "curly braces"}[بأقواس معقوصة] بدلًا من {term "parentheses"}[الأقواس الهلالية] عند تعريف {term "function"}[الدالة].
فمثلًا، تبدو نسخة من {anchorName replaceXImp}`replaceX` ذات {term "type argument"}[وسيط نوعي] ضمني هكذا:

```anchor replaceXImp
def replaceX {α : Type} (point : PPoint α) (newX : α) : PPoint α :=
  { point with x := newX }
```

ويمكن استعمالها مع {anchorName replaceXImpNat}`natOrigin` دون إعطاء {anchorName NatDoubleFour}`Nat` صراحةً، لأن Lean يستطيع _{term "type inference"}[استنتاج]_ قيمة {anchorName replaceXImp}`α` من {term "argument"}[الوسائط] اللاحقة:

```anchor replaceXImpNat
#eval replaceX natOrigin 5
```

```anchorInfo replaceXImpNat
{ x := 5, y := 0 }
```

:::

:::paragraph

وبالمثل، يمكن إعادة تعريف {anchorName lengthImp}`length` لتأخذ نوع {term "element"}[العناصر] ضمنيًا:

```anchor lengthImp
def length {α : Type} (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

ويمكن تطبيق {term "function"}[الدالة] {anchorName lengthImp}`length` هذه مباشرةً على {anchorName lengthImpPrimes}`primesUnder10`:

```anchor lengthImpPrimes
#eval length primesUnder10
```

```anchorInfo lengthImpPrimes
4
```

:::

:::paragraph
وفي {term "standard library"}[المكتبة المعيارية]، يسمّي Lean هذه {term "function"}[الدالة] {anchorName lengthExpNat}`List.length`، مما يعني أن {term "dot notation"}[التدوين النقطي] المستعمل للوصول إلى {term "field"}[حقول] {term "structure"}[البنى] يمكن استعماله أيضًا لإيجاد {term "length"}[طول] القائمة:

```anchor lengthDotPrimes
#eval primesUnder10.length
```

```anchorInfo lengthDotPrimes
4
```

:::

:::paragraph
وكما تتطلّب C# و Java إعطاء {term "type argument"}[الوسائط النوعية] صراحةً من حين لآخر، فإن Lean ليس قادرًا دائمًا على إيجاد {term "implicit argument"}[الوسائط الضمنية].
وفي هذه الحالات، يمكن إعطاؤها بأسمائها.
فمثلًا، يمكن تحديد نسخة من {anchorName lengthExpNat}`List.length` لا تعمل إلا مع قوائم {term "integer"}[الأعداد الصحيحة] بجعل {anchorTerm lengthExpNat}`α` مساويًا لـ {anchorName lengthExpNat}`Int`:

```anchor lengthExpNat
#check List.length (α := Int)
```

```anchorInfo lengthExpNat
List.length : List Int → Nat
```

:::

# أنواع بيانات مضمَّنة أخرى
%%%
tag := "more-built-in-types"
file := "more-built-in-types"
%%%

إلى جانب {term "list"}[القوائم]، تحتوي {term "standard library"}[المكتبة المعيارية] في Lean على عدد من {term "structure"}[البنى] و{term "inductive datatype"}[أنواع البيانات الاستقرائية] الأخرى التي يمكن استعمالها في سياقات متنوّعة.

## {lit}`Option`
%%%
tag := "Option"
file := "Option"
%%%
ليس لكل {term "list"}[قائمة] {term "element"}[عنصر] أول، فبعض القوائم فارغة.
وكثير من العمليات على {term "collection"}[المجموعات] قد تفشل في إيجاد ما تبحث عنه.
فمثلًا، قد لا تجد {term "function"}[دالةٌ] تبحث عن العنصر الأول في قائمة أيَّ عنصر كهذا.
لذا يجب أن تملك طريقة للإشارة إلى عدم وجود عنصر أول.

لدى لغات كثيرة {term "value"}[قيمة] {CSharp}`null` تمثّل غياب القيمة.
وبدلًا من تزويد الأنواع الموجودة بقيمة {CSharp}`null` خاصة، يوفّر Lean {term "datatype"}[نوع بيانات] يُسمّى {anchorName Option}`Option` يزوّد نوعًا آخر بمؤشّر على القيم المفقودة.
فمثلًا، يُمثَّل {anchorName fragments}`Int` {term "nullable type"}[القابل للقيمة الفارغة] بـ {anchorTerm nullOne}`Option Int`، وتُمثَّل قائمة {term "string"}[سلاسل نصية] قابلة للقيمة الفارغة {term "type"}[بالنوع] {anchorTerm fragments}`Option (List String)`.
وإدخال {term "type"}[نوع] جديد لتمثيل قابلية القيمة الفارغة يعني أن {term "type system"}[نظام الأنواع] يضمن عدم نسيان فحوص {CSharp}`null`، لأنه لا يمكن استعمال {anchorTerm nullOne}`Option Int` في سياق يُتوقَّع فيه {anchorName nullOne}`Int`.

:::paragraph
لـ {anchorName Option}`Option` {term "constructor"}[مُنشئان]، يُسمّيان {anchorName Option}`some` و {anchorName Option}`none`، يمثّلان على الترتيب النسختين غير الفارغة والفارغة من {term "type"}[النوع] الأساسي.
و{term "constructor"}[المُنشئ] غير الفارغ، {anchorName Option}`some`، يحتوي على {term "value"}[القيمة] الأساسية، بينما لا يأخذ {anchorName Option}`none` أي {term "argument"}[وسيط]:

```anchor Option
inductive Option (α : Type) : Type where
  | none : Option α
  | some (val : α) : Option α
```

:::

يشبه {term "type"}[النوع] {anchorName Option}`Option` كثيرًا {term "nullable type"}[الأنواع القابلة للقيمة الفارغة] في لغات مثل C# و Kotlin، لكنه ليس مطابقًا لها.
ففي هذه اللغات، إذا كان نوعٌ ما (لنقل {CSharp}`Boolean`) يشير دائمًا إلى {term "value"}[قيم] فعلية من النوع ({CSharp}`true` و {CSharp}`false`)، فإن النوع {CSharp}`Boolean?` أو {CSharp}`Nullable<Boolean>` يقبل إضافةً إلى ذلك القيمة {CSharp}`null`.
وتتبّع هذا في {term "type system"}[نظام الأنواع] مفيد جدًا: فيمكن {term "type checker"}[لفاحص الأنواع] وغيره من {term "tooling"}[أدوات اللغة] أن يساعدا المبرمجين على تذكّر فحص {CSharp}`null`، و{term "API"}[واجهات برمجة التطبيقات] التي تصف قابلية القيمة الفارغة صراحةً عبر {term "type signature"}[بصمات الأنواع] أغنى بالمعلومات من التي لا تفعل.
غير أن هذه {term "nullable type"}[الأنواع القابلة للقيمة الفارغة] تختلف عن {anchorName Option}`Option` في Lean في أمر مهم جدًا، هو أنها لا تسمح بطبقات متعدّدة من الاختيارية.
فيمكن بناء {anchorTerm nullThree}`Option (Option Int)` بـ {anchorTerm nullOne}`none` أو {anchorTerm nullTwo}`some none` أو {anchorTerm nullThree}`some (some 360)`.
أما Kotlin فتعامل {Kotlin}`T??` على أنه مكافئ لـ {Kotlin}`T?`.
ونادرًا ما يكون لهذا الفرق الدقيق أهمية في الممارسة، لكنه قد يهمّ من حين لآخر.

:::paragraph
لإيجاد {term "element"}[العنصر] الأول في {term "list"}[قائمة]، إن وُجد، استعمل {anchorName headHuh}`List.head?`.
وعلامة الاستفهام جزء من الاسم، ولا علاقة لها باستعمال علامات الاستفهام للدلالة على {term "nullable type"}[الأنواع القابلة للقيمة الفارغة] في C# أو Kotlin.
وفي {term "definition"}[تعريف] {anchorName headHuh}`List.head?`، تُستعمل {term "underscore"}[الشرطة التحتية] لتمثيل {term "tail (of list)"}[ذيل] القائمة.
وفي {term "pattern"}[الأنماط]، تطابق {term "underscore"}[الشرطات التحتية] أي شيء على الإطلاق، لكنها لا تُدخل {term "variable"}[متغيّرات] للإشارة إلى البيانات المطابَقة.
واستعمال {term "underscore"}[الشرطات التحتية] بدلًا من الأسماء طريقة لإبلاغ القرّاء بوضوح أن جزءًا من {term "input"}[المُدخَل] مُهمَل.

```anchor headHuh
def List.head? {α : Type} (xs : List α) : Option α :=
  match xs with
  | [] => none
  | y :: _ => some y
```

:::

ومن {term "naming convention"}[اصطلاحات التسمية] في Lean تعريف العمليات التي قد تفشل في مجموعات باستعمال {term "suffix"}[اللواحق]: {lit}`?` لنسخة تُرجع {anchorName Option}`Option`، و {lit}`!` لنسخة {term "crash"}[تتوقّف قسرًا] حين تُعطى {term "input"}[مُدخَلًا] غير صالح، و {lit}`D` لنسخة تُرجع {term "default value"}[قيمة افتراضية] حين كانت العملية ستفشل لولا ذلك.
واتباعًا لهذا النمط، تتطلّب {anchorName fragments}`List.head` من {term "caller"}[المستدعي] تقديم {term "evidence"}[دليل] رياضي على أن القائمة غير فارغة، وتُرجع {anchorName fragments}`List.head?` قيمة {anchorName Option}`Option`، و{term "crash"}[توقف] {anchorName fragments}`List.head!` البرنامج قسرًا حين تُمرَّر إليها {term "empty list"}[قائمة فارغة]، وتأخذ {anchorName fragments}`List.headD` {term "default value"}[قيمة افتراضية] تُرجعها إن كانت القائمة فارغة.
وعلامتا الاستفهام والتعجّب جزء من الاسم، لا {term "syntax"}[صياغة] خاصة، لأن قواعد التسمية في Lean أكثر تساهلًا منها في لغات كثيرة.

:::paragraph

ولأن {anchorName fragments}`head?` معرَّفة في {term "namespace"}[فضاء الأسماء] {lit}`List`، يمكن استعمالها بترميز الوصول:

```anchor headSome
#eval primesUnder10.head?
```

```anchorInfo headSome
some 2
```

لكن محاولة اختبارها على {term "empty list"}[القائمة الفارغة] تؤدّي إلى خطأين:

```anchor headNoneBad
#eval [].head?
```

```anchorError headNoneBad
don't know how to synthesize implicit argument `α`
  @List.nil ?m.3
context:
⊢ Type ?u.71462
```

```anchorError headNoneBad
don't know how to synthesize implicit argument `α`
  @_root_.List.head? ?m.3 []
context:
⊢ Type ?u.71462
```

:::

:::paragraph
وذلك لأن Lean لم يستطع تحديد {term "type"}[نوع] {term "expression"}[التعبير] تحديدًا كاملًا.
وعلى وجه الخصوص، لم يستطع إيجاد {term "type argument"}[الوسيط النوعي] {term "implicit argument"}[الضمني] لـ {anchorName fragments}`List.head?`، ولا الوسيط النوعي الضمني لـ {anchorName fragments}`List.nil`.
وفي {term "output"}[مُخرَجات] Lean، يمثّل {lit}`?m.XYZ` جزءًا من {term "program"}[البرنامج] تعذّر {term "type inference"}[استنتاجه].
وتُسمّى هذه الأجزاء المجهولة _{term "metavariable"}[المتغيّرات الفوقية]_ (metavariables)، وهي تظهر في بعض {term "error message"}[رسائل الخطأ].
ولكي {term "evaluation"}[يقيّم] Lean {term "expression"}[تعبيرًا]، يجب أن يستطيع إيجاد {term "type"}[نوعه]، وكان النوع غير متاح لأن {term "empty list"}[القائمة الفارغة] لا تحتوي على أي {term "element"}[عناصر] يمكن إيجاد النوع منها.
وإعطاء {term "type"}[النوع] صراحةً يتيح لـ Lean المتابعة:

```anchor headNone
#eval [].head? (α := Int)
```

```anchorInfo headNone
none
```

ويمكن أيضًا إعطاء {term "type"}[النوع] {term "type annotation"}[بالتصريح بالنوع]:

```anchor headNoneTwo
#eval ([] : List Int).head?
```

```anchorInfo headNoneTwo
none
```

وتقدّم {term "error message"}[رسائل الخطأ] مفتاحًا مفيدًا.
فكلتا الرسالتين تستعملان {term "metavariable"}[المتغيّر الفوقي] _نفسه_ لوصف {term "implicit argument"}[الوسيط الضمني] المفقود، مما يعني أن Lean قد حدّد أن القطعتين المفقودتين ستشتركان في {term "solution"}[حلّ] واحد، مع أنه لم يستطع تحديد القيمة الفعلية لهذا الحلّ.

:::

## {lit}`Prod`
%%%
tag := "prod"
file := "prod"
%%%

{term "structure"}[البنية] {anchorName Prod}`Prod`، اختصار “Product” ({term "product"}[الجداء])، طريقة عامة لضمّ {term "value"}[قيمتين] معًا.
فمثلًا، يحتوي {anchorTerm fragments}`Prod Nat String` على {anchorName fragments}`Nat` و {anchorName fragments}`String`.
بعبارة أخرى، يمكن الاستعاضة عن {anchorTerm natPoint}`PPoint Nat` بـ {anchorTerm fragments}`Prod Nat Nat`.
و {anchorName fragments}`Prod` يشبه كثيرًا {term "tuple"}[الصفوف] (tuples) في C#، والنوعين {Kotlin}`Pair` و {Kotlin}`Triple` في Kotlin، و {cpp}`tuple` في C++.
وكثير من {term "application (software)"}[التطبيقات] يخدمها أفضلَ تعريفُ {term "structure"}[بناها] الخاصة، حتى في الحالات البسيطة مثل {anchorName Point}`Point`، لأن استعمال مصطلحات {term "domain"}[المجال] يسهّل قراءة الشفرة.
وإضافةً إلى ذلك، يساعد تعريف أنواع {term "structure"}[البنى] على اكتشاف مزيد من الأخطاء بإسناد {term "type"}[أنواع] مختلفة إلى مفاهيم {term "domain"}[المجال] المختلفة، مما يمنع الخلط بينها.

من ناحية أخرى، توجد حالات لا يستحق فيها الأمر عناء تعريف {term "type"}[نوع] جديد.
وإضافةً إلى ذلك، بعض {term "library"}[المكتبات] عامة بما يكفي بحيث لا يوجد مفهوم أكثر تحديدًا من «{term "pair"}[الزوج]».
وأخيرًا، تحتوي {term "standard library"}[المكتبة المعيارية] على مجموعة متنوّعة من الدوال المساعدة التي تسهّل العمل مع نوع {term "pair"}[الأزواج] المضمَّن.

:::paragraph
تُعرَّف {term "structure"}[البنية] {anchorName Prod}`Prod` {term "type argument"}[بوسيطين نوعيين]:

```anchor Prod
structure Prod (α : Type) (β : Type) : Type where
  fst : α
  snd : β
```

:::

:::paragraph
تُستعمل {term "list"}[القوائم] كثيرًا جدًا حتى إن لها {term "syntax"}[صياغة] خاصة تجعلها أسهل قراءة.
وللسبب نفسه، لكلٍّ من {term "product type"}[نوع الجداء] و{term "constructor"}[مُنشئه] {term "syntax"}[صياغة] خاصة.
يُكتب {term "type"}[النوع] {anchorTerm ProdSugar}`Prod α β` عادةً {anchorTerm ProdSugar}`α × β`، محاكيًا {term "notation"}[الترميز] المعتاد {term "Cartesian product"}[للجداء الديكارتي] {term "set"}[للمجموعات].
وبالمثل، {term "notation"}[الترميز] الرياضي المعتاد {term "pair"}[للأزواج] متاح لـ {anchorName ProdSugar}`Prod`.
بعبارة أخرى، بدلًا من كتابة:

```anchor fivesStruct
def fives : String × Int := { fst := "five", snd := 5 }
```

تكفي كتابة:

```anchor fives
def fives : String × Int := ("five", 5)
```

:::

:::paragraph

كلا {term "notation"}[الترميزين] {term "right-associative"}[تجميعي من اليمين].
وهذا يعني أن {term "definition"}[التعريفين] الآتيين متكافئان:

```anchor sevens
def sevens : String × Int × Nat := ("VII", 7, 4 + 3)
```

```anchor sevensNested
def sevens : String × (Int × Nat) := ("VII", (7, 4 + 3))
```

بعبارة أخرى، كل {term "product"}[جداءات] أكثر من نوعين، و{term "constructor"}[المُنشئات] المقابلة لها، هي في الحقيقة جداءات متداخلة و{term "pair"}[أزواج] متداخلة خلف الكواليس.

:::


## {anchorName Sum}`Sum`
%%%
tag := "Sum"
file := "Sum"
%%%

{term "datatype"}[نوع البيانات] {anchorName Sum}`Sum` طريقة عامة للسماح بالاختيار بين {term "value"}[قيم] من نوعين مختلفين.
فمثلًا، {anchorTerm fragments}`Sum String Int` إما {anchorName fragments}`String` وإما {anchorName fragments}`Int`.
ومثل {anchorName Prod}`Prod`، ينبغي استعمال {anchorName Sum}`Sum` إما عند كتابة شفرة عامة جدًا، أو لجزء صغير جدًا من الشفرة لا يوجد له {term "type"}[نوع] معقول خاص {term "domain"}[بالمجال]، أو حين تحتوي {term "standard library"}[المكتبة المعيارية] على دوال مفيدة.
وفي معظم الحالات، يكون استعمال {term "inductive type"}[نوع استقرائي] مخصّص أسهل قراءة وصيانة.

:::paragraph
{term "value"}[قيم] النوع {anchorTerm Sumαβ}`Sum α β` إما {term "constructor"}[المُنشئ] {anchorName Sum}`inl` مطبَّقًا على قيمة من النوع {anchorName Sum}`α` وإما المُنشئ {anchorName Sum}`inr` مطبَّقًا على قيمة من النوع {anchorName Sum}`β`:

```anchor Sum
inductive Sum (α : Type) (β : Type) : Type where
  | inl : α → Sum α β
  | inr : β → Sum α β
```

هذان الاسمان اختصاران لـ “left injection” ({term "injection"}[الحقن] الأيسر) و “right injection” (الحقن الأيمن) على الترتيب.
وكما يُستعمل {term "notation"}[ترميز] {term "Cartesian product"}[الجداء الديكارتي] لـ {anchorName Prod}`Prod`، يُستعمل ترميز «زائد داخل دائرة» لـ {anchorName SumSugar}`Sum`، فـ {anchorTerm SumSugar}`α ⊕ β` طريقة أخرى لكتابة {anchorTerm SumSugar}`Sum α β`.
ولا توجد {term "syntax"}[صياغة] خاصة لـ {anchorName FakeSum}`Sum.inl` و {anchorName FakeSum}`Sum.inr`.

:::

:::paragraph
مثالًا على ذلك، إن كانت أسماء الحيوانات الأليفة إما أسماء كلاب وإما أسماء قطط، فيمكن إدخال {term "type"}[نوع] لها على أنه {term "sum"}[مجموع] {term "string"}[سلاسل نصية]:

```anchor PetName
def PetName : Type := String ⊕ String
```

وفي {term "program"}[برنامج] حقيقي، يكون من الأفضل عادةً تعريف {term "inductive datatype"}[نوع بيانات استقرائي] مخصّص لهذا الغرض بأسماء {term "constructor"}[مُنشئات] معبّرة.
هنا، يُستعمل {anchorName animals}`Sum.inl` لأسماء الكلاب، و {anchorName animals}`Sum.inr` لأسماء القطط.
ويمكن استعمال هذين {term "constructor"}[المُنشئين] لكتابة {term "list"}[قائمة] بأسماء الحيوانات:

```anchor animals
def animals : List PetName :=
  [Sum.inl "Spot", Sum.inr "Tiger", Sum.inl "Fifi",
   Sum.inl "Rex", Sum.inr "Floof"]
```

:::

:::paragraph
يمكن استعمال {term "pattern matching"}[مطابقة الأنماط] للتمييز بين {term "constructor"}[المُنشئين].
فمثلًا، تبدو {term "function"}[دالة] تعدّ الكلاب في قائمة أسماء حيوانات (أي عدد {term "constructor"}[المُنشئات] {anchorName howManyDogs}`Sum.inl`) هكذا:

```anchor howManyDogs
def howManyDogs (pets : List PetName) : Nat :=
  match pets with
  | [] => 0
  | Sum.inl _ :: morePets => howManyDogs morePets + 1
  | Sum.inr _ :: morePets => howManyDogs morePets
```

تُقيَّم {term "function call"}[استدعاءات الدوال] قبل {term "infix operator"}[المؤثِّرات الوسطية]، لذا فإن {anchorTerm howManyDogsAdd}`howManyDogs morePets + 1` هو نفسه {anchorTerm howManyDogsAdd}`(howManyDogs morePets) + 1`.
وكما هو متوقَّع، يعطي {anchor dogCount}`#eval howManyDogs animals` القيمة {anchorInfo dogCount}`3`.
:::

## {anchorName Unit}`Unit`
%%%
tag := "Unit"
file := "Unit"
%%%

:::paragraph
{anchorName Unit}`Unit` {term "type"}[نوع] له {term "constructor"}[مُنشئ] واحد فقط بلا {term "argument"}[وسائط]، يُسمّى {anchorName Unit}`unit`.
بعبارة أخرى، يصف {term "value"}[قيمة] واحدة فقط، تتألّف من ذلك {term "constructor"}[المُنشئ] مطبَّقًا على لا وسائط على الإطلاق.
يُعرَّف {anchorName Unit}`Unit` كما يأتي:

```anchor Unit
inductive Unit : Type where
  | unit : Unit
```

:::

:::paragraph
وحده، لا يكون {anchorName Unit}`Unit` مفيدًا بصفة خاصة.
لكنه في الشفرة {term "polymorphic type"}[متعدّدة الأشكال] يمكن أن يُستعمل عنصرًا نائبًا عن بيانات مفقودة.
فمثلًا، يمثّل {term "inductive datatype"}[نوع البيانات الاستقرائي] الآتي {term "arithmetic expression"}[التعابير الحسابية]:

```anchor ArithExpr
inductive ArithExpr (ann : Type) : Type where
  | int : ann → Int → ArithExpr ann
  | plus : ann → ArithExpr ann → ArithExpr ann → ArithExpr ann
  | minus : ann → ArithExpr ann → ArithExpr ann → ArithExpr ann
  | times : ann → ArithExpr ann → ArithExpr ann → ArithExpr ann
```

{term "type argument"}[الوسيط النوعي] {anchorName ArithExpr}`ann` يرمز إلى {term "annotation"}[الحواشي] (annotations)، وكل {term "constructor"}[مُنشئ] يحمل حاشية.
و{term "expression"}[التعابير] الآتية من {term "parser"}[محلّل نحوي] قد تحمل حواشي هي {term "source location"}[مواقع المصدر]، لذا فإن {term "return type"}[نوع إرجاع] {anchorTerm ArithExprEx}`ArithExpr SourcePos` يضمن أن {term "parser"}[المحلّل] وضع {anchorName ArithExprEx}`SourcePos` عند كل {term "subexpression"}[تعبير جزئي].
أما التعابير التي لا تأتي من {term "parser"}[المحلّل] فلن تكون لها {term "source location"}[مواقع مصدر]، لذا يمكن أن يكون {term "type"}[نوعها] {anchorTerm ArithExprEx}`ArithExpr Unit`.

:::

وإضافةً إلى ذلك، لأن كل {term "function"}[دوال] Lean لها {term "argument"}[وسائط]، يمكن تمثيل الدوال عديمة الوسائط في اللغات الأخرى بدوال تأخذ وسيطًا من النوع {anchorName ArithExprEx}`Unit`.
وفي موضع الإرجاع، يشبه {term "type"}[النوع] {anchorName ArithExprEx}`Unit` النوعَ {CSharp}`void` في اللغات المشتقة من C.
ففي عائلة C، تُعيد {term "function"}[الدالة] التي تُرجع {CSharp}`void` التحكّمَ إلى {term "caller"}[مستدعيها]، لكنها لا تُرجع أي {term "value"}[قيمة] ذات شأن.
وبكونه {term "value"}[قيمة] عديمة الشأن عمدًا، يتيح {anchorName ArithExprEx}`Unit` التعبير عن ذلك دون الحاجة إلى ميزة {CSharp}`void` خاصة في {term "type system"}[نظام الأنواع].
ويمكن كتابة {term "constructor"}[مُنشئ] Unit {term "parentheses"}[قوسين] فارغين: {anchorTerm unitParens}`() : Unit`.

## {lit}`Empty`
%%%
tag := "Empty"
file := "Empty"
%%%

ليس {term "datatype"}[لنوع البيانات] {anchorName fragments}`Empty` أي {term "constructor"}[مُنشئات] على الإطلاق.
لذا فهو يدلّ على {term "unreachable code"}[شفرة لا يمكن بلوغها]، لأنه لا يمكن لأي سلسلة من الاستدعاءات أن تنتهي {term "value"}[بقيمة] من النوع {anchorName fragments}`Empty`.

لا يُستعمل {anchorName fragments}`Empty` بقدر ما يُستعمل {anchorName fragments}`Unit` بكثير.
لكنه مفيد في بعض السياقات المتخصّصة.
كثير من {term "datatype"}[أنواع البيانات] {term "polymorphic type"}[متعدّدة الأشكال] لا تستعمل كل {term "type argument"}[وسائطها النوعية] في كل {term "constructor"}[مُنشئاتها].
فمثلًا، يستعمل كلٌّ من {anchorName animals}`Sum.inl` و {anchorName animals}`Sum.inr` وسيطًا واحدًا فقط من {term "type argument"}[الوسيطين النوعيين] لـ {anchorName fragments}`Sum`.
واستعمال {anchorName fragments}`Empty` {term "type argument"}[وسيطًا نوعيًا] لـ {anchorName fragments}`Sum` يمكن أن يستبعد أحد {term "constructor"}[المُنشئين] في نقطة معيّنة من {term "program"}[البرنامج].
وهذا يتيح استعمال شفرة عامة في سياقات فيها {term "restriction"}[قيود] إضافية.

## التسمية: المجاميع والجداءات والوحدات
%%%
tag := "sum-products-units"
file := "sum-products-units"
%%%

عمومًا، تُسمّى {term "type"}[الأنواع] التي توفّر عدّة {term "constructor"}[مُنشئات] _{term "sum type"}[أنواع المجموع]_ (sum types)، بينما تُسمّى الأنواع التي يأخذ مُنشئها الوحيد عدّة {term "argument"}[وسائط] {deftech}_أنواع الجداء_ (product types).
وهذان المصطلحان مرتبطان {term "sum"}[بالمجاميع] و{term "product"}[الجداءات] المستعملة في {term "arithmetic"}[الحساب] العادي.
وأسهل ما تُرى العلاقة حين تحتوي الأنواع المعنية على عدد منتهٍ من {term "value"}[القيم].
إذا كان {anchorName SumProd}`α` و {anchorName SumProd}`β` نوعين يحتويان على $`n` و $`k` قيمة مختلفة على الترتيب، فإن {anchorTerm SumProd}`α ⊕ β` يحتوي على $`n + k` قيمة مختلفة، و {anchorTerm SumProd}`α × β` يحتوي على $`n \times k` قيمة مختلفة.
فمثلًا، لـ {anchorName fragments}`Bool` قيمتان: {anchorName BoolNames}`true` و {anchorName BoolNames}`false`، ولـ {anchorName Unit}`Unit` قيمة واحدة: {anchorName BooloUnit}`Unit.unit`.
وللجداء {anchorTerm fragments}`Bool × Unit` القيمتان {anchorTerm BoolxUnit}`(true, Unit.unit)` و {anchorTerm BoolxUnit}`(false, Unit.unit)`، وللمجموع {anchorTerm fragments}`Bool ⊕ Unit` القيم الثلاث {anchorTerm BooloUnit}`Sum.inl true` و {anchorTerm BooloUnit}`Sum.inl false` و {anchorTerm BooloUnit}`Sum.inr Unit.unit`.
وبالمثل، $`2 \times 1 = 2`، و $`2 + 1 = 3`.

# رسائل قد تصادفها
%%%
tag := "polymorphism-messages"
file := "polymorphism-messages"
%%%

:::paragraph
ليست كل {term "structure"}[البنى] أو {term "inductive type"}[الأنواع الاستقرائية] القابلة للتعريف يمكن أن يكون {term "type"}[نوعها] {anchorTerm Prod}`Type`.
وعلى وجه الخصوص، إذا أخذ {term "constructor"}[مُنشئ] نوعًا اعتباطيًا {term "argument"}[وسيطًا]، فيجب أن يكون {term "inductive type"}[للنوع الاستقرائي] نوع مختلف.
وهذه الأخطاء تذكر عادةً شيئًا عن «{term "universe level"}[مستويات الكون]» (universe levels).
فمثلًا، لهذا {term "inductive type"}[النوع الاستقرائي]:

```anchor TypeInType
inductive MyType : Type where
  | ctor : (α : Type) → α → MyType
```

يعطي Lean الخطأ الآتي:

```anchorError TypeInType
Invalid universe level in constructor `MyType.ctor`: Parameter `α` has type
  Type
at universe level
  2
which is not less than or equal to the inductive type's resulting universe level
  1
```

ويشرح فصل لاحق سبب ذلك، وكيف تُعدَّل {term "definition"}[التعريفات] لتعمل.
أما الآن، فجرّب جعل {term "type"}[النوع] {term "argument"}[وسيطًا] {term "inductive type"}[للنوع الاستقرائي] كله، بدلًا من {term "constructor"}[المُنشئ].
:::

:::paragraph
وبالمثل، إذا كان {term "argument"}[وسيط] {term "constructor"}[مُنشئ] {term "function"}[دالةً] تأخذ {term "datatype"}[نوع البيانات] الذي يجري تعريفه وسيطًا، فإن {term "definition"}[التعريف] يُرفض.
فمثلًا:

```anchor Positivity
inductive MyType : Type where
  | ctor : (MyType → Int) → MyType
```

يعطي الرسالة:

```anchorError Positivity
(kernel) arg #1 of 'MyType.ctor' has a non positive occurrence of the datatypes being declared
```

ولأسباب تقنية، قد يتيح السماح {term "datatype"}[بأنواع البيانات] هذه تقويض {term "logic"}[المنطق] الداخلي لـ Lean، مما يجعله غير صالح للاستعمال {term "theorem prover"}[مُثبِتًا للمبرهنات].
:::

:::paragraph
{term "recursive function"}[الدوال العودية] التي تأخذ {term "parameter"}[معاملين] لا ينبغي أن تطابق على {term "pair"}[الزوج]، بل ينبغي أن تطابق كل {term "parameter"}[معامل] على حدة.
وإلا فإن الآلية في Lean التي تتحقّق من أن {term "recursive call"}[الاستدعاءات العودية] تُجرى على {term "value"}[قيم] أصغر لا تستطيع رؤية الصلة بين قيمة {term "input"}[المُدخَل] و{term "argument"}[الوسيط] في {term "recursive call"}[الاستدعاء العودي].
فمثلًا، تُرفض هذه {term "function"}[الدالة] التي تحدّد ما إذا كانت لقائمتين {term "length"}[الطول] نفسه:

```anchor sameLengthPair
def sameLength (xs : List α) (ys : List β) : Bool :=
  match (xs, ys) with
  | ([], []) => true
  | (x :: xs', y :: ys') => sameLength xs' ys'
  | _ => false
```

{term "error message"}[رسالة الخطأ] هي:

```anchorError sameLengthPair
fail to show termination for
  sameLength
with errors
failed to infer structural recursion:
Not considering parameter α of sameLength:
  it is unchanged in the recursive calls
Not considering parameter β of sameLength:
  it is unchanged in the recursive calls
Cannot use parameter xs:
  failed to eliminate recursive application
    sameLength xs' ys'
Cannot use parameter ys:
  failed to eliminate recursive application
    sameLength xs' ys'


Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
              xs ys
1) 1760:28-46  ?  ?
Please use `termination_by` to specify a decreasing measure.
```

ويمكن إصلاح المشكلة {term "pattern matching"}[بمطابقة الأنماط] المتداخلة:

```anchor sameLengthOk1
def sameLength (xs : List α) (ys : List β) : Bool :=
  match xs with
  | [] =>
    match ys with
    | [] => true
    | _ => false
  | x :: xs' =>
    match ys with
    | y :: ys' => sameLength xs' ys'
    | _ => false
```

و{ref "simultaneous-matching"}[المطابقة المتزامنة]، الموصوفة في القسم التالي، طريقة أخرى لحلّ المشكلة غالبًا ما تكون أكثر أناقة.
:::

:::paragraph
ونسيان {term "argument"}[وسيط] {term "inductive type"}[لنوع استقرائي] قد يعطي أيضًا رسالة محيّرة.
فمثلًا، حين لا يُمرَّر {term "argument"}[الوسيط] {anchorName MissingTypeArg}`α` إلى {anchorName MissingTypeArg}`MyType` في نوع {anchorTerm MissingTypeArg}`ctor`:

```anchor MissingTypeArg
inductive MyType (α : Type) : Type where
  | ctor : α → MyType
```

يردّ Lean بالخطأ الآتي:

```anchorError MissingTypeArg
type expected, got
  (MyType : Type → Type)
```

تقول {term "error message"}[رسالة الخطأ] إن {term "type"}[نوع] {anchorName MissingTypeArg}`MyType`، وهو {anchorTerm MissingTypeArgT}`Type → Type`، لا يصف بنفسه أنواعًا.
فـ {anchorName MissingTypeArg}`MyType` يحتاج إلى {term "argument"}[وسيط] ليصبح {term "type"}[نوعًا] حقيقيًا فعلًا.

:::

:::paragraph
وقد تظهر الرسالة نفسها حين تُحذف {term "type argument"}[الوسائط النوعية] في سياقات أخرى، كما في {term "type signature"}[بصمة نوع] {term "definition"}[تعريفٍ]:

```anchor MyTypeDef
inductive MyType (α : Type) : Type where
  | ctor : α → MyType α
```

```anchor MissingTypeArg2
def ofFive : MyType := ctor 5
```

```anchorError MissingTypeArg2
type expected, got
  (MyType : Type → Type)
```

:::

:::paragraph
قد يؤدّي {term "evaluation"}[تقييم] {term "expression"}[تعابير] تستعمل {term "polymorphic type"}[أنواعًا متعدّدة الأشكال] إلى موقف يعجز فيه Lean عن عرض {term "value"}[قيمة].
يقيّم {term "command"}[الأمر] {anchorTerm evalAxe}`#eval` {term "expression"}[التعبير] المعطى، مستعملًا {term "type"}[نوع] التعبير لتحديد كيفية عرض النتيجة.
وفي بعض الأنواع، كالدوال، تفشل هذه العملية، لكن Lean قادر تمامًا على توليد شفرة العرض تلقائيًا لمعظم الأنواع الأخرى.
فلا حاجة مثلًا إلى تزويد Lean بأي شفرة عرض خاصة لـ {anchorName WoodSplittingTool}`WoodSplittingTool`:
```anchor WoodSplittingTool
inductive WoodSplittingTool where
  | axe
  | maul
  | froe
```
```anchor evalAxe
#eval WoodSplittingTool.axe
```
```anchorInfo evalAxe
WoodSplittingTool.axe
```
غير أن {term "automation"}[للأتمتة] التي يستعملها Lean هنا حدودًا.
{anchorName allTools}`allTools` {term "list"}[قائمة] بالأدوات الثلاث كلها:
```anchor allTools
def allTools : List WoodSplittingTool := [
  WoodSplittingTool.axe,
  WoodSplittingTool.maul,
  WoodSplittingTool.froe
]
```
{term "evaluation"}[تقييمها] يؤدّي إلى خطأ:
```anchor evalAllTools
#eval allTools
```
```anchorError evalAllTools
Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  List WoodSplittingTool
```
وذلك لأن Lean يحاول استعمال شفرة من جدول مضمَّن لعرض القائمة، لكن هذه الشفرة تتطلّب أن تكون شفرة العرض لـ {anchorName WoodSplittingTool}`WoodSplittingTool` موجودة مسبقًا.
ويمكن الالتفاف على هذا الخطأ بتوجيه Lean إلى توليد شفرة العرض هذه حين يُعرَّف {term "datatype"}[نوع البيانات]، بدلًا من اللحظة الأخيرة جزءًا من {anchorTerm evalAllTools}`#eval`، بإضافة {anchorTerm Firewood}`deriving Repr` إلى {term "definition"}[تعريفه]:
```anchor Firewood
inductive Firewood where
  | birch
  | pine
  | beech
deriving Repr
```
و{term "evaluation"}[تقييم] قائمة من {anchorName Firewood}`Firewood` ينجح:
```anchor allFirewood
def allFirewood : List Firewood := [
  Firewood.birch,
  Firewood.pine,
  Firewood.beech
]
```
```anchor evalAllFirewood
#eval allFirewood
```
```anchorInfo evalAllFirewood
[Firewood.birch, Firewood.pine, Firewood.beech]
```
:::

# تمارين
%%%
tag := "polymorphism-exercises"
file := "polymorphism-exercises"
%%%

 * اكتب {term "function"}[دالة] تجد {term "element"}[العنصر] الأخير في {term "list"}[قائمة]. ينبغي أن تُرجع قيمة من النوع {anchorName fragments}`Option`.
 * اكتب {term "function"}[دالة] تجد أول {term "element"}[عنصر] في {term "list"}[قائمة] يحقّق {term "predicate"}[محمولًا] معطى. ابدأ {term "definition"}[التعريف] بـ {anchorTerm List.findFirst?Ex}`def List.findFirst? {α : Type} (xs : List α) (predicate : α → Bool) : Option α := …`.
 * اكتب {term "function"}[دالة] {anchorName Prod.switchEx}`Prod.switch` تبادل بين {term "field"}[الحقلين] في {term "pair"}[زوج]. ابدأ {term "definition"}[التعريف] بـ {anchor Prod.switchEx}`def Prod.switch {α β : Type} (pair : α × β) : β × α := …`.
 * أعد كتابة مثال {anchorName PetName}`PetName` باستعمال {term "datatype"}[نوع بيانات] مخصّص وقارنه بالنسخة التي تستعمل {anchorName Sum}`Sum`.
 * اكتب {term "function"}[دالة] {anchorName zipEx}`zip` تجمع قائمتين في قائمة {term "pair"}[أزواج]. ينبغي أن يكون {term "length"}[طول] القائمة الناتجة مساويًا لطول أقصر قائمتي {term "input"}[المُدخَل]. ابدأ {term "definition"}[التعريف] بـ {anchor zipEx}`def zip {α β : Type} (xs : List α) (ys : List β) : List (α × β) := …`.
 * اكتب {term "polymorphic function"}[دالة متعدّدة الأشكال] {anchorName takeOne}`take` تُرجع أول $`n` {term "element"}[عنصرًا] من {term "list"}[قائمة]، حيث $`n` من النوع {anchorName fragments}`Nat`. إذا احتوت القائمة على أقل من $`n` عنصرًا، فينبغي أن تكون القائمة الناتجة هي قائمة {term "input"}[المُدخَل] كلها. ينبغي أن يعطي {anchorTerm takeThree}`#eval take 3 ["bolete", "oyster"]` القيمة {anchorInfo takeThree}`["bolete", "oyster"]`، وأن يعطي {anchor takeOne}`#eval take 1 ["bolete", "oyster"]` القيمة {anchorInfo takeOne}`["bolete"]`.
 * باستعمال التشابه بين {term "type"}[الأنواع] و{term "arithmetic"}[الحساب]، اكتب {term "function"}[دالة] {term "distributivity"}[توزّع] {term "product"}[الجداءات] على {term "sum"}[المجاميع]. بعبارة أخرى، ينبغي أن يكون {term "type"}[نوعها] {anchorTerm distr}`α × (β ⊕ γ) → (α × β) ⊕ (α × γ)`.
 * باستعمال التشابه بين {term "type"}[الأنواع] و{term "arithmetic"}[الحساب]، اكتب {term "function"}[دالة] تحوّل {term "multiplication"}[الضرب] في اثنين إلى {term "sum"}[مجموع]. بعبارة أخرى، ينبغي أن يكون {term "type"}[نوعها] {anchorTerm distr}`Bool × α → α ⊕ α`.
