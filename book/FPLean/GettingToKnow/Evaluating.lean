module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "{term \"evaluation\"}[تقييم] {term \"expression\"}[التعابير]" =>
%%%
tag := "evaluating"
file := "evaluating"
%%%


أهم ما ينبغي أن يفهمه المبرمج الذي يتعلّم Lean هو كيفية عمل {term "evaluation"}[التقييم].
{term "evaluation"}[التقييم] هو عملية إيجاد {term "value"}[قيمة] {term "expression"}[تعبير] ما، تمامًا كما نفعل في {term "arithmetic"}[الحساب].
فمثلًا، {term "value"}[قيمة] $`15 - 6` هي $`9` وقيمة $`2 × (3 + 1)` هي $`8`.
لإيجاد {term "value"}[قيمة] {term "expression"}[التعبير] الأخير، نستبدل أولًا $`4` بالتعبير $`3 + 1` فنحصل على $`2 × 4` الذي يمكن اختزاله بدوره إلى $`8`.
تحتوي {term "expression"}[التعابير] الرياضية أحيانًا على {term "variable"}[متغيّرات]: لا يمكن حساب {term "value"}[قيمة] $`x + 1` حتى نعرف {term "value"}[قيمة] $`x` أولًا.
{term "program"}[البرامج] في Lean {term "expression"}[تعابير] قبل كل شيء، والطريقة الأساسية للتفكير في {term "computation"}[الحوسبة] هي {term "evaluation"}[تقييم] {term "expression"}[التعابير] لإيجاد {term "value"}[قيمها].

معظم {term "programming language"}[لغات البرمجة] لغات _أمرية_ ، إذ يتكوّن {term "program"}[البرنامج] من سلسلة من {term "statement (programming)"}[التعليمات] التي يجب تنفيذها للوصول إلى نتيجة {term "program"}[البرنامج].
يمكن {term "program"}[للبرامج] الوصول إلى {term "memory"}[ذاكرة] قابلة للتغيير، ولذلك قد تتغيّر {term "value"}[القيمة] التي يشير إليها {term "variable"}[متغيّر] ما مع مرور الوقت.
وإضافةً إلى الحالة القابلة للتغيير، قد تكون {term "program"}[للبرامج] {term "side effect"}[آثار جانبية] أخرى، مثل حذف الملفات، وإنشاء اتصالات شبكية صادرة،
ورمي {term "exception"}[الاستثناءات] أو التقاطها، وقراءة البيانات من {term "database"}[قاعدة بيانات].
«{term "side effect"}[الآثار الجانبية]» هي في جوهرها تسمية جامعة لكل ما قد يحدث في {term "program"}[برنامج] ما ولا يتبع نموذج {term "evaluation"}[تقييم] {term "expression"}[التعابير] الرياضية.

أما في Lean، فتعمل {term "program"}[البرامج] بالطريقة نفسها التي تعمل بها {term "expression"}[التعابير] الرياضية.
متى أُعطي {term "variable"}[المتغيّر] قيمةً فلا يمكن إسناد {term "value"}[قيمة] جديدة إليه. ولا يمكن أن يكون لتقييم {term "expression"}[تعبير] ما {term "side effect"}[آثار جانبية].
إذا كان لتعبيرين {term "value"}[القيمة] نفسها، فإن استبدال أحدهما بالآخر لن يجعل {term "program"}[البرنامج] يحسب نتيجة مختلفة.
لا يعني هذا أنه لا يمكن استعمال Lean لكتابة {lit}`Hello, world!` على الطرفية، لكن إجراء عمليات الإدخال والإخراج ليس جزءًا أساسيًا من تجربة استعمال Lean بالمعنى نفسه.
لهذا يركّز هذا الفصل على كيفية {term "evaluation"}[تقييم] {term "expression"}[التعابير] تفاعليًا في Lean، بينما يشرح الفصل التالي كيفية كتابة {term "program"}[البرنامج] {lit}`Hello, world!` وترجمته وتشغيله.

:::paragraph
لكي تطلب من Lean {term "evaluation"}[تقييم] {term "expression"}[تعبير] ما، اكتب {kw}`#eval` قبله في المحرّر، فيعرض لك النتيجة.
تظهر النتيجة عادةً بوضع المؤشّر أو سهم الفأرة فوق {kw}`#eval`.
فمثلًا،

```anchor threeEval
#eval 1 + 2
```

يعطي {term "value"}[القيمة]

```anchorInfo threeEval
3
```

:::

:::paragraph
يتّبع Lean القواعد المعتادة للأولوية والتجميع الخاصة
بالمؤثّرات الحسابية. أي إن

```anchor orderOfOperations
#eval 1 + 2 * 5
```

يعطي {term "value"}[القيمة] {anchorInfo orderOfOperations}`11` وليس {anchorInfo orderOfOperationsWrong}`15`.

:::

:::paragraph
يستعمل الترميز الرياضي المعتاد ومعظم {term "programming language"}[لغات البرمجة] الأقواس (مثل {lit}`f(x)`) لتطبيق {term "function"}[دالة] على وسائطها، أما Lean فيكتب {term "function"}[الدالة] بجوار {term "argument"}[وسائطها] فحسب (مثل {lit}`f x`).
{term "function application"}[تطبيق الدوال] من أكثر العمليات شيوعًا، ولذلك يحسن أن تكون كتابته موجزة.
فبدلًا من كتابة

```
#eval String.append("Hello, ", "Lean!")
```

لحساب {anchorInfo stringAppendHello}`"Hello, Lean!"`، نكتب

