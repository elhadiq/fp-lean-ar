module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"


#doc (Manual) "تسهيلات إضافية" =>
%%%
tag := "getting-to-know-conveniences"
file := "getting-to-know-conveniences"
%%%

يتضمّن Lean عددًا من الميزات المريحة التي تجعل {term "program"}[البرامج] أوجز بكثير.

# {term "auto-bound implicit"}[المعاملات الضمنية التلقائية]
%%%
tag := "automatic-implicit-parameters"
file := "automatic-implicit-parameters"
%%%

:::paragraph
عند كتابة {term "polymorphic function"}[دوال متعدّدة الأشكال] في Lean، لا يلزم عادةً سرد كل {term "parameter"}[المعاملات] {term "implicit argument"}[الضمنية].
بل يكفي ذكرها.
فإذا استطاع Lean تحديد {term "type"}[نوعها]، فإنها تُدرَج تلقائيًا {term "auto-bound implicit"}[معاملاتٍ ضمنية].
بعبارة أخرى، فإن {term "definition"}[التعريف] السابق لـ {anchorName lengthImp}`length`:

```anchor lengthImp
def length {α : Type} (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

يمكن كتابته دون {anchorTerm lengthImp}`{α : Type}`:

```anchor lengthImpAuto
def length (xs : List α) : Nat :=
  match xs with
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

وهذا قد يبسّط كثيرًا {term "definition"}[التعريفات] شديدة {term "polymorphism"}[تعدد الأشكال] التي تأخذ {term "parameter"}[معاملات] ضمنية كثيرة.

:::

# التعريفات {term "pattern matching"}[بمطابقة الأنماط]
%%%
tag := "pattern-matching-definitions"
file := "pattern-matching-definitions"
%%%

عند تعريف {term "function"}[الدوال] بـ {kw}`def`، من الشائع جدًا تسمية {term "argument"}[وسيط] ثم استعماله مباشرةً في {term "pattern matching"}[مطابقة الأنماط].
فمثلًا، في {anchorName lengthImpAuto}`length`، لا يُستعمل {term "argument"}[الوسيط] {anchorName lengthImpAuto}`xs` إلا في {kw}`match`.
وفي هذه المواقف، يمكن كتابة حالات {term "expression"}[تعبير] {kw}`match` مباشرةً، دون تسمية الوسيط أصلًا.

:::paragraph
الخطوة الأولى نقل أنواع {term "argument"}[الوسائط] إلى يمين {term "colon"}[النقطتين]، فيصبح {term "return type"}[نوع الإرجاع] {term "function type"}[نوع دالة].
فمثلًا، نوع {anchorName lengthMatchDef}`length` هو {anchorTerm lengthMatchDef}`List α → Nat`.
ثم ضع كل حالة من حالات مطابقة {term "pattern"}[النمط] مكان {lit}`:=`:

```anchor lengthMatchDef
def length : List α → Nat
  | [] => 0
  | y :: ys => Nat.succ (length ys)
```

ويمكن استعمال هذه {term "syntax"}[الصياغة] أيضًا لتعريف {term "function"}[دوال] تأخذ أكثر من {term "argument"}[وسيط].
وفي هذه الحالة، تُفصل {term "pattern"}[أنماطها] بفواصل.
فمثلًا، تأخذ {anchorName drop}`drop` عددًا $`n` و{term "list"}[قائمة]، وتُرجع القائمة بعد حذف أول $`n` {term "element"}[عنصرًا] منها.

```anchor drop
def drop : Nat → List α → List α
  | Nat.zero, xs => xs
  | _, [] => []
  | Nat.succ n, x :: xs => drop n xs
```

:::

:::paragraph

ويمكن أيضًا استعمال {term "argument"}[الوسائط] المسمّاة و{term "pattern"}[الأنماط] في {term "definition"}[التعريف] نفسه.
فمثلًا، يمكن كتابة {term "function"}[دالة] تأخذ {term "default value"}[قيمة افتراضية] وقيمة اختيارية، وتُرجع القيمة الافتراضية حين تكون القيمة الاختيارية {anchorName fromOption}`none`، هكذا:

```anchor fromOption
def fromOption (default : α) : Option α → α
  | none => default
  | some x => x
```

تُسمّى هذه {term "function"}[الدالة] {anchorTerm fragments}`Option.getD` في {term "standard library"}[المكتبة المعيارية]، ويمكن استدعاؤها {term "dot notation"}[بالتدوين النقطي]:

```anchor getD
#eval (some "salmonberry").getD ""
```


```anchorInfo getD
"salmonberry"
```


```anchor getDNone
#eval none.getD ""
```


```anchorInfo getDNone
""
```

:::

# {term "local definition"}[التعريفات المحلية]
%%%
tag := "local-definitions"
file := "local-definitions"
%%%

