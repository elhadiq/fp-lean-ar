module
public import VersoManual
import FPLean.Examples



open Verso.Genre Manual
open Verso Code External

open FPLean
example_module Examples.Strings

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Strings"

#doc (Manual) "{term \"character\"}[المحارف] و{term \"string\"}[السلاسل النصية] و{term \"slice\"}[الشرائح]" =>
%%%
tag := "chars-strings-slices"
file := "chars-strings-slices"
%%%

في Lean، تحتوي {term "string"}[السلاسل النصية] على نصّ {term "unicode"}[بنظام الترميز الموحّد] (Unicode).
وبالتحديد، هي متتاليات من {term "character"}[المحارف]، و{term "character"}[المحارف] {term "code point"}[نقاط رموز] في Unicode.
تُكتب {term "string"}[السلاسل النصية] بين {term "double quotes"}[علامتي تنصيص مزدوجتين]، ويُكتب كل {term "character"}[محرف] منفرد بين {term "single quotes"}[علامتي تنصيص مفردتين].
{term "type"}[ونوع] {term "string"}[السلاسل النصية] هو {anchorName names}`String`، ونوع {term "character"}[المحارف] هو {anchorName names}`Char`.

:::paragraph
يمكن {term "append"}[وصل] {term "string"}[السلاسل النصية] {term "operator"}[بالمؤثِّر] {anchorTerm helloWorld}`++`:
```anchor helloWorld
#eval "Hello, " ++ "world"
```
```anchorInfo helloWorld
"Hello, world"
```

ويمكن إضافة {term "character"}[محرف] إلى نهاية {term "string"}[سلسلة نصية] باستعمال {anchorName pushExplicit}`String.push`:
```anchor pushExplicit
#eval String.push "Hello" '!'
```
```anchorInfo pushExplicit
"Hello!"
```

ويمكن أيضًا استدعاء هذه {term "function"}[الدالة] {ref "behind-the-scenes"}[بالتدوين النقطي] المستعمل مع {term "accessor function"}[دوال الوصول] في {term "structure"}[البنى]:
```anchor push
#eval "Hello".push '!'
```
```anchorInfo push
"Hello!"
```
:::


# {term "slice"}[الشرائح]
%%%
tag := "string-slices"
file := "string-slices"
%%%

تُمثَّل {term "string"}[السلاسل النصية] {term "encoding"}[بترميزها] UTF-8 على شكل {term "array"}[مصفوفة] من {term "byte"}[البايتات] مقرونة بعدد {term "character"}[المحارف] {term "cache"}[مخزَّنًا مؤقتًا].
وهذا يعني أن حذف {term "character"}[محرف] واحد فقط من {term "string"}[سلسلة نصية] قد يؤدّي إلى نسخ المحارف الباقية إلى سلسلة نصية جديدة.

ولإتاحة كتابة شفرة معالجة {term "string"}[السلاسل النصية] من قطع صغيرة قابلة للتركيب، تُرجع عمليات كثيرة على السلاسل النصية {deftech (key := "string slices")}_شرائح السلاسل النصية_ (string slices)، وهي مناطق من سلسلة نصية أخرى.
و{term "type"}[نوع] شرائح السلاسل النصية هو {anchorName names}`String.Slice`.
تحتوي {term "slice"}[الشريحة] على {term "reference"}[مرجع] إلى {term "string"}[سلسلة نصية] مع موضعَي بداية الشريحة ونهايتها، ويمكن لعدّة شرائح أن تتشارك السلسلة النصية نفسها.
والعمليات مثل حذف {term "prefix"}[السوابق] من السلاسل النصية تُرجع {term "slice"}[شرائح] بدلًا من {term "memory allocation"}[حجز] سلاسل نصية جديدة، كما أن أجزاء كبيرة من {term "API"}[واجهة برمجة التطبيقات] الخاصة بالسلاسل النصية منفَّذة للشرائح أيضًا.

ومن العمليات التي تُرجع {term "slice"}[شرائح] {anchorName names}`String.trimAscii`، التي تُرجع شريحة تحذف محارف المسافة والجدولة والسطر الجديد و{term "carriage return"}[الرجوع إلى بداية السطر] من أول السلسلة النصية وآخرها؛ و {anchorName names}`String.drop` و {anchorName names}`String.dropEnd`، اللتان تحذفان العدد المحدَّد من {term "character"}[المحارف] من بداية السلسلة النصية أو نهايتها؛ و {anchorName names}`String.dropWhile` و {anchorName names}`String.dropEndWhile`، اللتان تحذفان على الترتيب كل المحارف المطابِقة {term "pattern"}[لنمط] من بداية السلسلة النصية أو نهايتها.
و{term "pattern"}[الأنماط] المستعملة للبحث في السلاسل النصية مختلفة عن تلك المستعملة في {ref "pattern-matching"}[مطابقة الأنماط]؛ ففي واجهة برمجة التطبيقات الخاصة بالسلاسل النصية، هي {term "argument"}[وسائط] {term "function"}[دوال] تحدّد {term "character"}[المحارف] أو {term "substring"}[السلاسل الفرعية] المعيّنة المراد مطابقتها.
وتتضمّن واجهة برمجة التطبيقات الخاصة بشرائح السلاسل النصية أيضًا كل دوال السلاسل النصية التي تُنتج شرائح، مما يتيح كتابة معالجات السلاسل النصية سلسلةً من الخطوات التدريجية دون المخاطرة بنسخ سلاسل نصية وسيطة.

