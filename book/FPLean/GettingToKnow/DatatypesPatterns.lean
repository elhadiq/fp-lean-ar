module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "{term \"datatype\"}[أنواع البيانات] و{term \"pattern\"}[الأنماط]" =>
%%%
tag := "datatypes-and-patterns"
file := "datatypes-and-patterns"
%%%

تتيح {term "structure"}[البنى] جمع عدّة قطع مستقلة من البيانات في كلٍّ متماسك يمثّله {term "type"}[نوع] جديد كليًا.
والأنواع التي تجمع مجموعة من {term "value"}[القيم]، كالبنى، تُسمّى _{term "product type"}[أنواع الجداء]_ (product types).
غير أن كثيرًا من مفاهيم {term "domain"}[المجال] لا يمكن تمثيلها تمثيلًا طبيعيًا على شكل {term "structure"}[بنى].
فمثلًا، قد يحتاج {term "application (software)"}[تطبيق] إلى تتبّع {term "permission"}[صلاحيات] المستخدمين، إذ يكون بعضهم مالكي المستندات، وقد يستطيع بعضهم تحرير المستندات، ولا يستطيع آخرون إلا قراءتها.
وللآلة الحاسبة عدد من {term "binary operator"}[المؤثِّرات الثنائية]، مثل {term "addition"}[الجمع] و{term "subtraction"}[الطرح] و{term "multiplication"}[الضرب].
ولا توفّر {term "structure"}[البنى] طريقة سهلة لترميز خيارات متعدّدة.

وبالمثل، مع أن {term "structure"}[البنية] طريقة ممتازة لتتبّع مجموعة ثابتة من {term "field"}[الحقول]، فإن كثيرًا من {term "application (software)"}[التطبيقات] تحتاج إلى بيانات قد تحتوي على عدد اعتباطي من العناصر.
ومعظم {term "data structure"}[بنى البيانات] الكلاسيكية، مثل {term "tree"}[الأشجار] و{term "list"}[القوائم]، ذات بنية عودية، إذ يكون {term "tail (of list)"}[ذيل] القائمة نفسه قائمة، أو يكون {term "branch"}[الفرعان] الأيسر والأيمن {term "binary tree"}[للشجرة الثنائية] شجرتين ثنائيتين هما أيضًا.
وفي الآلة الحاسبة المذكورة آنفًا، تكون بنية {term "expression"}[التعابير] نفسها عودية.
فقد يكون حدّا تعبير {term "addition"}[الجمع] نفسيهما تعبيرَي {term "multiplication"}[ضرب]، مثلًا.

و{term "datatype"}[أنواع البيانات] التي تسمح بالخيارات تُسمّى _{term "sum type"}[أنواع المجموع]_ (sum types)، و{term "datatype"}[أنواع البيانات] التي يمكن أن تحتوي على {term "instance"}[مثيلات] من نفسها تُسمّى _{term "recursive datatype"}[أنواع البيانات العودية]_ (recursive datatypes).
و{term "sum type"}[أنواع المجموع] العودية تُسمّى _{term "inductive datatype"}[أنواع البيانات الاستقرائية]_ (inductive datatypes)، لأنه يمكن استعمال {term "mathematical induction"}[الاستقراء الرياضي] لبرهنة عبارات عنها.
وفي البرمجة، تُستهلك {term "inductive datatype"}[أنواع البيانات الاستقرائية] {term "pattern matching"}[بمطابقة الأنماط] و{term "recursive function"}[بالدوال العودية].

:::paragraph
كثير من الأنواع المضمَّنة هي في الحقيقة {term "inductive datatype"}[أنواع بيانات استقرائية] في {term "standard library"}[المكتبة المعيارية].
فمثلًا، {anchorName Bool}`Bool` {term "inductive datatype"}[نوع بيانات استقرائي]:

```anchor Bool
inductive Bool where
  | false : Bool
  | true : Bool
```