كثيرًا ما يكون من المفيد تسمية الخطوات الوسيطة في حساب ما.
ففي حالات كثيرة، تمثّل {term "value"}[القيم] الوسيطة مفاهيم مفيدة بحدّ ذاتها، وتسميتها صراحةً قد تسهّل قراءة {term "program"}[البرنامج].
وفي حالات أخرى، تُستعمل القيمة الوسيطة أكثر من مرة.
وكما في معظم اللغات الأخرى، تؤدّي كتابة الشفرة نفسها مرتين في Lean إلى حسابها مرتين، بينما يؤدّي حفظ النتيجة في {term "variable"}[متغيّر] إلى حفظ نتيجة الحساب وإعادة استعمالها.

:::paragraph

فمثلًا، {anchorName unzipBad}`unzip` {term "function"}[دالة] تحوّل {term "list"}[قائمة] من {term "pair"}[الأزواج] إلى زوج من القوائم.
فحين تكون قائمة الأزواج فارغة، تكون نتيجة {anchorName unzipBad}`unzip` زوجًا من {term "empty list"}[القوائم الفارغة].
وحين يكون في {term "head (of list)"}[رأس] قائمة الأزواج زوج، يُضاف {term "field"}[حقلا] هذا الزوج إلى نتيجة تفكيك بقية القائمة.
وهذا {term "definition"}[التعريف] لـ {anchorName unzipBad}`unzip` يتبع هذا الوصف حرفيًا:

```anchor unzipBad
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    (x :: (unzip xys).fst, y :: (unzip xys).snd)
```

لكن للأسف، ثمة مشكلة: هذه الشفرة أبطأ مما ينبغي.
فكل {term "element"}[عنصر] في قائمة الأزواج يؤدّي إلى {term "recursive call"}[استدعاءين عوديين]، مما يجعل هذه الدالة تستغرق {term "exponential time"}[زمنًا أسّيًا].
غير أن للاستدعاءين العوديين النتيجة نفسها، فلا داعي لإجراء الاستدعاء العودي مرتين.
:::

:::paragraph
في Lean، يمكن تسمية نتيجة {term "recursive call"}[الاستدعاء العودي]، ومن ثَمّ حفظها، باستعمال {kw}`let`.
و{term "local definition"}[التعريفات المحلية] بـ {kw}`let` تشبه {term "top-level"}[تعريفات المستوى الأعلى] بـ {kw}`def`: فهي تأخذ اسمًا يُعرَّف محليًا، و{term "argument"}[وسائط] إن لزم، و{term "type signature"}[بصمة نوع]، ثم متنًا يلي {lit}`:=`.
وبعد التعريف المحلي، يجب أن يكون {term "expression"}[التعبير] الذي يتاح فيه التعريف المحلي (ويُسمّى _متن_ تعبير {kw}`let`) على سطر جديد، يبدأ عند {term "column"}[عمود] في الملف أصغر من عمود {term "keyword"}[الكلمة المفتاحية] {kw}`let` أو مساوٍ له.
ويبدو التعريف المحلي بـ {kw}`let` في {anchorName unzip}`unzip` هكذا:

```anchor unzip
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped : List α × List β := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

ولاستعمال {kw}`let` على سطر واحد، افصل التعريف المحلي عن المتن {term "semicolon"}[بفاصلة منقوطة].
:::

:::paragraph
ويمكن {term "local definition"}[للتعريفات المحلية] بـ {kw}`let` أيضًا استعمال {term "pattern matching"}[مطابقة الأنماط] حين يكفي نمط واحد لمطابقة كل حالات {term "datatype"}[نوع البيانات].
ففي حالة {anchorName unzip}`unzip`، نتيجة {term "recursive call"}[الاستدعاء العودي] {term "pair"}[زوج].
ولأن للأزواج {term "constructor"}[مُنشئًا] واحدًا فقط، يمكن وضع نمط زوج مكان الاسم {anchorName unzip}`unzipped`:

```anchor unzipPat
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    let (xs, ys) : List α × List β := unzip xys
    (x :: xs, y :: ys)
```

والاستعمال الحصيف للأنماط مع {kw}`let` قد يسهّل قراءة الشفرة، مقارنةً بكتابة استدعاءات {term "accessor function"}[دوال الوصول] يدويًا.
:::

:::paragraph
أكبر فرق بين {kw}`let` و {kw}`def` أن تعريفات {kw}`let` العودية يجب الإشارة إليها صراحةً بكتابة {kw}`let rec`.
فمثلًا، إحدى طرق {term "reverse"}[عكس] قائمة تستعين {term "helper function"}[بدالة مساعدة] عودية، كما في هذا التعريف:

```anchor reverse
def reverse (xs : List α) : List α :=
  let rec helper : List α → List α → List α
    | [], soFar => soFar
    | y :: ys, soFar => helper ys (y :: soFar)
  helper xs []
