module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "{term \"structure\"}[البنى]" =>
%%%
tag := "structures"
file := "structures"
%%%

الخطوة الأولى في كتابة {term "program"}[برنامج] هي عادةً تحديد مفاهيم {term "domain"}[مجال] المسألة، ثم إيجاد {term "representation"}[تمثيلات] مناسبة لها في الشفرة.
وأحيانًا يكون مفهوم من مفاهيم {term "domain"}[المجال] مجموعةً من مفاهيم أخرى أبسط.
وفي هذه الحالة، قد يكون من المناسب جمع هذه المكوّنات الأبسط معًا في «حزمة» واحدة، يمكن بعد ذلك إعطاؤها اسمًا ذا معنى.
في Lean، يكون ذلك باستعمال _{term "structure"}[البنى]_ (structures)، وهي نظيرة {c}`struct` في C أو Rust و {CSharp}`record` في C#.

تعريف {term "structure"}[بنية] يُدخل إلى Lean {term "type"}[نوعًا] جديدًا كليًا لا يمكن اختزاله إلى أي {term "type"}[نوع] آخر.
وهذا مفيد لأن عدّة {term "structure"}[بنى] قد تمثّل مفاهيم مختلفة تحتوي مع ذلك على البيانات نفسها.
فمثلًا، يمكن تمثيل نقطة {term "Cartesian coordinates"}[بإحداثيات ديكارتية] أو {term "polar coordinates"}[بإحداثيات قطبية]، وكلٌّ منهما {term "pair"}[زوج] من {term "floating-point number"}[الأعداد بفاصلة عائمة].
وتعريف {term "structure"}[بنى] منفصلة يمنع مستخدمي {term "API"}[واجهة برمجة التطبيقات] من الخلط بين إحداهما والأخرى.

يُسمّى {term "type"}[نوع] {term "floating-point number"}[الأعداد بفاصلة عائمة] في Lean {anchorName zeroFloat}`Float`، وتُكتب {term "floating-point number"}[الأعداد بفاصلة عائمة] {term "notation"}[بالترميز] المعتاد.

```anchorTerm onePointTwo
#check 1.2
```


```anchorInfo onePointTwo
1.2 : Float
```


```anchorTerm negativeLots
#check -454.2123215
```


```anchorInfo negativeLots
-454.2123215 : Float
```


```anchorTerm zeroPointZero
#check 0.0
```


```anchorInfo zeroPointZero
0.0 : Float
```

حين تُكتب {term "floating-point number"}[الأعداد بفاصلة عائمة] بالفاصلة العشرية، {term "type inference"}[يستنتج] Lean {term "type"}[النوع] {anchorName zeroFloat}`Float`. وإن كُتبت من دونها، فقد يلزم {term "type annotation"}[التصريح بالنوع].

```anchorTerm zeroNat
#check 0
```


```anchorInfo zeroNat
0 : Nat
```



```anchorTerm zeroFloat
#check (0 : Float)
```


```anchorInfo zeroFloat
0 : Float
```



النقطة الديكارتية {term "structure"}[بنية] ذات {term "field"}[حقلين] من {term "type"}[النوع] {anchorName zeroFloat}`Float`، يُسمّيان {anchorName Point}`x` و {anchorName Point}`y`.
{term "declaration"}[ويُصرَّح] بها باستعمال {term "keyword"}[الكلمة المفتاحية] {kw}`structure`.


```anchor Point
structure Point where
  x : Float
  y : Float
```

بعد هذا {term "declaration"}[التصريح]، يصبح {anchorName Point}`Point` {term "type"}[نوع] {term "structure"}[بنية] جديدًا.
والطريقة المعتادة لإنشاء {term "value"}[قيمة] من {term "type"}[نوع] {term "structure"}[بنية] هي إعطاء {term "value"}[قيم] لكل {term "field"}[حقولها] داخل {term "curly braces"}[أقواس معقوصة].
ونقطة الأصل في المستوى الديكارتي هي حيث يساوي كلٌّ من {anchorName Point}`x` و {anchorName Point}`y` صفرًا:

```anchor origin
def origin : Point := { x := 0.0, y := 0.0 }
```

تشبه نتيجة {anchorTerm originEval}`#eval origin` كثيرًا {term "definition"}[تعريف] {anchorName origin}`origin`.

```anchorInfo originEval
{ x := 0.000000, y := 0.000000 }
```


ولأن {term "structure"}[البنى] موجودة «لتحزيم» مجموعة من البيانات وتسميتها ومعاملتها وحدةً واحدة، فمن المهم أيضًا أن نستطيع استخراج {term "field"}[حقول] {term "structure"}[البنية] كلٍّ على حدة.
ويكون ذلك باستعمال {term "dot notation"}[التدوين النقطي]، كما في C و Python و Rust و JavaScript.

```anchorTerm originx
#eval origin.x
```

```anchorInfo originx
0.000000
```


```anchorTerm originy
#eval origin.y
```

```anchorInfo originy
0.000000
```

:::paragraph
ويمكن استعمال هذا لتعريف {term "function"}[دوال] تأخذ {term "structure"}[بنى] {term "argument"}[وسائط].
فمثلًا، يُجرى {term "addition"}[جمع] النقاط بجمع {term "value"}[قيم] الإحداثيات المكوِّنة لها.
وينبغي أن يكون

```anchorTerm addPointsEx
#eval addPoints { x := 1.5, y := 32 } { x := -8, y := 0.2 }
```

يعطي

```anchorInfo addPointsEx
{ x := -6.500000, y := 32.200000 }
```
:::

{term "function"}[فالدالة] نفسها تأخذ {term "argument"}[وسيطين] من {term "type"}[النوع] {anchorName Point}`Point`، يُسمّيان {anchorName addPoints}`p1` و {anchorName addPoints}`p2`.
وتُبنى النقطة الناتجة على {term "field"}[الحقلين] {anchorName addPoints}`x` و {anchorName addPoints}`y` لكلٍّ من {anchorName addPoints}`p1` و {anchorName addPoints}`p2`:

```anchor addPoints
def addPoints (p1 : Point) (p2 : Point) : Point :=
  { x := p1.x + p2.x, y := p1.y + p2.y }
```


وبالمثل، يمكن كتابة {term "distance"}[المسافة] بين نقطتين، وهي {term "square root"}[الجذر التربيعي] لمجموع مربّعات الفروق بين مركّبتيهما {anchorName Point}`x` و {anchorName Point}`y`، هكذا:

```anchor distance
def distance (p1 : Point) (p2 : Point) : Float :=
  Float.sqrt (((p2.x - p1.x) ^ 2.0) + ((p2.y - p1.y) ^ 2.0))
```

فمثلًا، {term "distance"}[المسافة] بين $`(1, 2)` و $`(5, -1)` هي $`5`:

```anchorTerm evalDistance
#eval distance { x := 1.0, y := 2.0 } { x := 5.0, y := -1.0 }
```

```anchorInfo evalDistance
5.000000
```



قد يكون لعدّة {term "structure"}[بنى] {term "field"}[حقول] بالأسماء نفسها.
فقد يشترك {term "datatype"}[نوع بيانات] النقطة الثلاثية الأبعاد في {term "field"}[الحقلين] {anchorName Point3D}`x` و {anchorName Point3D}`y`، ويُنشأ منه مثيل بأسماء {term "field"}[الحقول] نفسها:

```anchor Point3D
structure Point3D where
  x : Float
  y : Float
  z : Float
```

```anchor origin3D
def origin3D : Point3D := { x := 0.0, y := 0.0, z := 0.0 }
```

وهذا يعني أنه يجب معرفة {term "type"}[النوع] المتوقَّع {term "structure"}[للبنية] لكي تُستعمل {term "syntax"}[صياغة] {term "curly braces"}[الأقواس المعقوصة].
فإن لم يكن {term "type"}[النوع] معروفًا، فلن يستطيع Lean إنشاء {term "structure"}[البنية].
فمثلًا،