لهذا {term "definition"}[التعريف] جزءان رئيسيان.
يعطي السطر الأول اسم {term "type"}[النوع] الجديد ({anchorName Bool}`Bool`)، بينما يصف كلٌّ من الأسطر الباقية {term "constructor"}[مُنشئًا].
وكما في {term "constructor"}[مُنشئات] {term "structure"}[البنى]، فإن {term "constructor"}[مُنشئات] {term "inductive datatype"}[أنواع البيانات الاستقرائية] مجرّد مستقبِلات خاملة لبيانات أخرى وحاويات لها، لا أماكن لإدراج شفرة {term "initialization"}[تمهيد] و{term "validation"}[تحقّق] اعتباطية.
وعلى خلاف {term "structure"}[البنى]، قد يكون {term "inductive datatype"}[لأنواع البيانات الاستقرائية] عدّة {term "constructor"}[مُنشئات].
وهنا يوجد {term "constructor"}[مُنشئان]، {anchorName Bool}`true` و {anchorName Bool}`false`، ولا يأخذ أيٌّ منهما أي {term "argument"}[وسيط].
وكما يضع {term "declaration"}[تصريح] {term "structure"}[البنية] أسماءه في {term "namespace"}[فضاء أسماء] يحمل اسم {term "type"}[النوع] المصرَّح به، يضع {term "inductive datatype"}[نوع البيانات الاستقرائي] أسماء {term "constructor"}[مُنشئاته] في {term "namespace"}[فضاء أسماء].
وفي {term "standard library"}[المكتبة المعيارية] لـ Lean، {term "re-export"}[يُعاد تصدير] {anchorName BoolNames}`true` و {anchorName BoolNames}`false` من {term "namespace"}[فضاء الأسماء] هذا حتى يمكن كتابتهما وحدهما، بدلًا من {anchorName BoolNames}`Bool.true` و {anchorName BoolNames}`Bool.false` على الترتيب.
:::

:::paragraph
ومن منظور {term "data modeling"}[نمذجة البيانات]، تُستعمل {term "inductive datatype"}[أنواع البيانات الاستقرائية] في كثير من السياقات نفسها التي قد يُستعمل فيها {term "sealed class"}[صنف مجرد مختوم] في لغات أخرى.
ففي لغات مثل C# أو Java، قد يكتب المرء {term "definition"}[تعريفًا] مشابهًا لـ {anchorName Bool}`Bool`:
```CSharp
abstract class Bool {}
class True : Bool {}
class False : Bool {}
```
غير أن تفاصيل هذين {term "representation"}[التمثيلين] مختلفة إلى حدّ بعيد. وعلى وجه الخصوص، ينشئ كل {term "class (OOP)"}[صنف] غير مجرد {term "type"}[نوعًا] جديدًا وطرقًا جديدة {term "memory allocation"}[لحجز] البيانات معًا. وفي المثال {term "object-oriented programming"}[الكائني التوجه]، كلٌّ من {CSharp}`True` و {CSharp}`False` {term "type"}[نوعٌ] أكثر تخصيصًا من {CSharp}`Bool`، بينما لا يُدخل {term "definition"}[تعريف] Lean إلا {term "type"}[النوع] الجديد {anchorName Bool}`Bool`.
:::

{term "type"}[النوع] {anchorName Nat}`Nat` {term "integer"}[للأعداد الصحيحة] غير السالبة {term "inductive datatype"}[نوع بيانات استقرائي]:

```anchor Nat
inductive Nat where
  | zero : Nat
  | succ (n : Nat) : Nat
```