```

تمرّ {term "helper function"}[الدالة المساعدة] على قائمة {term "input"}[المُدخَل]، فتنقل عنصرًا واحدًا في كل مرة إلى {anchorName reverse}`soFar`.
وحين تبلغ نهاية قائمة المُدخَل، تحتوي {anchorName reverse}`soFar` على نسخة معكوسة من المُدخَل.
:::

# {term "type inference"}[استنتاج الأنواع]
%%%
tag := "type-inference"
file := "type-inference"
%%%

:::paragraph
في مواقف كثيرة، يستطيع Lean تحديد {term "type"}[نوع] {term "expression"}[التعبير] تلقائيًا.
وفي هذه الحالات، يمكن حذف الأنواع الصريحة من كلٍّ من {term "top-level"}[تعريفات المستوى الأعلى] (بـ {kw}`def`) و{term "local definition"}[التعريفات المحلية] (بـ {kw}`let`).
فمثلًا، لا يحتاج {term "recursive call"}[الاستدعاء العودي] لـ {anchorName unzipNT}`unzip` إلى {term "type annotation"}[تصريح بالنوع]:

```anchor unzipNT
def unzip : List (α × β) → List α × List β
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

:::

وقاعدةً عامة، ينجح عادةً حذف أنواع {term "literal"}[القيم الحرفية] (مثل السلاسل النصية والأعداد)، مع أن Lean قد يختار للأعداد الحرفية نوعًا أكثر تحديدًا من النوع المقصود.
ويستطيع Lean عادةً تحديد نوع {term "function application"}[تطبيق الدالة]، لأنه يعرف مسبقًا أنواع {term "argument"}[الوسائط] و{term "return type"}[نوع الإرجاع].
وكثيرًا ما ينجح حذف أنواع الإرجاع في تعريفات الدوال، لكن {term "parameter"}[معاملات] الدوال تتطلّب عادةً {term "type annotation"}[تصريحات بالنوع].
أما {term "definition"}[التعريفات] التي ليست دوالًا، مثل {anchorName unzipNT}`unzipped` في المثال، فلا تحتاج إلى تصريحات بالنوع إن لم تكن متونها تحتاج إليها، ومتن هذا التعريف {term "function application"}[تطبيق دالة].

:::paragraph
ويمكن حذف {term "return type"}[نوع الإرجاع] لـ {anchorName unzipNRT}`unzip` عند استعمال {term "expression"}[تعبير] {kw}`match` صريح:

```anchor unzipNRT
def unzip (pairs : List (α × β)) :=
  match pairs with
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

:::

:::paragraph

عمومًا، من الأفضل الميل إلى كثرة {term "type annotation"}[التصريحات بالنوع] لا إلى قلّتها.
فأولًا، تنقل الأنواع الصريحة إلى القرّاء الافتراضات التي تقوم عليها الشفرة.
وحتى إن استطاع Lean تحديد النوع بنفسه، فقد تظلّ قراءة الشفرة أسهل دون الحاجة إلى سؤال Lean مرارًا عن معلومات الأنواع.
وثانيًا، تساعد الأنواع الصريحة على تحديد موضع الأخطاء.
فكلما كان {term "program"}[البرنامج] أكثر صراحة في أنواعه، أمكن أن تكون {term "error message"}[رسائل الخطأ] أغنى بالمعلومات.
وهذا مهم خصوصًا في لغة مثل Lean ذات {term "type system"}[نظام أنواع] شديد التعبير.
وثالثًا، تسهّل الأنواع الصريحة كتابة البرنامج أصلًا.
فالنوع {term "specification"}[مواصفة]، و{term "feedback"}[التغذية الراجعة] من {term "compiler"}[المترجم] قد تكون أداة مفيدة في كتابة برنامج يستوفي المواصفة.
وأخيرًا، {term "type inference"}[استنتاج الأنواع] في Lean نظام يبذل أقصى جهده دون ضمان.
ولأن {term "type system"}[نظام الأنواع] في Lean شديد التعبير، فلا يوجد نوع «أفضل» أو أعمّ يمكن إيجاده لكل التعابير.
وهذا يعني أنك حتى إن حصلت على نوع، فلا ضمان أنه النوع _الصحيح_ لاستعمال معيّن.
فمثلًا، يمكن أن يكون {anchorTerm fourteenNat}`14` من النوع {anchorName length1}`Nat` أو من النوع {anchorName fourteenInt}`Int`:

```anchor fourteenNat
#check 14
```


```anchorInfo fourteenNat
14 : Nat
```


```anchor fourteenInt
#check (14 : Int)
```

```anchorInfo fourteenInt
14 : Int
```

:::

:::paragraph
وقد يؤدّي غياب {term "type annotation"}[التصريحات بالنوع] إلى {term "error message"}[رسائل خطأ] محيّرة.
فحذف كل الأنواع من {term "definition"}[تعريف] {anchorName unzipNoTypesAtAll}`unzip`:

```anchor unzipNoTypesAtAll
def unzip pairs :=
  match pairs with
  | [] => ([], [])
  | (x, y) :: xys =>
    let unzipped := unzip xys
    (x :: unzipped.fst, y :: unzipped.snd)
```

يؤدّي إلى رسالة عن {term "expression"}[تعبير] {kw}`match`:

```anchorError unzipNoTypesAtAll
Invalid match expression: This pattern contains metavariables:
  []