```anchorTerm originNoType
#check { x := 0.0, y := 0.0 }
```

يؤدّي إلى {term "error"}[الخطأ]

```anchorError originNoType
invalid {...} notation, expected type is not known
```


وكالعادة، يمكن معالجة الموقف {term "type annotation"}[بالتصريح بالنوع].

```anchorTerm originWithAnnot
#check ({ x := 0.0, y := 0.0 } : Point)
```


```anchorInfo originWithAnnot
{ x := 0.0, y := 0.0 } : Point
```


ولجعل {term "program"}[البرامج] أوجز، يسمح Lean أيضًا {term "type annotation"}[بالتصريح بنوع] {term "structure"}[البنية] داخل {term "curly braces"}[الأقواس المعقوصة].

```anchorTerm originWithAnnot2
#check { x := 0.0, y := 0.0 : Point}
```


```anchorInfo originWithAnnot2
{ x := 0.0, y := 0.0 } : Point
```


# {term "structure update"}[تحديث البنى]
%%%
tag := "updating-structures"
file := "updating-structures"
%%%

تخيّل {term "function"}[دالة] {anchorName zeroXBad}`zeroX` تستبدل {anchorTerm zeroX}`0` {term "field"}[بالحقل] {anchorName zeroXBad}`x` من {anchorName zeroXBad}`Point`.
في معظم مجتمعات {term "programming language"}[لغات البرمجة]، تعني هذه الجملة أن {term "memory location"}[موقع الذاكرة] الذي يشير إليه {anchorName Point}`x` ستُكتب فوقه {term "value"}[قيمة] جديدة.
غير أن Lean لغة {term "functional programming"}[برمجة دالية].
وفي مجتمعات {term "functional programming"}[البرمجة الدالية]، يُقصد بهذا النوع من العبارات دائمًا تقريبًا أن {anchorName Point}`Point` جديدًا {term "memory allocation"}[يُحجَز] {term "field"}[حقله] {anchorName Point}`x` يشير إلى {term "value"}[القيمة] الجديدة، وكل {term "field"}[الحقول] الأخرى تشير إلى {term "value"}[القيم] الأصلية من {term "input"}[المُدخَل].
وإحدى طرق كتابة {anchorName zeroXBad}`zeroX` هي اتّباع هذا الوصف حرفيًا، بملء {term "value"}[القيمة] الجديدة لـ {anchorName Point}`x` ونقل {anchorName Point}`y` يدويًا:

```anchor zeroXBad
def zeroX (p : Point) : Point :=
  { x := 0, y := p.y }
```

غير أن لهذا الأسلوب في البرمجة عيوبًا.
فأولًا، إذا أُضيف {term "field"}[حقل] جديد إلى {term "structure"}[بنية]، فيجب تحديث كل موضع يحدّث أي {term "field"}[حقل] على الإطلاق، مما يسبّب صعوبات في الصيانة.
وثانيًا، إذا احتوت {term "structure"}[البنية] على عدّة {term "field"}[حقول] من {term "type"}[النوع] نفسه، فثمة خطر حقيقي من أن تؤدّي كتابة الشفرة بالنسخ واللصق إلى تكرار محتويات {term "field"}[الحقول] أو تبديلها.
وأخيرًا، يصبح {term "program"}[البرنامج] طويلًا ومثقلًا بالإجراءات الشكلية.

يوفّر Lean {term "syntax"}[صياغة] مريحة لاستبدال بعض {term "field"}[حقول] {term "structure"}[البنية] مع ترك البقية على حالها.
ويكون ذلك باستعمال {term "keyword"}[الكلمة المفتاحية] {kw}`with` في {term "initialization"}[تمهيد] {term "structure"}[البنية].
يأتي مصدر {term "field"}[الحقول] غير المتغيّرة قبل {kw}`with`، وتأتي {term "field"}[الحقول] الجديدة بعدها.
فمثلًا، يمكن كتابة {anchorName zeroX}`zeroX` بذكر {term "value"}[قيمة] {anchorName Point}`x` الجديدة فقط:

```anchor zeroX
def zeroX (p : Point) : Point :=
  { p with x := 0 }
```

وتذكّر أن {term "syntax"}[صياغة] {term "structure update"}[تحديث البنية] هذه لا تعدّل {term "value"}[القيم] الموجودة، بل تُنشئ {term "value"}[قيمًا] جديدة تشترك في بعض {term "field"}[الحقول] مع {term "value"}[القيم] القديمة.
فإذا أُعطيت النقطة {anchorName fourAndThree}`fourAndThree`:

```anchor fourAndThree
def fourAndThree : Point :=
  { x := 4.3, y := 3.4 }
```

فإن {term "evaluation"}[تقييمها]، ثم {term "evaluation"}[تقييم] تحديثٍ لها باستعمال {anchorName zeroX}`zeroX`، ثم {term "evaluation"}[تقييمها] مرة أخرى يعطي {term "value"}[القيمة] الأصلية:

```anchorTerm fourAndThreeEval
#eval fourAndThree
```


```anchorInfo fourAndThreeEval
{ x := 4.300000, y := 3.400000 }
```


```anchorTerm zeroXFourAndThreeEval
#eval zeroX fourAndThree
```


```anchorInfo zeroXFourAndThreeEval
{ x := 0.000000, y := 3.400000 }
```


```anchorTerm fourAndThreeEval
#eval fourAndThree
```


```anchorInfo fourAndThreeEval
{ x := 4.300000, y := 3.400000 }
```


ومن نتائج كون {term "structure update"}[تحديثات البنى] لا تعدّل {term "structure"}[البنية] الأصلية أن الاستدلال على الحالات التي تُحسب فيها {term "value"}[القيمة] الجديدة من القديمة يصبح أسهل.
فكل {term "reference"}[المراجع] إلى {term "structure"}[البنية] القديمة تظل تشير إلى {term "value"}[قيم] {term "field"}[الحقول] نفسها في كل {term "value"}[القيم] الجديدة المعطاة.




# خلف الكواليس
%%%
tag := "behind-the-scenes"
file := "behind-the-scenes"
%%%

لكل {term "structure"}[بنية] _{term "constructor"}[مُنشئ]_ (constructor).
وقد يكون مصطلح «{term "constructor"}[المُنشئ]» هنا مصدرًا للالتباس.
فعلى خلاف {term "constructor"}[المُنشئات] في لغات مثل Java أو Python، ليست {term "constructor"}[المُنشئات] في Lean شفرةً اعتباطية تُنفَّذ حين {term "initialization"}[يُمهَّد] {term "datatype"}[نوع بيانات].
بل تجمع {term "constructor"}[المُنشئات] ببساطة البيانات التي ستُخزَّن في {term "data structure"}[بنية البيانات] المحجوزة حديثًا.
ولا يمكن تقديم {term "constructor"}[مُنشئ] مخصّص يعالج البيانات مسبقًا أو يرفض {term "argument"}[الوسائط] غير الصالحة.
فالأمر في الحقيقة أن لكلمة «{term "constructor"}[مُنشئ]» معنيين مختلفين، لكنهما مترابطان، في السياقين.


افتراضيًا، يُسمّى {term "constructor"}[مُنشئ] {term "structure"}[البنية] المسمّاة {lit}`S` بالاسم {lit}`S.mk`.
هنا، {lit}`S` مؤهِّل {term "namespace"}[فضاء أسماء]، و {lit}`mk` هو اسم {term "constructor"}[المُنشئ] نفسه.
وبدلًا من استعمال {term "syntax"}[صياغة] {term "initialization"}[التمهيد] {term "curly braces"}[بالأقواس المعقوصة]، يمكن أيضًا تطبيق {term "constructor"}[المُنشئ] مباشرةً.

