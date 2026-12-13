module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

example_module Examples.Intro

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"


#doc (Manual) "{term \"type\"}[الأنواع]" =>
%%%
tag := "getting-to-know-types"
file := "getting-to-know-types"
%%%

تصنّف {term "type"}[الأنواع] {term "program"}[البرامج] بحسب {term "value"}[القيم] التي يمكنها
حسابها. وتؤدّي {term "type"}[الأنواع] أدوارًا عدّة في {term "program"}[البرنامج]:

 1. فهي تتيح {term "compiler"}[للمترجم] أن يتّخذ قرارات بشأن {term "representation"}[تمثيل] {term "value"}[القيمة] في {term "memory"}[الذاكرة].

 2. وتساعد المبرمجين على إيصال مقاصدهم إلى غيرهم، إذ تكون بمثابة {term "specification"}[توصيف] خفيف لمدخلات {term "function"}[الدالة] ومخرجاتها.
    ويضمن {term "compiler"}[المترجم] أن يلتزم {term "program"}[البرنامج] بهذا {term "specification"}[التوصيف].

 3. وتمنع أخطاء محتملة متنوّعة، مثل جمع عدد إلى {term "string"}[سلسلة نصية]، فتقلّل بذلك عدد {term "testing"}[الاختبارات] التي يحتاج إليها {term "program"}[البرنامج].

 4. وتساعد {term "compiler"}[مترجم] Lean على أتمتة إنتاج {term "auxiliary code"}[شفرة مساعدة] تُغني عن كتابة {term "boilerplate"}[الشفرة المتكرّرة].

{term "type system"}[نظام الأنواع] في Lean غنيّ التعبير على نحو غير مألوف.
إذ يمكن {term "type"}[للأنواع] أن ترمّز {term "specification"}[توصيفات] قوية مثل «دالة {term "sorting"}[الفرز] هذه تُعيد {term "permutation"}[تبديلًا] لمدخلها»، و{term "specification"}[توصيفات] مرنة مثل «لهذه الدالة {term "return type"}[أنواع إرجاع] مختلفة بحسب قيمة {term "argument"}[وسيطها]».
بل يمكن استعمال {term "type system"}[نظام الأنواع] {term "logic"}[منطقًا] كاملًا لإثبات {term "theorem"}[المبرهنات] الرياضية.
غير أن هذه القدرة التعبيرية المتقدّمة لا تجعل {term "type"}[الأنواع] الأبسط غير ضرورية، وفهم هذه {term "type"}[الأنواع] الأبسط شرط مسبق لاستعمال الميزات الأكثر تقدّمًا.

:::paragraph
يجب أن يكون لكل {term "program"}[برنامج] في Lean {term "type"}[نوع]. وعلى وجه الخصوص، يجب أن يكون لكل
{term "expression"}[تعبير] {term "type"}[نوع] قبل أن يمكن {term "evaluation"}[تقييمه]. في
الأمثلة السابقة، استطاع Lean أن يكتشف {term "type"}[النوع] بنفسه، لكن
من الضروري أحيانًا تحديده. ويكون ذلك باستعمال {term "operator"}[مؤثّر]
{term "colon"}[النقطتين] داخل {term "parentheses"}[قوسين]:

```anchor onePlusTwoEval
#eval (1 + 2 : Nat)
```


هنا، {anchorName onePlusTwoEval}`Nat` هو {term "type"}[نوع] _{term "natural numbers"}[الأعداد الطبيعية]_ ، وهي {term "unsigned integer"}[أعداد صحيحة غير مؤشَّرة] ذات {term "arbitrary precision"}[دقة اعتباطية].
في Lean، {anchorName onePlusTwoEval}`Nat` هو {term "type"}[النوع] الافتراضي {term "literal"}[للقيم الحرفية] الصحيحة غير السالبة.
وهذا {term "type"}[النوع] الافتراضي ليس دائمًا الخيار الأفضل.
ففي C، تعاني {term "unsigned integer"}[الأعداد الصحيحة غير المؤشَّرة] من {term "underflow"}[طفح سفلي] فتصير أكبر الأعداد القابلة للتمثيل حين يكون ناتج {term "subtraction"}[الطرح] أصغر من الصفر.
أما {anchorName onePlusTwoEval}`Nat` فيمكنه تمثيل أعداد غير مؤشَّرة كبيرة كبرًا اعتباطيًا، فلا يوجد عدد أكبر يمكن الطفح إليه.
ولذلك يُعيد {term "subtraction"}[الطرح] على {anchorName onePlusTwoEval}`Nat` القيمة {anchorName Nat}`zero` حين يكون الجواب سالبًا لولا ذلك.
فمثلًا،

```anchor oneMinusTwoEval
#eval (1 - 2 : Nat)
```

تُقيَّم إلى {anchorInfo oneMinusTwoEval}`0` وليس إلى {lit}`-1`.
لاستعمال {term "type"}[نوع] يستطيع تمثيل {term "negative integer"}[الأعداد الصحيحة السالبة]، حدّده مباشرةً:

```anchor oneMinusTwoIntEval
#eval (1 - 2 : Int)
```

مع هذا {term "type"}[النوع]، تكون النتيجة {anchorInfo oneMinusTwoIntEval}`-1`، كما هو متوقّع.
:::

:::paragraph
للتحقّق من {term "type"}[نوع] {term "expression"}[تعبير] دون {term "evaluation"}[تقييمه]، استعمل {kw}`#check` بدلًا من {kw}`#eval`. فمثلًا:

```anchor oneMinusTwoIntType
#check (1 - 2 : Int)
```

يُبلغ عن {anchorInfo oneMinusTwoIntType}`1 - 2 : Int` دون إجراء {term "subtraction"}[الطرح] فعلًا.
:::

:::paragraph
حين يتعذّر إعطاء {term "program"}[برنامج] {term "type"}[نوعًا]، يُعيد كلٌّ من {kw}`#check` و {kw}`#eval` {term "error"}[خطأً]. فمثلًا:

```anchor stringAppendList
#check String.append ["hello", " "] "world"
```

يُخرج

```anchorError stringAppendList
Application type mismatch: The argument
  ["hello", " "]
has type
  List String
but is expected to have type
  String
in the application
  String.append ["hello", " "]
```

لأن {term "argument"}[الوسيط] الأول لـ {anchorName stringAppendList}`String.append` يُتوقَّع أن يكون {term "string"}[سلسلة نصية]، لكن أُعطيت بدلًا منه {term "list"}[قائمة] من {term "string"}[السلاسل النصية].
:::