```

وذلك لأن {kw}`match` يحتاج إلى معرفة {term "type"}[نوع] {term "value"}[القيمة] التي يجري فحصها، لكن هذا النوع لم يكن متاحًا.
و«{term "metavariable"}[المتغيّر الفوقي]» جزء مجهول من البرنامج، يُكتب {lit}`?m.XYZ` في رسائل الخطأ، وقد شُرحت المتغيّرات الفوقية في {ref "polymorphism"}[القسم الخاص بتعدد الأشكال].
وفي هذا البرنامج، {term "type annotation"}[التصريح بالنوع] على {term "argument"}[الوسيط] ضروري.
:::

:::paragraph
بل إن بعض البرامج البسيطة جدًا تتطلّب {term "type annotation"}[تصريحات بالنوع].
فمثلًا، {term "identity function"}[الدالة المطابقة] تُرجع ببساطة أيَّ {term "argument"}[وسيط] يُمرَّر إليها.
ومع التصريح بالوسيط وبالنوع، تبدو هكذا:

```anchor idA
def id (x : α) : α := x
```

ويستطيع Lean تحديد {term "return type"}[نوع الإرجاع] بنفسه:

```anchor idB
def id (x : α) := x
```

لكن حذف نوع الوسيط يؤدّي إلى خطأ:

```anchor identNoTypes
def id x := x
```


```anchorError identNoTypes
Failed to infer type of binder `x`
```
:::

عمومًا، الرسائل التي تقول شيئًا مثل «failed to infer» أو التي تذكر {term "metavariable"}[المتغيّرات الفوقية] كثيرًا ما تكون علامة على الحاجة إلى مزيد من {term "type annotation"}[التصريحات بالنوع].
وخصوصًا في أثناء تعلّم Lean، من المفيد إعطاء معظم الأنواع صراحةً.

# المطابقة المتزامنة
%%%
tag := "simultaneous-matching"
file := "simultaneous-matching"
%%%

:::paragraph

يمكن لتعابير {term "pattern matching"}[مطابقة الأنماط]، كما في التعريفات بمطابقة الأنماط، أن تطابق عدّة {term "value"}[قيم] دفعةً واحدة.
فتُكتب التعابير المراد فحصها و{term "pattern"}[الأنماط] التي تُطابَق بها مفصولةً بفواصل، على نحو مشابه {term "syntax"}[للصياغة] المستعملة في التعريفات.
وهذه نسخة من {anchorName dropMatch}`drop` تستعمل المطابقة المتزامنة:

```anchor dropMatch
def drop (n : Nat) (xs : List α) : List α :=
  match n, xs with
  | Nat.zero, ys => ys
  | _, [] => []
  | Nat.succ n , y :: ys => drop n ys
```

:::

:::paragraph

تشبه المطابقة المتزامنة المطابقةَ على {term "pair"}[زوج]، لكن بينهما فرقًا مهمًا.
فـ Lean يتتبّع الصلة بين {term "expression"}[التعبير] المطابَق و{term "pattern"}[الأنماط]، وتُستعمل هذه المعلومات لأغراض منها التحقّق من {term "termination"}[الإنهاء] ونشر معلومات الأنواع الساكنة.
ونتيجةً لذلك، يرفض {term "termination checker"}[مدقّق الإنهاء] نسخة {anchorName sameLengthPair}`sameLength` التي تطابق على زوج، لأن الصلة بين {anchorName sameLengthPair}`xs` و {anchorTerm sameLengthPair}`x :: xs'` يحجبها الزوج الوسيط:

```anchor sameLengthPair
def sameLength (xs : List α) (ys : List β) : Bool :=
  match (xs, ys) with
  | ([], []) => true
  | (x :: xs', y :: ys') => sameLength xs' ys'
  | _ => false
```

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
1) 1748:28-46  ?  ?
Please use `termination_by` to specify a decreasing measure.
```

أما المطابقة المتزامنة على القائمتين كلتيهما فمقبولة:

```anchor sameLengthOk2
def sameLength (xs : List α) (ys : List β) : Bool :=
  match xs, ys with
  | [], [] => true
  | x :: xs', y :: ys' => sameLength xs' ys'
  | _, _ => false
```

:::

# أنماط {term "natural numbers"}[الأعداد الطبيعية]
%%%
tag := "natural-number-patterns"
file := "natural-number-patterns"
%%%

:::paragraph

في القسم الخاص {ref "datatypes-and-patterns"}[بأنواع البيانات والأنماط]، عُرِّفت {anchorName even}`even` هكذا:

```anchor even
def even (n : Nat) : Bool :=
  match n with
  | Nat.zero => true
  | Nat.succ k => not (even k)
```

وكما توجد {term "syntax"}[صياغة] خاصة تجعل أنماط القوائم أسهل قراءة من استعمال {anchorName length1}`List.cons` و {anchorName length1}`List.nil` مباشرةً، يمكن مطابقة {term "natural numbers"}[الأعداد الطبيعية] باستعمال الأعداد {term "literal"}[الحرفية] و {anchorTerm evenFancy}`+`.
فمثلًا، يمكن أيضًا تعريف {anchorName evenFancy}`even` هكذا:

```anchor evenFancy
def even : Nat → Bool
  | 0 => true
  | n + 1 => not (even n)