```anchorTerm checkPointMk
#check Point.mk 1.5 2.8
```

غير أن هذا لا يُعَدّ عمومًا أسلوبًا جيدًا في Lean، بل إن Lean نفسه يعرض {term "feedback"}[تغذيته الراجعة] باستعمال {term "syntax"}[الصياغة] القياسية {term "initialization"}[لتمهيد] {term "structure"}[البنى].

```anchorInfo checkPointMk
{ x := 1.5, y := 2.8 } : Point
```


{term "constructor"}[وللمُنشئات] {term "function type"}[أنواع دوال]، أي إنه يمكن استعمالها في أي موضع تُتوقَّع فيه {term "function"}[دالة].
فمثلًا، {anchorName Pointmk}`Point.mk` {term "function"}[دالة] تقبل قيمتين من {anchorName Point}`Float` (هما {anchorName Point}`x` و {anchorName Point}`y` على الترتيب) وتُرجع {anchorName Point}`Point` جديدًا.

```anchorTerm Pointmk
#check (Point.mk)
```

```anchorInfo Pointmk
Point.mk : Float → Float → Point
```

{term "override"}[ولتجاوز] اسم {term "constructor"}[مُنشئ] {term "structure"}[البنية]، اكتبه في بدايتها متبوعًا بنقطتين مزدوجتين.
فمثلًا، لاستعمال {anchorName PointCtorNameName}`Point.point` بدلًا من {anchorName Pointmk}`Point.mk`، اكتب:

```anchor PointCtorName
structure Point where
  point ::
  x : Float
  y : Float
```

وإضافةً إلى {term "constructor"}[المُنشئ]، تُعرَّف {term "accessor function"}[دالة وصول] لكل {term "field"}[حقل] من {term "field"}[حقول] {term "structure"}[البنية].
ولهذه الدوال اسم {term "field"}[الحقل] نفسه، في {term "namespace"}[فضاء أسماء] {term "structure"}[البنية].
ففي {anchorName Point}`Point`، تُولَّد {term "accessor function"}[دالتا الوصول] {anchorName Pointx}`Point.x` و {anchorName Pointy}`Point.y`.

```anchorTerm Pointx
#check (Point.x)
```

```anchorInfo Pointx
Point.x : Point → Float
```

```anchorTerm Pointy
#check (Point.y)
```

```anchorInfo Pointy
Point.y : Point → Float
```


وفي الحقيقة، كما تُحوَّل {term "syntax"}[صياغة] إنشاء {term "structure"}[البنى] {term "curly braces"}[بالأقواس المعقوصة] خلف الكواليس إلى {term "call"}[استدعاء] {term "constructor"}[لمُنشئ] {term "structure"}[البنية]، تُحوَّل {term "syntax"}[الصياغة] {anchorName addPoints}`x` في {term "definition"}[تعريف] {anchorName addPoints}`addPoints` السابق إلى {term "call"}[استدعاء] {term "accessor function"}[لدالة الوصول] {anchorName addPoints}`x`.
أي إن {anchorTerm originx}`#eval origin.x` و {anchorTerm originx1}`#eval Point.x origin` كليهما يعطيان

```anchorInfo originx1
0.000000
```


ويمكن استعمال {term "dot notation"}[تدوين] الوصول {term "dot notation"}[النقطي] مع أشياء غير {term "field"}[حقول] {term "structure"}[البنى].
إذ يمكن استعماله أيضًا مع {term "function"}[دوال] تأخذ أي عدد من {term "argument"}[الوسائط].
وبصورة أعمّ، يأخذ {term "notation"}[ترميز] الوصول الشكل {lit}`TARGET.f ARG1 ARG2 ...`.
فإذا كان {term "type"}[نوع] {lit}`TARGET` هو {lit}`T`، {term "call"}[تُستدعى] {term "function"}[الدالة] المسمّاة {lit}`T.f`.
ويصبح {lit}`TARGET` أقصى {term "argument"}[وسائطها] يسارًا من {term "type"}[النوع] {lit}`T`، وهو في الغالب {term "argument"}[الوسيط] الأول لكن ليس دائمًا، وتُعطى {lit}`ARG1 ARG2 ...` بالترتيب {term "argument"}[وسائطَ] باقية.
فمثلًا، يمكن {term "call"}[استدعاء] {anchorName stringAppend}`String.append` من {term "string"}[سلسلة نصية] {term "notation"}[بترميز] الوصول، مع أن {anchorName Inline}`String` ليست {term "structure"}[بنية] ذات {term "field"}[حقل] {anchorName stringAppendDot}`append`.

