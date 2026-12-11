module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "تقييم التعابير" =>
%%%
tag := "evaluating"
file := "evaluating"
%%%


أهم ما ينبغي أن يفهمه المبرمج الذي يتعلّم Lean هو كيفية عمل التقييم.
التقييم هو عملية إيجاد قيمة تعبير ما، تمامًا كما نفعل في الحساب.
فمثلًا، قيمة $`15 - 6` هي $`9` وقيمة $`2 × (3 + 1)` هي $`8`.
لإيجاد قيمة التعبير الأخير، نستبدل أولًا $`4` بالتعبير $`3 + 1` فنحصل على $`2 × 4` الذي يمكن اختزاله بدوره إلى $`8`.
تحتوي التعابير الرياضية أحيانًا على متغيّرات: لا يمكن حساب قيمة $`x + 1` حتى نعرف قيمة $`x` أولًا.
البرامج في Lean تعابير قبل كل شيء، والطريقة الأساسية للتفكير في الحوسبة هي تقييم التعابير لإيجاد قيمها.

معظم لغات البرمجة لغات _أمرية_ ، إذ يتكوّن البرنامج من سلسلة من التعليمات التي يجب تنفيذها للوصول إلى نتيجة البرنامج.
يمكن للبرامج الوصول إلى ذاكرة قابلة للتغيير، ولذلك قد تتغيّر القيمة التي يشير إليها متغيّر ما مع مرور الوقت.
وإضافةً إلى الحالة القابلة للتغيير، قد تكون للبرامج آثار جانبية أخرى، مثل حذف الملفات، وإنشاء اتصالات شبكية صادرة،
ورمي الاستثناءات أو التقاطها، وقراءة البيانات من قاعدة بيانات.
«الآثار الجانبية» هي في جوهرها تسمية جامعة لكل ما قد يحدث في برنامج ما ولا يتبع نموذج تقييم التعابير الرياضية.

أما في Lean، فتعمل البرامج بالطريقة نفسها التي تعمل بها التعابير الرياضية.
متى أُعطي المتغيّر قيمةً فلا يمكن إسناد قيمة جديدة إليه. ولا يمكن أن يكون لتقييم تعبير ما آثار جانبية.
إذا كان لتعبيرين القيمة نفسها، فإن استبدال أحدهما بالآخر لن يجعل البرنامج يحسب نتيجة مختلفة.
لا يعني هذا أنه لا يمكن استعمال Lean لكتابة {lit}`Hello, world!` على الطرفية، لكن إجراء عمليات الإدخال والإخراج ليس جزءًا أساسيًا من تجربة استعمال Lean بالمعنى نفسه.
لهذا يركّز هذا الفصل على كيفية تقييم التعابير تفاعليًا في Lean، بينما يشرح الفصل التالي كيفية كتابة البرنامج {lit}`Hello, world!` وترجمته وتشغيله.

:::paragraph
لكي تطلب من Lean تقييم تعبير ما، اكتب {kw}`#eval` قبله في المحرّر، فيعرض لك النتيجة.
تظهر النتيجة عادةً بوضع المؤشّر أو سهم الفأرة فوق {kw}`#eval`.
فمثلًا،

```anchor threeEval
#eval 1 + 2
```

يعطي القيمة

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

يعطي القيمة {anchorInfo orderOfOperations}`11` وليس {anchorInfo orderOfOperationsWrong}`15`.

:::

:::paragraph
يستعمل الترميز الرياضي المعتاد ومعظم لغات البرمجة الأقواس (مثل {lit}`f(x)`) لتطبيق دالة على وسائطها، أما Lean فيكتب الدالة بجوار وسائطها فحسب (مثل {lit}`f x`).
تطبيق الدوال من أكثر العمليات شيوعًا، ولذلك يحسن أن تكون كتابته موجزة.
فبدلًا من كتابة

```
#eval String.append("Hello, ", "Lean!")
```

لحساب {anchorInfo stringAppendHello}`"Hello, Lean!"`، نكتب

```anchor stringAppendHello
#eval String.append "Hello, " "Lean!"
```

حيث يُكتب وسيطا الدالة بجوارها ببساطة، تفصل بينها مسافات.
:::


:::paragraph
كما تستلزم قواعد ترتيب العمليات في الحساب وضع أقواس في التعبير {anchorTerm orderOfOperationsWrong}`(1 + 2) * 5`، فإن الأقواس ضرورية أيضًا حين يُحسب وسيط دالةٍ باستدعاء دالة أخرى.
فمثلًا، الأقواس مطلوبة في

```anchor stringAppendNested
#eval String.append "great " (String.append "oak " "tree")
```

لأنه من دونها سيُفسَّر {moduleTerm (anchor := stringAppendNested)}`String.append` الثاني على أنه وسيط للأول، لا على أنه دالة تُمرَّر إليها {moduleTerm (anchor := stringAppendNested)}`"oak "` و {moduleTerm (anchor := stringAppendNested)}`"tree"` وسيطين.
يجب إيجاد قيمة الاستدعاء الداخلي {anchorTerm stringAppendNested}`String.append` أولًا، ثم يمكن إلحاقها بالسلسلة {moduleTerm (anchor := stringAppendNested)}`"great "`، فنحصل على القيمة النهائية {anchorInfo stringAppendNested}`"great oak tree"`.
:::

:::paragraph
في اللغات الأمرية غالبًا نوعان من البنى الشرطية: _تعليمة_ شرطية تحدّد التعليمات التي يجب تنفيذها بناءً على قيمة منطقية، و _تعبير_ شرطي يحدّد أيّ تعبيرين يجب تقييمه بناءً على قيمة منطقية.
ففي C و C++ مثلًا، تُكتب التعليمة الشرطية باستعمال {c}`if` و {c}`else`، بينما يُكتب التعبير الشرطي بمؤثّر ثلاثي يفصل فيه {c}`?` و {c}`:` بين الشرط والفرعين.
وفي Python، تبدأ التعليمة الشرطية بالكلمة {python}`if`، بينما يضع التعبير الشرطي {python}`if` في الوسط.
ولأن Lean لغة دالية قائمة على التعابير، فليس فيها تعليمات شرطية، بل تعابير شرطية فقط.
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
للاختصار، سنكتب أحيانًا سلسلة من خطوات التقييم كهذه وبينها أسهم:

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
إذا طلبت من Lean تقييم تطبيق دالة ينقصه وسيط، فستظهر رسالة خطأ.
وعلى وجه الخصوص، المثال

```anchor stringAppendReprFunction
#eval String.append "it is "
```

يعطي رسالة خطأ طويلة نوعًا ما:

```anchorError stringAppendReprFunction
Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  String → String
```

:::

تظهر هذه الرسالة لأن دوال Lean التي تُطبَّق على بعض وسائطها فقط تُرجع دوال جديدة تنتظر بقية الوسائط.
لا يستطيع Lean عرض الدوال للمستخدم، ولذلك يُرجع خطأً حين يُطلب منه ذلك.


# تمارين
%%%
tag := "evaluating-exercises"
file := "evaluating-exercises"
%%%

ما قيم التعابير الآتية؟ احسبها يدويًا،
ثم أدخلها في Lean للتحقق من إجابتك.

 * {anchorTerm evalEx}`42 + 19`
 * {anchorTerm evalEx}`String.append "A" (String.append "B" "C")`
 * {anchorTerm evalEx}`String.append (String.append "A" "B") "C"`
 * {anchorTerm evalEx}`if 3 == 3 then 5 else 7`
 * {anchorTerm evalEx}`if 3 == 4 then "equal" else "not equal"`