هنا يمثّل {anchorName NatNames}`zero` العدد 0، بينما يمثّل {anchorName NatNames}`succ` {term "successor"}[تالي] عدد آخر ما.
و {anchorName Nat}`Nat` المذكور في {term "declaration"}[تصريح] {anchorName NatNames}`succ` هو {term "type"}[النوع] {anchorName Nat}`Nat` نفسه الذي يجري تعريفه.
و_{term "successor"}[التالي]_ (successor) يعني «أكبر بواحد»، فتالي خمسة هو ستة، وتالي 32,185 هو 32,186.
وباستعمال هذا {term "definition"}[التعريف]، يُمثَّل {anchorEvalStep four 1}`4` بالشكل {anchorEvalStep four 0}`Nat.succ (Nat.succ (Nat.succ (Nat.succ Nat.zero)))`.
وهذا {term "definition"}[التعريف] يشبه كثيرًا تعريف {anchorName even}`Bool` مع أسماء مختلفة قليلًا.
والفرق الحقيقي الوحيد أن {anchorName NatNames}`succ` يتبعه {anchorTerm Nat}`(n : Nat)`، الذي يحدّد أن {term "constructor"}[المُنشئ] {anchorName NatNames}`succ` يأخذ {term "argument"}[وسيطًا] من {term "type"}[النوع] {anchorName Nat}`Nat` اسمه {anchorName Nat}`n`.
والاسمان {anchorName NatNames}`zero` و {anchorName NatNames}`succ` موجودان في {term "namespace"}[فضاء أسماء] يحمل اسم نوعهما، لذا يجب الإشارة إليهما بـ {anchorName NatNames}`Nat.zero` و {anchorName NatNames}`Nat.succ` على الترتيب.

وقد تظهر أسماء {term "argument"}[الوسائط]، مثل {anchorName Nat}`n`، في {term "error message"}[رسائل الخطأ] في Lean وفي {term "feedback"}[التغذية الراجعة] المقدَّمة عند كتابة {term "proof"}[البراهين] الرياضية.
ولدى Lean أيضًا {term "syntax"}[صياغة] اختيارية لتمرير {term "argument"}[الوسائط] بأسمائها.
لكن اختيار اسم {term "argument"}[الوسيط] عمومًا أقل أهمية من اختيار اسم {term "field"}[حقل] {term "structure"}[البنية]، لأنه لا يشكّل جزءًا كبيرًا من {term "API"}[واجهة برمجة التطبيقات].

في C# أو Java، يمكن تعريف {CSharp}`Nat` كما يأتي:
```CSharp
abstract class Nat {}
class Zero : Nat {}
class Succ : Nat {
    public Nat n;
    public Succ(Nat pred) {
        n = pred;
    }
}
```
وكما في مثال {anchorName Bool}`Bool` أعلاه، يعرّف هذا {term "type"}[أنواعًا] أكثر مما يعرّفه مكافئه في Lean.
ويبيّن هذا المثال أيضًا أن {term "constructor"}[مُنشئات] {term "datatype"}[أنواع البيانات] في Lean أشبه بكثير {term "subclass"}[بالأصناف الفرعية] {term "abstract class"}[لصنف مجرد] منها {term "constructor"}[بالمُنشئات] في C# أو Java، لأن {term "constructor"}[المُنشئ] المعروض هنا يحتوي على شفرة {term "initialization"}[تمهيد] يجب تنفيذها.

وتشبه {term "sum type"}[أنواع المجموع] أيضًا استعمال {term "tag"}[وسم] من نوع {term "string"}[سلسلة نصية] لترميز {term "discriminated union"}[الاتحادات المتقطّعة] في TypeScript.
في TypeScript، يمكن تعريف {typescript}`Nat` كما يأتي:
```typescript
interface Zero {
    tag: "zero";
}

interface Succ {
    tag: "succ";
    predecessor: Nat;
}

type Nat = Zero | Succ;
```
وكما في C# و Java، ينتهي هذا الترميز إلى {term "type"}[أنواع] أكثر مما في Lean، لأن كلًّا من {typescript}`Zero` و {typescript}`Succ` {term "type"}[نوع] قائم بذاته.
ويبيّن أيضًا أن {term "constructor"}[مُنشئات] Lean تقابل في JavaScript أو TypeScript {term "object (OOP)"}[كائنات] تتضمّن {term "tag"}[وسمًا] يحدّد محتواها.

# {term "pattern matching"}[مطابقة الأنماط]
%%%
tag := "pattern-matching"
file := "pattern-matching"
%%%