```

وفي هذا {term "notation"}[الترميز]، تؤدّي {term "argument"}[وسائط] {term "pattern"}[النمط] {anchorTerm evenFancy}`+` أدوارًا مختلفة.
فخلف الكواليس، يصبح الوسيط الأيسر ({anchorName evenFancy}`n` أعلاه) وسيطًا لعدد ما من أنماط {anchorName even}`Nat.succ`، ويحدّد الوسيط الأيمن ({anchorTerm evenFancy}`1` أعلاه) عدد مرات إحاطة النمط بـ {anchorName even}`Nat.succ`.
فالأنماط الصريحة في {anchorName explicitHalve}`halve`، التي تقسم عددًا من النوع {anchorName explicitHalve}`Nat` على اثنين وتُهمل {term "remainder"}[الباقي]:

```anchor explicitHalve
def halve : Nat → Nat
  | Nat.zero => 0
  | Nat.succ Nat.zero => 0
  | Nat.succ (Nat.succ n) => halve n + 1
```

يمكن الاستعاضة عنها بأعداد حرفية و {anchorTerm halve}`+`:

```anchor halve
def halve : Nat → Nat
  | 0 => 0
  | 1 => 0
  | n + 2 => halve n + 1
```

وخلف الكواليس، التعريفان متكافئان تمامًا.
تذكّر: {anchorTerm halve}`halve n + 1` مكافئ لـ {anchorTerm halveParens}`(halve n) + 1`، لا لـ {anchorTerm halveParens}`halve (n + 1)`.

:::

:::paragraph

عند استعمال هذه {term "syntax"}[الصياغة]، ينبغي أن يكون {term "argument"}[الوسيط] الثاني لـ {anchorTerm halveFlippedPat}`+` دائمًا عددًا حرفيًا من النوع {anchorName halveFlippedPat}`Nat`.
فمع أن {term "addition"}[الجمع] {term "commutativity"}[إبدالي]، فإن تبديل الوسيطين في نمط قد يؤدّي إلى أخطاء مثل الآتي:

```anchor halveFlippedPat
def halve : Nat → Nat
  | 0 => 0
  | 1 => 0
  | 2 + n => halve n + 1
```

```anchorError halveFlippedPat
Invalid pattern(s): `n` is an explicit pattern variable, but it only occurs in positions that are inaccessible to pattern matching:
  .(Nat.add 2 n)
```

ويتيح هذا {term "restriction"}[القيد] لـ Lean تحويل كل استعمالات {term "notation"}[الترميز] {anchorTerm halveFlippedPat}`+` في نمط إلى استعمالات لـ {anchorName even}`Nat.succ` الأساسي، مما يُبقي اللغة أبسط خلف الكواليس.

:::

# {term "anonymous function"}[الدوال المجهولة]
%%%
tag := "anonymous-functions"
file := "anonymous-functions"
%%%

:::paragraph

لا يلزم أن تُعرَّف {term "function"}[الدوال] في Lean في {term "top-level"}[المستوى الأعلى].
فالدوال، بوصفها {term "expression"}[تعابير]، تُنتَج بصياغة {kw}`fun`.
تبدأ تعابير الدوال {term "keyword"}[بالكلمة المفتاحية] {kw}`fun`، يليها {term "parameter"}[معامل] واحد أو أكثر، تفصلها عن تعبير الإرجاع {lit}`=>`.
فمثلًا، يمكن كتابة دالة تضيف واحدًا إلى عدد هكذا:

```anchor incr
#check fun x => x + 1
```

```anchorInfo incr
fun x => x + 1 : Nat → Nat
```

وتُكتب {term "type annotation"}[التصريحات بالنوع] بالطريقة نفسها كما في {kw}`def`، باستعمال {term "parentheses"}[الأقواس الهلالية] و{term "colon"}[النقطتين]:

```anchor incrInt
#check fun (x : Int) => x + 1
```


```anchorInfo incrInt
fun x => x + 1 : Int → Int
```

وبالمثل، يمكن كتابة {term "parameter"}[المعاملات] الضمنية بين {term "curly braces"}[أقواس معقوصة]:

```anchor identLambda
#check fun {α : Type} (x : α) => x
```

```anchorInfo identLambda
fun {α} x => x : {α : Type} → α → α
```

وكثيرًا ما يُسمّى هذا الأسلوب من تعابير {term "anonymous function"}[الدوال المجهولة] _{term "lambda expression"}[تعبير لامدا]_ (lambda expression)، لأن {term "notation"}[الترميز] المعتاد في الأوصاف الرياضية للغات البرمجة يستعمل الحرف اليوناني λ (لامدا) حيث يستعمل Lean {term "keyword"}[الكلمة المفتاحية] {kw}`fun`.
ومع أن Lean يسمح باستعمال {kw}`λ` بدلًا من {kw}`fun`، فالأشيع كتابة {kw}`fun`.

:::

:::paragraph

وتدعم {term "anonymous function"}[الدوال المجهولة] أيضًا أسلوب الأنماط المتعدّدة المستعمل في {kw}`def`.
فمثلًا، يمكن كتابة دالة تُرجع {term "predecessor"}[سابق] عدد طبيعي إن وُجد هكذا:

```anchor predHuh
#check fun
  | 0 => none
  | n + 1 => some n