```anchor stringAppendHello
#eval String.append "Hello, " "Lean!"
```

حيث يُكتب {term "argument"}[وسيطا] {term "function"}[الدالة] بجوارها ببساطة، تفصل بينها مسافات.
:::


:::paragraph
كما تستلزم قواعد ترتيب العمليات في {term "arithmetic"}[الحساب] وضع أقواس في {term "expression"}[التعبير] {anchorTerm orderOfOperationsWrong}`(1 + 2) * 5`، فإن الأقواس ضرورية أيضًا حين يُحسب {term "argument"}[وسيط] {term "function"}[دالةٍ] {term "call"}[باستدعاء] {term "function"}[دالة] أخرى.
فمثلًا، الأقواس مطلوبة في

```anchor stringAppendNested
#eval String.append "great " (String.append "oak " "tree")
```

لأنه من دونها سيُفسَّر {moduleTerm (anchor := stringAppendNested)}`String.append` الثاني على أنه {term "argument"}[وسيط] للأول، لا على أنه {term "function"}[دالة] تُمرَّر إليها {moduleTerm (anchor := stringAppendNested)}`"oak "` و {moduleTerm (anchor := stringAppendNested)}`"tree"` {term "argument"}[وسيطين].
يجب إيجاد {term "value"}[قيمة] {term "call"}[الاستدعاء] الداخلي {anchorTerm stringAppendNested}`String.append` أولًا، ثم يمكن إلحاقها بالسلسلة {moduleTerm (anchor := stringAppendNested)}`"great "`، فنحصل على {term "value"}[القيمة] النهائية {anchorInfo stringAppendNested}`"great oak tree"`.
:::

:::paragraph
في {term "imperative language"}[اللغات الأمرية] غالبًا نوعان من البنى الشرطية: _تعليمة_ شرطية تحدّد {term "statement (programming)"}[التعليمات] التي يجب تنفيذها بناءً على {term "value"}[قيمة] منطقية، و _تعبير_ شرطي يحدّد أيّ {term "expression"}[تعبيرين] يجب {term "evaluation"}[تقييمه] بناءً على {term "Boolean"}[قيمة منطقية].
ففي C و C++ مثلًا، تُكتب {term "conditional statement"}[التعليمة الشرطية] باستعمال {c}`if` و {c}`else`، بينما يُكتب {term "conditional expression"}[التعبير الشرطي] بمؤثّر ثلاثي يفصل فيه {c}`?` و {c}`:` بين الشرط والفرعين.
وفي Python، تبدأ {term "conditional statement"}[التعليمة الشرطية] بالكلمة {python}`if`، بينما يضع {term "conditional expression"}[التعبير الشرطي] {python}`if` في الوسط.
ولأن Lean لغة دالية قائمة على التعابير، فليس فيها {term "statement (programming)"}[تعليمات] شرطية، بل {term "conditional expression"}[تعابير شرطية] فقط.
وتُكتب باستعمال {kw}`if` و {kw}`then` و {kw}`else`.
فمثلًا،

```anchorEvalStep stringAppend 0
String.append "it is " (if 1 > 2 then "yes" else "no")
```

يُقيَّم إلى

```anchorEvalStep stringAppend 1
String.append "it is " (if false then "yes" else "no")
```

الذي يُقيَّم إلى

```anchorEvalStep stringAppend 2
String.append "it is " "no"
```

الذي يُقيَّم أخيرًا إلى {anchorEvalStep stringAppend 3}`"it is no"`.


:::


:::paragraph
للاختصار، سنكتب أحيانًا سلسلة من خطوات {term "evaluation"}[التقييم] كهذه وبينها أسهم:

```anchorEvalSteps stringAppend
String.append "it is " (if 1 > 2 then "yes" else "no")
===>
String.append "it is " (if false then "yes" else "no")
===>
String.append "it is " "no"
===>
"it is no"
```
:::


# رسائل قد تصادفها
%%%
tag := "evaluating-messages"
file := "evaluating-messages"
%%%

:::paragraph
إذا طلبت من Lean {term "evaluation"}[تقييم] {term "function application"}[تطبيق دالة] ينقصه وسيط، فستظهر {term "error message"}[رسالة خطأ].
وعلى وجه الخصوص، المثال

```anchor stringAppendReprFunction
#eval String.append "it is "
```

يعطي {term "error message"}[رسالة خطأ] طويلة نوعًا ما:

```anchorError stringAppendReprFunction
Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  String → String
```

:::

تظهر هذه الرسالة لأن {term "function"}[دوال] Lean التي تُطبَّق على بعض {term "argument"}[وسائطها] فقط تُرجع {term "function"}[دوال] جديدة تنتظر بقية {term "argument"}[الوسائط].
لا يستطيع Lean عرض {term "function"}[الدوال] للمستخدم، ولذلك يُرجع {term "error"}[خطأً] حين يُطلب منه ذلك.


# تمارين
%%%
tag := "evaluating-exercises"
file := "evaluating-exercises"
%%%

ما {term "value"}[قيم] {term "expression"}[التعابير] الآتية؟ احسبها يدويًا،
ثم أدخلها في Lean للتحقق من إجابتك.

 * {anchorTerm evalEx}`42 + 19`
 * {anchorTerm evalEx}`String.append "A" (String.append "B" "C")`
 * {anchorTerm evalEx}`String.append (String.append "A" "B") "C"`
 * {anchorTerm evalEx}`if 3 == 3 then 5 else 7`
 * {anchorTerm evalEx}`if 3 == 4 then "equal" else "not equal"`