في لغات كثيرة، تُستهلك هذه الأنواع من البيانات باستعمال {term "operator"}[مؤثِّر] instance-of أولًا للتحقّق من {term "subclass"}[الصنف الفرعي] الذي ورد، ثم بقراءة {term "value"}[قيم] {term "field"}[الحقول] المتاحة في ذلك {term "subclass"}[الصنف الفرعي].
ففحص instance-of يحدّد الشفرة التي ستُنفَّذ، فيضمن توافر البيانات التي تحتاجها هذه الشفرة، بينما توفّر {term "field"}[الحقول] نفسها البيانات.
وفي Lean، تتحقّق هاتان الغايتان معًا _{term "pattern matching"}[بمطابقة الأنماط]_ (pattern matching).

ومن أمثلة {term "function"}[الدوال] التي تستعمل {term "pattern matching"}[مطابقة الأنماط] {anchorName isZero}`isZero`، وهي {term "function"}[دالة] تُرجع {anchorName isZero}`true` حين يكون {term "argument"}[وسيطها] {anchorName isZero}`Nat.zero`، وتُرجع false في غير ذلك.

```anchor isZero
def isZero (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => false
```

يُعطى {term "expression"}[تعبير] {kw}`match` {term "argument"}[وسيطَ] {term "function"}[الدالة] {anchorName isZero}`n` {term "destructuring"}[لتفكيكه].
فإن كان {anchorName isZero}`n` قد بُني بـ {anchorName isZero}`Nat.zero`، يُؤخذ {term "branch"}[الفرع] الأول من مطابقة {term "pattern"}[النمط]، وتكون النتيجة {anchorName isZero}`true`.
وإن كان {anchorName isZero}`n` قد بُني بـ {anchorName isZero}`Nat.succ`، يُؤخذ {term "branch"}[الفرع] الثاني، وتكون النتيجة {anchorName isZero}`false`.

:::paragraph
يجري {term "evaluation"}[تقييم] {anchorEvalStep isZeroZeroSteps 0}`isZero Nat.zero` خطوةً خطوة كما يأتي:

```anchorEvalSteps  isZeroZeroSteps
isZero Nat.zero
===>
match Nat.zero with
| Nat.zero => true
| Nat.succ k => false
===>
true
```
:::

:::paragraph
ويجري {term "evaluation"}[تقييم] {anchorEvalStep isZeroFiveSteps 0}`isZero 5` بالطريقة نفسها:

```anchorEvalSteps  isZeroFiveSteps
isZero 5
===>
isZero (Nat.succ (Nat.succ (Nat.succ (Nat.succ (Nat.succ Nat.zero)))))
===>
match Nat.succ (Nat.succ (Nat.succ (Nat.succ (Nat.succ Nat.zero)))) with
| Nat.zero => true
| Nat.succ k => false
===>
false
```
:::

ليس {anchorName isZero}`k` في {term "branch"}[الفرع] الثاني من {term "pattern"}[النمط] في {anchorName isZero}`isZero` للزينة.
فهو يجعل الـ {anchorName isZero}`Nat` الذي هو {term "argument"}[وسيط] {anchorName isZero}`Nat.succ` مرئيًا، بالاسم المعطى.
ويمكن بعد ذلك استعمال هذا العدد الأصغر لحساب النتيجة النهائية {term "expression"}[للتعبير].


:::paragraph
وكما أن {term "successor"}[تالي] عدد ما $`n` أكبر من $`n` بواحد (أي $`n + 1`)، فإن {term "predecessor"}[سابق] العدد أصغر منه بواحد.
فإن كانت {anchorName pred}`pred` {term "function"}[دالة] تجد {term "predecessor"}[سابق] عدد من النوع {anchorName pred}`Nat`، فينبغي أن تعطي الأمثلة الآتية النتيجة المتوقَّعة:

```anchor  predFive
#eval pred 5
```

```anchorInfo predFive
4
```

```anchor predBig
#eval pred 839
```

```anchorInfo predBig
838
```
:::