```anchorTerm stringAppendDot
#eval "one string".append " and another"
```

```anchorInfo stringAppendDot
"one string and another"
```

في ذلك المثال، يمثّل {lit}`TARGET` القيمة {anchorTerm stringAppendDot}`"one string"` ويمثّل {lit}`ARG1` القيمة {anchorTerm stringAppendDot}`" and another"`.

{term "function"}[الدالة] {anchorName modifyBoth}`Point.modifyBoth` (أي {anchorName modifyBothTest}`modifyBoth` المعرَّفة في {term "namespace"}[فضاء الأسماء] {lit}`Point`) تطبّق {term "function"}[دالة] على {term "field"}[حقلي] {anchorName Point}`Point` كليهما:

```anchor modifyBoth
def Point.modifyBoth (f : Float → Float) (p : Point) : Point :=
  { x := f p.x, y := f p.y }
```

ومع أن {term "argument"}[الوسيط] {anchorName Point}`Point` يأتي بعد {term "argument"}[وسيط] {term "function"}[الدالة]، يمكن استعماله {term "dot notation"}[بالتدوين النقطي] أيضًا:

```anchorTerm modifyBothTest
#eval fourAndThree.modifyBoth Float.floor
```

```anchorInfo modifyBothTest
{ x := 4.000000, y := 3.000000 }
```

في هذه الحالة، يمثّل {lit}`TARGET` القيمة {anchorName fourAndThree}`fourAndThree`، بينما {lit}`ARG1` هو {anchorName modifyBothTest}`Float.floor`.
ذلك لأن هدف {term "notation"}[ترميز] الوصول يُستعمل {term "argument"}[وسيطًا] أول يطابق {term "type"}[نوعه]، لا {term "argument"}[الوسيط] الأول بالضرورة.

# تمارين
%%%
tag := "structure-exercises"
file := "structure-exercises"
%%%

 * عرّف {term "structure"}[بنية] اسمها {anchorName RectangularPrism}`RectangularPrism` تحتوي على ارتفاع متوازي المستطيلات وعرضه وعمقه، كلٌّ منها من {term "type"}[النوع] {anchorName RectangularPrism}`Float`.
 * عرّف {term "function"}[دالة] اسمها {anchorTerm RectangularPrism}`volume : RectangularPrism → Float` تحسب حجم متوازي المستطيلات.
 * عرّف {term "structure"}[بنية] اسمها {anchorName RectangularPrism}`Segment` تمثّل قطعة مستقيمة بطرفيها، وعرّف {term "function"}[دالة] {lit}`length : Segment → Float` تحسب طول القطعة المستقيمة. يجب ألّا يكون لـ {anchorName RectangularPrism}`Segment` أكثر من {term "field"}[حقلين].
 * ما الأسماء التي يُدخلها {term "declaration"}[التصريح] عن {anchorName RectangularPrism}`RectangularPrism`؟
 * ما الأسماء التي تُدخلها {term "declaration"}[التصريحات] الآتية عن {anchorName Hamster}`Hamster` و {anchorName Book}`Book`؟ وما {term "type"}[أنواعها]؟

    ```anchor Hamster
    structure Hamster where
      name : String
      fluffy : Bool
    ```

    ```anchor Book
    structure Book where
      makeBook ::
      title : String
      author : String
      price : Float
    ```