```


```anchorInfo predHuh
fun x =>
  match x with
  | 0 => none
  | n.succ => some n : Nat → Option Nat
```

لاحظ أن وصف Lean نفسه للدالة يتضمّن {term "argument"}[وسيطًا] مسمّى و{term "expression"}[تعبير] {kw}`match`.
فكثير من الاختصارات الصياغية المريحة في Lean تُوسَّع خلف الكواليس إلى صياغة أبسط، و{term "abstraction"}[التجريد] يتسرّب أحيانًا.

:::

:::paragraph

ويمكن إعادة كتابة التعريفات بـ {kw}`def` التي تأخذ {term "argument"}[وسائط] على شكل تعابير دوال.
فمثلًا، يمكن كتابة دالة تضاعف وسيطها كما يأتي:

```anchor doubleLambda
def double : Nat → Nat := fun
  | 0 => 0
  | k + 1 => double k + 2
```


حين تكون {term "anonymous function"}[الدالة المجهولة] بسيطة جدًا، مثل {anchorEvalStep incrSteps 0}`fun x => x + 1`، قد تكون صياغة إنشاء الدالة مطوَّلة إلى حدّ ما.
ففي هذا المثال بالذات، تُستعمل ستة {term "character"}[محارف] غير فارغة لإدخال الدالة، ولا يتألّف متنها إلا من ثلاثة محارف غير فارغة.
ولهذه الحالات البسيطة، يوفّر Lean {term "shorthand"}[اختصارًا].
ففي {term "expression"}[تعبير] محاط {term "parentheses"}[بأقواس هلالية]، يمكن لمحرف النقطة الوسطى {anchorTerm incrSteps}`·` أن يمثّل {term "parameter"}[معاملًا]، ويصبح التعبير داخل الأقواس متن الدالة.
فيمكن أيضًا كتابة هذه الدالة بالذات {anchorEvalStep incrSteps 1}`(· + 1)`.
:::

:::paragraph

تُنشئ النقطة الوسطى دائمًا دالة من زوج {term "parentheses"}[الأقواس] المحيط _الأقرب_ إليها.
فمثلًا، {anchorEvalStep funPair 0}`(· + 5, 3)` دالة تُرجع {term "pair"}[زوجًا] من الأعداد، بينما {anchorEvalStep pairFun 0}`((· + 5), 3)` زوج من دالة وعدد.
وإذا استُعملت عدّة نقاط، فإنها تصبح {term "parameter"}[معاملات] من اليسار إلى اليمين:

```anchorEvalSteps twoDots
(· , ·) 1 2
===>
(1, ·) 2
===>
(1, 2)
```

ويمكن تطبيق {term "anonymous function"}[الدوال المجهولة] بالطريقة نفسها تمامًا التي تُطبَّق بها الدوال المعرَّفة بـ {kw}`def` أو {kw}`let`.
فـ{term "command"}[الأمر] {anchor applyLambda}`#eval (fun x => x + x) 5` يعطي:

```anchorInfo applyLambda
10
```

بينما يعطي {anchor applyCdot}`#eval (· * 2) 5`:

```anchorInfo applyCdot
10
```

:::

# {term "namespace"}[فضاءات الأسماء]
%%%
tag := "namespaces"
file := "namespaces"
%%%

يقع كل اسم في Lean في _{term "namespace"}[فضاء أسماء]_ (namespace)، وهو مجموعة من الأسماء.
تُوضَع الأسماء في فضاءات الأسماء باستعمال {lit}`.`، فـ {anchorName fragments}`List.map` هو الاسم {anchorName fragments}`map` في فضاء الأسماء {lit}`List`.
والأسماء في فضاءات أسماء مختلفة لا تتعارض فيما بينها، حتى لو كانت متطابقة فيما عدا ذلك.
وهذا يعني أن {anchorName fragments}`List.map` و {anchorName fragments}`Array.map` اسمان مختلفان.
ويمكن أن تكون فضاءات الأسماء متداخلة، فـ {lit}`Project.Frontend.User.loginTime` هو الاسم {lit}`loginTime` في فضاء الأسماء المتداخل {lit}`Project.Frontend.User`.

:::paragraph
يمكن تعريف الأسماء مباشرةً داخل {term "namespace"}[فضاء أسماء].
فمثلًا، يمكن تعريف الاسم {anchorName fragments}`double` في فضاء الأسماء {anchorName even}`Nat`:

```anchor NatDouble
def Nat.double (x : Nat) : Nat := x + x
```