:::paragraph
ولأن {anchorName Nat}`Nat` لا يستطيع تمثيل الأعداد السالبة، فإن {anchorName NatNames}`Nat.zero` يطرح معضلة صغيرة.
وعادةً، عند العمل مع {anchorName Nat}`Nat`، يُعاد تعريف {term "operator"}[المؤثِّرات] التي كانت ستعطي في العادة عددًا سالبًا لتعطي {anchorName NatNames}`zero` نفسه:

```anchor predZero
#eval pred 0
```
```anchorInfo predZero
0
```
:::


لإيجاد {term "predecessor"}[سابق] عدد من النوع {anchorName pred}`Nat`، تكون الخطوة الأولى التحقّق من {term "constructor"}[المُنشئ] الذي استُعمل لإنشائه.
فإن كان {anchorName pred}`Nat.zero`، فالنتيجة {anchorName pred}`Nat.zero`.
وإن كان {anchorName pred}`Nat.succ`، فيُستعمل الاسم {anchorName pred}`k` للإشارة إلى الـ {anchorName plus}`Nat` الذي تحته.
وهذا الـ {anchorName pred}`Nat` هو {term "predecessor"}[السابق] المطلوب، لذا تكون نتيجة {term "branch"}[الفرع] {anchorName pred}`Nat.succ` هي {anchorName pred}`k`.

```anchor pred
def pred (n : Nat) : Nat :=
  match n with
  | Nat.zero => Nat.zero
  | Nat.succ k => k
```

:::paragraph
تطبيق هذه {term "function"}[الدالة] على {anchorTerm predFiveSteps}`5` يعطي الخطوات الآتية:

```anchorEvalSteps  predFiveSteps
pred 5
===>
pred (Nat.succ 4)
===>
match Nat.succ 4 with
| Nat.zero => Nat.zero
| Nat.succ k => k
===>
4
```
:::

:::paragraph
يمكن استعمال {term "pattern matching"}[مطابقة الأنماط] مع {term "structure"}[البنى] كما مع {term "sum type"}[أنواع المجموع].
فمثلًا، يمكن كتابة {term "function"}[دالة] تستخرج البُعد الثالث من {anchorName depth}`Point3D` كما يأتي:

```anchor depth
def depth (p : Point3D) : Float :=
  match p with
  | { x:= h, y := w, z := d } => d
```

في هذه الحالة، كان استعمال {term "accessor function"}[دالة الوصول] {anchorName fragments}`Point3D.z` أبسط بكثير، لكن {term "pattern"}[أنماط] {term "structure"}[البنى] تكون أحيانًا أبسط طريقة لكتابة {term "function"}[دالة].
:::

# {term "recursive function"}[الدوال العودية]
%%%
tag := "recursive-functions"
file := "recursive-functions"
%%%

{term "definition"}[التعريفات] التي تشير إلى الاسم الذي يجري تعريفه تُسمّى _{term "recursive definition"}[التعريفات العودية]_ (recursive definitions).
ويُسمح {term "inductive datatype"}[لأنواع البيانات الاستقرائية] بأن تكون عودية؛ بل إن {anchorName Nat}`Nat` مثال على نوع بيانات كهذا لأن {anchorName Nat}`succ` يتطلّب {anchorName Nat}`Nat` آخر.
ويمكن {term "recursive datatype"}[لأنواع البيانات العودية] أن تمثّل بيانات كبيرة كِبَرًا اعتباطيًا، لا يحدّها إلا عوامل تقنية مثل {term "memory"}[الذاكرة] المتاحة.
وكما يستحيل كتابة {term "constructor"}[مُنشئ] لكل {term "natural numbers"}[عدد طبيعي] في تعريف {term "datatype"}[نوع البيانات]، يستحيل أيضًا كتابة حالة مطابقة {term "pattern"}[نمط] لكل احتمال.