:::paragraph
تحذف هذه الشفرة {term "character"}[محارف] من بداية {term "string"}[سلسلة نصية] ونهايتها دون {term "memory allocation"}[حجز] سلسلة نصية وسيطة:
```anchor copy
#eval (("small tortoiseshell".drop 6).dropEnd 5).copy
```
```anchorInfo copy
"tortoise"
```
تُرجع {term "function"}[الدالة] {anchorName names}`String.Slice.copy` نسخة من منطقة السلسلة النصية الأساسية التي تدلّ عليها {term "slice"}[الشريحة].
ويُرجع الاستدعاء الأول لـ {anchorName names}`String.drop` شريحة، ويُرجع استدعاء {anchorName names}`String.Slice.dropEnd` شريحة معدَّلة.
ثم يُنشئ الاستدعاء الأخير لـ {anchorName copy}`copy` سلسلة نصية من جديد.
:::

وعلى خلاف {term "string"}[السلاسل النصية]، لا تخزّن {term "slice"}[الشرائح] عدد {term "character"}[المحارف] {term "cache"}[تخزينًا مؤقتًا].
ولأن {term "encoding"}[ترميز] UTF-8 للمحرف قد يشغل عدّة {term "byte"}[بايتات]، فلا توجد طريقة فعّالة لمعرفة {term "length"}[طول] شريحة سلسلة نصية.
لكن يمكن التحقّق مما إذا كانت فارغة باستعمال {anchorName names}`String.Slice.isEmpty`.

# المطابقة
%%%
tag := "string-matching"
file := "string-matching"
%%%


{term "function"}[الدوال] التي تطابق أجزاء من {term "string"}[السلاسل النصية]، مثل {anchorName names}`String.dropWhile` و {anchorName names}`String.dropEndWhile`، {term "overloading"}[محمَّلة تحميلًا زائدًا].
فيمكن استدعاؤها مع _{term "pattern"}[أنماط]_ مختلفة متنوّعة، يطابق كلٌّ منها {term "substring"}[السلاسل الفرعية] بطريقته الخاصة.

:::paragraph
يمكن أن يكون {term "pattern"}[النمط] {term "character"}[محرفًا]، وفي هذه الحالة تُحذف تتابعات هذا المحرف:
```anchor dropEndWhileChar
#eval "red admiral".dropEndWhile 'l'
```
```anchorInfo dropEndWhileChar
red admira
```
لا يظهر {term "output"}[المُخرَج] بين علامتي تنصيص لأنه {term "slice"}[شريحة] سلسلة نصية، وشرائح السلاسل النصية تُعرض دون علامات تنصيص حولها.
ويمكن أن يكون {term "pattern"}[النمط] أيضًا {term "string"}[سلسلة نصية]، وفي هذه الحالة تُحذف تتابعات السلسلة النصية الكاملة:
```anchor dropWhileString
#eval "the the butterfly".dropWhile "the "
```
```anchorInfo dropWhileString
butterfly
```
أما المطابقات غير الكاملة فلا تُحذف:
```anchor dropWhileString2
#eval ("a gray grayling".drop 2).dropWhile "gray "
```
```anchorInfo dropWhileString2
grayling
```
ويمكن أن يكون {term "pattern"}[النمط] أيضًا {term "function"}[دالة] تُرجع {anchorName names}`true` أو {anchorName names}`false`.
وتُحذف {term "character"}[المحارف] إلى أن تُرجع الدالة {anchorName names}`false`.
وتُحوَّل {term "slice"}[الشريحة] هنا إلى سلسلة نصية لتوضيح أن المسافة في آخرها باقية:
```anchor dropEndWhileFun
#eval ("red admiral".dropEndWhile Char.isAlpha).copy
```
```anchorInfo dropEndWhileFun
"red "
```
:::


# رسائل قد تصادفها
%%%
tag := "string-messages-you-may-meet"
file := "string-messages-you-may-meet"
%%%

دوال مطابقة {term "string"}[السلاسل النصية] {term "overloading"}[المحمَّلة تحميلًا زائدًا] منفَّذة بميزات يشرحها الكتاب لاحقًا، هي {ref "type-classes"}[فئات الأنواع] و{ref "dependent-types"}[الأنواع المعتمدة].
وثمة {term "error message"}[رسالتا خطأ] على وجه الخصوص من المفيد تعلّم قراءتهما قبل التعرّف على هاتين الميزتين في Lean.

:::paragraph
استدعاء الدوال دون {term "pattern"}[نمط] يؤدّي إلى خطأ:
```anchor dropEndWhileNoArg
#eval "red admiral".dropEndWhile
```
```anchorError dropEndWhileNoArg
don't know how to synthesize implicit argument `ρ`
  @String.dropEndWhile ?m.2 "red admiral"
context:
⊢ Type
```
يقول هذا الخطأ إن Lean لا يستطيع تحديد {term "type"}[نوع] {term "pattern"}[النمط] الذي يستعمله، لأنه لم يُعطَ أي نمط.
ويمكن إصلاحه بإعطاء نمط.
:::


:::paragraph
وحين تُستدعى الدوال مع {term "argument"}[وسيط] ليس نمطًا صالحًا، يقع خطأ في {term "compile time"}[وقت الترجمة]:
```anchor dropEndWhileListArg
#eval "12345abcde".dropEndWhile [12]
```
```anchorError dropEndWhileListArg
failed to synthesize instance of type class
  String.Slice.Pattern.BackwardPattern [12]

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```
تعني {term "error message"}[رسالة الخطأ] هذه أن {anchorName names}`String.dropEndWhile` غير {term "overloading"}[محمَّلة تحميلًا زائدًا] للنمط {anchorTerm dropEndWhileListArg}`[12]`.
ويمكن إصلاحه بإعطاء نمط ذي معنى، مثل {term "function"}[دالة] أو {term "character"}[محرف] أو {term "string"}[سلسلة نصية].
:::