ولأن {anchorName even}`Nat` هو أيضًا اسم {term "type"}[نوع]، فإن {term "dot notation"}[التدوين النقطي] متاح لاستدعاء {anchorName fragments}`Nat.double` على تعابير من النوع {anchorName even}`Nat`:

```anchor NatDoubleFour
#eval (4 : Nat).double
```

```anchorInfo NatDoubleFour
8
```

:::

:::paragraph

وإلى جانب تعريف الأسماء مباشرةً في {term "namespace"}[فضاء أسماء]، يمكن وضع سلسلة من {term "declaration"}[التصريحات] في فضاء أسماء باستعمال {term "command"}[الأمرين] {kw}`namespace` و {kw}`end`.
فمثلًا، يعرّف هذا {anchorName NewNamespace}`triple` و {anchorName NewNamespace}`quadruple` في فضاء الأسماء {lit}`NewNamespace`:

```anchor NewNamespace
namespace NewNamespace
def triple (x : Nat) : Nat := 3 * x
def quadruple (x : Nat) : Nat := 2 * x + 2 * x
end NewNamespace
```

وللإشارة إليهما، ضع قبل اسميهما {term "prefix"}[السابقة] {lit}`NewNamespace.`:

```anchor tripleNamespace
#check NewNamespace.triple
```

```anchorInfo tripleNamespace
NewNamespace.triple (x : Nat) : Nat
```


```anchor quadrupleNamespace
#check NewNamespace.quadruple
```

```anchorInfo quadrupleNamespace
NewNamespace.quadruple (x : Nat) : Nat
```

:::

:::paragraph
ويمكن _{term "open (namespace)"}[فتح]_ فضاءات الأسماء، مما يتيح استعمال الأسماء التي فيها دون تأهيل صريح.
فكتابة {kw}`open` {lit}`MyNamespace `{kw}`in` قبل {term "expression"}[تعبير] تجعل محتويات {lit}`MyNamespace` متاحة في التعبير.
فمثلًا، تستعمل {anchorName quadrupleOpenDef}`timesTwelve` كلًّا من {anchorName quadrupleOpenDef}`quadruple` و {anchorName quadrupleOpenDef}`triple` بعد فتح {anchorTerm NewNamespace}`NewNamespace`:

```anchor quadrupleOpenDef
def timesTwelve (x : Nat) :=
  open NewNamespace in
  quadruple (triple x)
```

:::

:::paragraph
ويمكن أيضًا فتح فضاءات الأسماء قبل {term "command"}[أمر].
وهذا يتيح لكل أجزاء الأمر الإشارة إلى محتويات فضاء الأسماء، لا لتعبير واحد فقط.
ولفعل ذلك، ضع {kw}`open`﻿{lit}` ... `{kw}`in` قبل الأمر.

```anchor quadrupleNamespaceOpen
open NewNamespace in
#check quadruple
```

```anchorInfo quadrupleNamespaceOpen
NewNamespace.quadruple (x : Nat) : Nat
```

وتُظهر {term "type signature"}[بصمات] الدوال فضاء الأسماء الكامل للاسم.
ويمكن إضافةً إلى ذلك فتح فضاءات الأسماء لـ _كل_ الأوامر اللاحقة حتى نهاية الملف.
ولفعل ذلك، يكفي حذف {kw}`in` من استعمال {kw}`open` في {term "top-level"}[المستوى الأعلى].

:::

# {lit}`if let`
%%%
tag := "if-let"
file := "if-let"
%%%

:::paragraph
عند استهلاك {term "value"}[قيم] من {term "sum type"}[نوع مجموع]، كثيرًا ما يكون {term "constructor"}[مُنشئ] واحد فقط هو موضع الاهتمام.
فمثلًا، إذا كان لدينا هذا النوع الذي يمثّل {term "subset"}[مجموعة جزئية] من العناصر السطرية في Markdown:

```anchor Inline
inductive Inline : Type where
  | lineBreak
  | string : String → Inline
  | emph : Inline → Inline
  | strong : Inline → Inline
```

فيمكن كتابة {term "function"}[دالة] تتعرّف على عناصر {term "string"}[السلاسل النصية] وتستخرج محتوياتها هكذا:

```anchor inlineStringHuhMatch
def Inline.string? (inline : Inline) : Option String :=
  match inline with
  | Inline.string s => some s
  | _ => none
```

:::

:::paragraph
وثمة طريقة بديلة لكتابة متن هذه الدالة تستعمل {kw}`if` مع {kw}`let`:

```anchor inlineStringHuh
def Inline.string? (inline : Inline) : Option String :=
  if let Inline.string s := inline then
    some s
  else none
```

وهذا يشبه كثيرًا صياغة {kw}`let` بمطابقة الأنماط.
والفرق أنه يمكن استعماله مع {term "sum type"}[أنواع المجموع]، لأن بديلًا احتياطيًا يُعطى في حالة {kw}`else`.
وفي بعض السياقات، قد يسهّل استعمال {kw}`if let` بدلًا من {kw}`match` قراءة الشفرة.