:::paragraph
وتكمّل {term "recursive function"}[الدوالُّ العودية] {term "recursive datatype"}[أنواعَ البيانات العودية] تكميلًا حسنًا.
ومن {term "recursive function"}[الدوال العودية] البسيطة على {anchorName even}`Nat` دالة تتحقّق مما إذا كان {term "argument"}[وسيطها] {term "even number"}[زوجيًا].
في هذه الحالة، {anchorName even}`Nat.zero` زوجي.
وتُسمّى {term "branch"}[فروع] الشفرة غير العودية مثل هذا الفرع _{term "base case"}[الحالات القاعدية]_ (base cases).
و{term "successor"}[تالي] {term "odd number"}[العدد الفردي] زوجي، وتالي {term "even number"}[العدد الزوجي] فردي.
وهذا يعني أن العدد المبني بـ {anchorName even}`Nat.succ` زوجي إذا وفقط إذا كان {term "argument"}[وسيطه] غير زوجي.

```anchor even
def even (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => not (even k)
```

:::


وهذا النمط من التفكير معتاد في كتابة {term "recursive function"}[الدوال العودية] على {anchorName even}`Nat`.
أولًا، حدِّد ما يجب فعله مع {anchorName even}`Nat.zero`.
ثم حدِّد كيف تحوّل نتيجةً لعدد {anchorName even}`Nat` اعتباطي إلى نتيجة {term "successor"}[لتاليه]، وطبِّق هذا التحويل على نتيجة {term "recursive call"}[الاستدعاء العودي].
ويُسمّى هذا النمط _{term "structural recursion"}[العودية البنيوية]_ (structural recursion).

:::paragraph
وعلى خلاف لغات كثيرة، يضمن Lean افتراضيًا أن كل {term "recursive function"}[دالة عودية] ستصل في النهاية إلى {term "base case"}[حالة قاعدية].
ومن منظور البرمجة، يمنع هذا {term "infinite loop"}[الحلقات اللانهائية] العرضية.
لكن هذه الميزة مهمة خصوصًا عند {term "proof"}[برهنة] {term "theorem"}[المبرهنات]، إذ تسبّب {term "infinite loop"}[الحلقات اللانهائية] صعوبات كبيرة.
ومن نتائج ذلك أن Lean لن يقبل نسخة من {anchorName even}`even` تحاول استدعاء نفسها عوديًا على العدد الأصلي:

```anchor evenLoops
def evenLoops (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => not (evenLoops n)
```
والجزء المهم من {term "error message"}[رسالة الخطأ] أن Lean لم يستطع التحقّق من أن {term "recursive function"}[الدالة العودية] تصل دائمًا إلى {term "base case"}[حالة قاعدية] (لأنها لا تصل).

```anchorError evenLoops
fail to show termination for
  evenLoops
with errors
failed to infer structural recursion:
Not considering parameter n of evenLoops:
  it is unchanged in the recursive calls
no parameters suitable for structural recursion

well-founded recursion cannot be used, `evenLoops` does not take any (non-fixed) arguments
```

:::

:::paragraph
ومع أن {term "addition"}[الجمع] يأخذ {term "argument"}[وسيطين]، فلا يلزم فحص إلا أحدهما.
لجمع الصفر إلى عدد $`n`، يكفي إرجاع $`n`.
ولجمع {term "successor"}[تالي] $`k` إلى $`n`، خذ تالي نتيجة جمع $`k` إلى $`n`.

```anchor plus
def plus (n : Nat) (k : Nat) : Nat :=
  match k with
  | Nat.zero => n
  | Nat.succ k' => Nat.succ (plus n k')
```

:::

:::paragraph
في تعريف {anchorName plus}`plus`، اختير الاسم {anchorName plus}`k'` للدلالة على أنه مرتبط {term "argument"}[بالوسيط] {anchorName plus}`k` لكنه ليس مطابقًا له.
فمثلًا، تتبّع {term "evaluation"}[تقييم] {anchorEvalStep plusThreeTwo 0}`plus 3 2` يعطي الخطوات الآتية:

```anchorEvalSteps  plusThreeTwo
plus 3 2
===>
plus 3 (Nat.succ (Nat.succ Nat.zero))
===>
match Nat.succ (Nat.succ Nat.zero) with
| Nat.zero => 3
| Nat.succ k' => Nat.succ (plus 3 k')
===>
Nat.succ (plus 3 (Nat.succ Nat.zero))
===>
Nat.succ (match Nat.succ Nat.zero with
| Nat.zero => 3
| Nat.succ k' => Nat.succ (plus 3 k'))
===>
Nat.succ (Nat.succ (plus 3 Nat.zero))
===>
Nat.succ (Nat.succ (match Nat.zero with
| Nat.zero => 3
| Nat.succ k' => Nat.succ (plus 3 k')))
===>
Nat.succ (Nat.succ 3)
===>
5
```
:::

:::paragraph
إحدى طرق التفكير في {term "addition"}[الجمع] أن $`n + k` يطبّق {anchorName times}`Nat.succ` على $`n` عدد $`k` من المرات.
وبالمثل، يجمع {term "multiplication"}[الضرب] $`n × k` العدد $`n` إلى نفسه $`k` مرة، ويأخذ {term "subtraction"}[الطرح] $`n - k` {term "predecessor"}[سابق] $`n` عدد $`k` من المرات.

```anchor times
def times (n : Nat) (k : Nat) : Nat :=
  match k with
  | Nat.zero => Nat.zero
  | Nat.succ k' => plus n (times n k')
```

```anchor minus
def minus (n : Nat) (k : Nat) : Nat :=
  match k with
  | Nat.zero => n
  | Nat.succ k' => pred (minus n k')
```

:::

:::paragraph
ليست كل {term "function"}[دالة] سهلة الكتابة {term "structural recursion"}[بالعودية البنيوية].
وفهم {term "addition"}[الجمع] على أنه تطبيق متكرّر لـ {anchorName plus}`Nat.succ`، و{term "multiplication"}[الضرب] على أنه جمع متكرّر، و{term "subtraction"}[الطرح] على أنه أخذ {term "predecessor"}[السابق] تكرارًا، يوحي {term "implementation"}[بتنفيذ] {term "division"}[القسمة] على أنها طرح متكرّر.
في هذه الحالة، إن كان {term "numerator"}[البسط] أصغر من {term "divisor"}[المقسوم عليه]، فالنتيجة صفر.
وإلا، فالنتيجة هي {term "successor"}[تالي] ناتج قسمة (البسط ناقص المقسوم عليه) على المقسوم عليه.

```anchor div
def div (n : Nat) (k : Nat) : Nat :=
  if n < k then
    0
  else Nat.succ (div (n - k) k)
```
:::

:::paragraph
ما دام {term "argument"}[الوسيط] الثاني ليس {anchorTerm div}`0`، فإن هذا {term "program"}[البرنامج] ينتهي، لأنه يتقدّم دائمًا نحو {term "base case"}[الحالة القاعدية].
لكنه ليس عوديًا بنيويًا، لأنه لا يتبع نمط إيجاد نتيجة للصفر وتحويل نتيجة لعدد {anchorName div}`Nat` أصغر إلى نتيجة لتاليه.
وعلى وجه الخصوص، يُطبَّق {term "recursive call"}[الاستدعاء العودي] {term "function"}[للدالة] على نتيجة {term "function call"}[استدعاء دالة] آخر، لا على {term "argument"}[وسيط] {term "constructor"}[مُنشئ] في {term "input"}[المُدخَل].
لذلك يرفضه Lean بالرسالة الآتية:

```anchorError div
fail to show termination for
  div
with errors
failed to infer structural recursion:
Not considering parameter k of div:
  it is unchanged in the recursive calls
Cannot use parameter n:
  failed to eliminate recursive application
    div (n - k) k


failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
k n : Nat
h✝ : ¬n < k
⊢ n - k < n
```

تعني هذه الرسالة أن {anchorName div}`div` يتطلّب {term "proof"}[برهانًا] يدويًا على {term "termination"}[الإنهاء].
ويُتناول هذا الموضوع في {ref "division-as-iterated-subtraction"}[الفصل الأخير].
:::