:::

# وسائط {term "structure"}[البنى] الموضعية
%%%
tag := "positional-structure-arguments"
file := "positional-structure-arguments"
%%%

يعرض {ref "structures"}[القسم الخاص بالبنى] طريقتين لبناء {term "structure"}[البنى]:
 1. يمكن استدعاء {term "constructor"}[المُنشئ] مباشرةً، كما في {anchorTerm pointCtor}`Point.mk 1 2`.
 2. يمكن استعمال ترميز {term "curly braces"}[الأقواس المعقوصة]، كما في {anchorTerm pointBraces}`{ x := 1, y := 2 }`.

وفي بعض السياقات، قد يكون من المريح تمرير {term "argument"}[الوسائط] {term "positional argument"}[بمواضعها]، لا بأسمائها، ولكن دون تسمية المُنشئ مباشرةً.
فمثلًا، قد يساعد تعريف أنواع بنى متشابهة متنوّعة على إبقاء مفاهيم {term "domain"}[المجال] منفصلة، لكن الطريقة الطبيعية لقراءة الشفرة قد تعامل كلًّا منها على أنه في جوهره {term "tuple"}[صف].
وفي هذه السياقات، يمكن إحاطة الوسائط {term "angle brackets"}[بالأقواس الزاوية] {lit}`⟨` و {lit}`⟩`.
فيمكن كتابة {anchorName pointBraces}`Point` على الشكل {anchorTerm pointPos}`⟨1, 2⟩`.
احذر!
فمع أنها تشبه علامة «أصغر من» {lit}`<` وعلامة «أكبر من» {lit}`>`، فهذه الأقواس مختلفة.
ويمكن إدخالها بكتابة {lit}`\<` و {lit}`\>` على الترتيب.

:::paragraph
وكما في ترميز {term "curly braces"}[الأقواس المعقوصة] لوسائط المُنشئ المسمّاة، لا يمكن استعمال هذه الصياغة الموضعية إلا في سياق يستطيع فيه Lean تحديد {term "type"}[نوع] {term "structure"}[البنية]، إما من {term "type annotation"}[تصريح بالنوع] وإما من معلومات أنواع أخرى في البرنامج.
فمثلًا، يعطي {anchorTerm pointPosEvalNoType}`#eval ⟨1, 2⟩` الخطأ الآتي:

```anchorError pointPosEvalNoType
Invalid `⟨...⟩` notation: The expected type of this term could not be determined
```

ويقع هذا الخطأ لأنه لا تتوافر أي معلومات عن النوع.
وإضافة تصريح بالنوع، كما في {anchorTerm pointPosWithType}`#eval (⟨1, 2⟩ : Point)`، تحلّ المشكلة:

```anchorInfo pointPosWithType
{ x := 1.000000, y := 2.000000 }
```

:::

# {term "string interpolation"}[استيفاء السلاسل النصية]
%%%
tag := "string-interpolation"
file := "string-interpolation"
%%%

:::paragraph
في Lean، يؤدّي وضع {kw}`s!` قبل {term "string"}[سلسلة نصية] إلى _{term "string interpolation"}[الاستيفاء]_ (interpolation)، حيث تُوضَع {term "value"}[قيم] {term "expression"}[التعابير] الموجودة بين {term "curly braces"}[أقواس معقوصة] داخل السلسلة النصية مكانها.
وهذا يشبه سلاسل {python}`f` النصية في Python والسلاسل النصية المسبوقة بـ {CSharp}`$` في C#.
فمثلًا،

```anchor interpolation
#eval s!"three fives is {NewNamespace.triple 5}"
```

يعطي {term "output"}[المُخرَج]

```anchorInfo interpolation
"three fives is 15"
```

:::

:::paragraph
ليست كل {term "expression"}[التعابير] قابلة للاستيفاء في {term "string"}[سلسلة نصية].
فمثلًا، محاولة استيفاء {term "function"}[دالة] تؤدّي إلى خطأ.

```anchor interpolationOops
#check s!"three fives is {NewNamespace.triple}"
```

يعطي الخطأ

```anchorError interpolationOops
failed to synthesize instance of type class
  ToString (Nat → Nat)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

وذلك لأنه لا توجد طريقة قياسية لتحويل الدوال إلى سلاسل نصية.
وكما يحتفظ {term "compiler"}[المترجم] بجدول يصف كيفية عرض نتيجة {term "evaluation"}[تقييم] تعابير من أنواع مختلفة، فإنه يحتفظ بجدول يصف كيفية تحويل {term "value"}[قيم] من أنواع مختلفة إلى سلاسل نصية.
والرسالة {lit}`failed to synthesize instance` تعني أن مترجم Lean لم يجد في هذا الجدول مدخلًا للنوع المعطى.
ويشرح الفصل الخاص {ref "type-classes"}[بفئات الأنواع] هذه الآلية بمزيد من التفصيل، بما في ذلك طرق إضافة مدخلات جديدة إلى الجدول.
:::
