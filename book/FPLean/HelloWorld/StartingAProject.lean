module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples/second-lake/greeting"
set_option verso.exampleModule "Main"

#doc (Manual) "بدء مشروع" =>
%%%
tag := "starting-a-project"
file := "starting-a-project"
%%%

كلما صار {term "program"}[البرنامج] المكتوب بـ Lean أكثر جدية، صار أسلوب عمل قائم على {term "compiler"}[مترجم] {term "ahead-of-time compilation"}[يترجم مسبقًا] وينتج {term "executable"}[ملفًا تنفيذيًا] أكثر جاذبية.
وكما في اللغات الأخرى، لدى Lean أدوات {term "build (verb/noun)"}[لبناء] {term "package"}[حزم] متعدّدة الملفات وإدارة {term "dependency"}[التبعيات].
وأداة البناء المعيارية في Lean تُسمّى Lake (اختصار “Lean Make”).
ويُضبط Lake عادةً بملف TOML يحدّد التبعيات تحديدًا تصريحيًا ويصف ما يجب بناؤه.
ولحالات الاستعمال المتقدّمة، يمكن أيضًا ضبط Lake بلغة Lean نفسها.

# الخطوات الأولى
%%%
tag := "lake-new"
file := "lake-new"
%%%


للبدء بمشروع يستعمل Lake، استعمل {term "command"}[الأمر] {command lake "first-lake"}`lake new greeting` في {term "directory"}[دليل] لا يحتوي مسبقًا على {term "file"}[ملف] أو دليل اسمه {lit}`greeting`.
فيُنشئ هذا دليلًا اسمه {lit}`greeting` يحتوي على الملفات الآتية:

 * {lit}`Main.lean` هو الملف الذي سيبحث فيه {term "compiler"}[مترجم] Lean عن الإجراء {lit}`main`.
 * {lit}`Greeting.lean` و {lit}`Greeting/Basic.lean` هما الهيكل الأولي {term "library"}[لمكتبة] داعمة للبرنامج.
 * {lit}`lakefile.toml` يحتوي على الإعدادات التي يحتاجها {lit}`lake` لبناء {term "application (software)"}[التطبيق].
 * {lit}`lean-toolchain` يحتوي على معرِّف للإصدار المحدَّد من Lean المستعمل في المشروع.

وإضافةً إلى ذلك، يهيّئ {lit}`lake new` المشروع {term "repository"}[مستودعًا] لـ Git ويضبط ملف {lit}`.gitignore` الخاص به لتجاهل نواتج البناء الوسيطة.
وعادةً، يكون معظم منطق التطبيق في مجموعة من {term "library"}[المكتبات] الخاصة بالبرنامج، بينما يحتوي {lit}`Main.lean` على {term "wrapper"}[غلاف] صغير حول هذه القطع يقوم بأمور مثل {term "parsing"}[تحليل] سطر الأوامر وتنفيذ المنطق المركزي للتطبيق.
ولإنشاء مشروع في دليل موجود مسبقًا، شغّل {lit}`lake init` بدلًا من {lit}`lake new`.

افتراضيًا، يحتوي ملف المكتبة {lit}`Greeting/Basic.lean` على {term "definition"}[تعريف] واحد:
```file lake "first-lake/greeting/Greeting/Basic.lean" "Greeting/Basic.lean"
def hello := "world"
```

ويستورد ملف المكتبة {lit}`Greeting.lean` الملفَّ {lit}`Greeting/Basic.lean`:
```file lake "first-lake/greeting/Greeting.lean" "Greeting.lean"
-- This module serves as the root of the `Greeting` library.
-- Import modules here that should be built as part of the library.
import Greeting.Basic
```

وهذا يعني أن كل ما هو معرَّف في {lit}`Greeting/Basic.lean` متاح أيضًا للملفات التي {term "import"}[تستورد] {lit}`Greeting.lean`.
وفي {term "statement (programming)"}[تعليمات] {kw}`import`، تُفسَّر النقاط على أنها {term "directory"}[أدلّة] على القرص.

ويحتوي الملف المصدري للبرنامج التنفيذي {lit}`Main.lean` على:
```file lake "first-lake/greeting/Main.lean" "Main.lean"
import Greeting

def main : IO Unit :=
  IO.println s!"Hello, {hello}!"
```

ولأن {lit}`Main.lean` يستورد {lit}`Greeting.lean` و {lit}`Greeting.lean` يستورد {lit}`Greeting/Basic.lean`، فإن تعريف {lit}`hello` متاح في {lit}`main`.

لبناء {term "package"}[الحزمة]، شغّل الأمر {command lake "first-lake/greeting"}`lake build`.
وبعد أن تمرّ عدد من أوامر البناء على الشاشة، يكون الملف الثنائي الناتج قد وُضع في {lit}`.lake/build/bin`.
وتشغيل {command lake "first-lake/greeting"}`./.lake/build/bin/greeting` يعطي {commandOut lake}`./.lake/build/bin/greeting`.
وبدلًا من تشغيل الملف الثنائي مباشرةً، يمكن استعمال الأمر {lit}`lake exe` لبناء الملف الثنائي إن لزم ثم تشغيله.
وتشغيل {command lake "first-lake/greeting"}`lake exe greeting` يعطي أيضًا {commandOut lake}`lake exe greeting`.


# ملفات Lake
%%%
tag := "lakefiles"
file := "lakefiles"
%%%

يصف {lit}`lakefile.toml` _{term "package"}[حزمة]_ (package)، وهي مجموعة متماسكة من شفرة Lean معدّة للتوزيع، تناظر حزمة {lit}`npm` أو {lit}`nuget` أو صندوق (crate) في Rust.
وقد تحتوي الحزمة على أي عدد من {term "library"}[المكتبات] أو البرامج التنفيذية.
ويصف [توثيق Lake](https://lean-lang.org/doc/reference/latest/find/?domain=Verso.Genre.Manual.section&name=lake-config-toml) الخيارات المتاحة في إعدادات Lake.
ويحتوي ملف {lit}`lakefile.toml` المولَّد على ما يأتي:
```file lake "first-lake/greeting/lakefile.toml" "lakefile.toml"
name = "greeting"
version = "0.1.0"
defaultTargets = ["greeting"]

[[lean_lib]]
name = "Greeting"

[[lean_exe]]
name = "greeting"
root = "Main"
```


تتألّف إعدادات Lake الأولية هذه من ثلاثة عناصر:
 * إعدادات _الحزمة_، في أعلى الملف،
 * {term "declaration"}[تصريح] _بمكتبة_، اسمها {lit}`Greeting`، و
 * _برنامج تنفيذي_، اسمه {lit}`greeting`.

وكل ملف إعدادات لـ Lake يحتوي على حزمة واحدة بالضبط، لكن على أي عدد من {term "dependency"}[التبعيات] أو المكتبات أو البرامج التنفيذية.
وبحسب {term "naming convention"}[الاصطلاح]، تبدأ أسماء الحزم والبرامج التنفيذية بحرف صغير، بينما تبدأ أسماء المكتبات بحرف كبير.
والتبعيات تصريحات بحزم Lean أخرى (إما محلية وإما من {term "repository"}[مستودعات] Git بعيدة)
وتتيح العناصر في ملف إعدادات Lake ضبط أمور مثل مواقع الملفات المصدرية، و{term "hierarchy"}[هرميات] {term "module"}[الوحدات]، ورايات {term "compiler"}[المترجم].
لكن عمومًا، القيم الافتراضية معقولة.
ويمكن لملفات إعدادات Lake المكتوبة بصيغة Lean أن تحتوي إضافةً إلى ذلك على _مكتبات خارجية_، وهي مكتبات غير مكتوبة بـ Lean تُربط ربطًا ساكنًا بالبرنامج التنفيذي الناتج، و_أهداف مخصّصة_، وهي أهداف بناء لا تندرج طبيعيًا في تصنيف المكتبة والبرنامج التنفيذي، و_نصوص برمجية_ (scripts)، وهي في جوهرها {term "IO action"}[إجراءات] {moduleName}`IO` (شبيهة بـ {moduleName}`main`)، لكن لها إضافةً إلى ذلك وصول إلى البيانات الوصفية لإعدادات الحزمة.

وتُسمّى المكتبات والبرامج التنفيذية والأهداف المخصّصة كلها _أهدافًا_ (targets).
وافتراضيًا، يبني {lit}`lake build` الأهداف المحدّدة في القائمة {lit}`defaultTargets`.
ولبناء هدف ليس من الأهداف الافتراضية، حدِّد اسم الهدف {term "argument"}[وسيطًا] بعد {lit}`lake build`.

# {term "library"}[المكتبات] و{term "import"}[الاستيراد]
%%%
tag := "libraries-and-imports"
file := "libraries-and-imports"
%%%

تتألّف {term "library"}[مكتبة] Lean من مجموعة من الملفات المصدرية منظّمة {term "hierarchy"}[هرميًا] يمكن {term "import"}[استيراد] الأسماء منها، وتُسمّى _{term "module"}[وحدات]_ (modules).
وافتراضيًا، للمكتبة ملف جذر واحد يطابق اسمها.
وفي هذه الحالة، ملف الجذر للمكتبة {lit}`Greeting` هو {lit}`Greeting.lean`.
والسطر الأول من {lit}`Main.lean`، وهو {moduleTerm}`import Greeting`، يجعل محتويات {lit}`Greeting.lean` متاحة في {lit}`Main.lean`.

ويمكن إضافة ملفات وحدات أخرى إلى المكتبة بإنشاء {term "directory"}[دليل] اسمه {lit}`Greeting` ووضعها فيه.
ويمكن استيراد هذه الأسماء بوضع نقطة مكان فاصل الأدلّة.
فمثلًا، إنشاء الملف {lit}`Greeting/Smile.lean` بالمحتوى:
```file lake "second-lake/greeting/Greeting/Smile.lean" "Greeting/Smile.lean"
def Expression.happy : String := "a big smile"
```

يعني أن {lit}`Main.lean` يستطيع استعمال التعريف كما يأتي:
```file lake "second-lake/greeting/Main.lean" "Main.lean"
import Greeting
import Greeting.Smile

open Expression

def main : IO Unit :=
  IO.println s!"Hello, {hello}, with {happy}!"
```


و{term "hierarchy"}[هرمية] أسماء {term "module"}[الوحدات] منفصلة عن هرمية {term "namespace"}[فضاءات الأسماء].
ففي Lean، الوحدات وحدات لتوزيع الشفرة، بينما فضاءات الأسماء وحدات لتنظيم الشفرة.
أي إن الأسماء المعرَّفة في الوحدة {lit}`Greeting.Smile` ليست تلقائيًا في فضاء أسماء مقابل {lit}`Greeting.Smile`.
وعلى وجه الخصوص، {moduleName (module:=Greeting.Smile) (show:=happy)}`Expression.happy` موجود في فضاء الأسماء {lit}`Expression`.
ويمكن للوحدات أن تضع الأسماء في أي فضاء أسماء تشاء، ويمكن للشفرة التي تستوردها أن تفتحه بـ {kw}`open` أو لا تفتحه.
فـ {kw}`import` يُستعمل لإتاحة محتويات ملف مصدري، بينما يتيح {kw}`open` أسماء من فضاء أسماء في السياق الحالي دون {term "prefix"}[سوابق].

والسطر {moduleTerm}`open Expression` يجعل الاسم {moduleName (module:=Greeting.Smile)}`Expression.happy` متاحًا باسم {moduleName}`happy` في {moduleName}`main`.
ويمكن أيضًا فتح فضاءات الأسماء _انتقائيًا_، فلا تُتاح إلا بعض أسمائها دون سوابق صريحة.
ويكون ذلك بكتابة الأسماء المطلوبة بين {term "parentheses"}[قوسين].
فمثلًا، {moduleTerm (module:=Aux)}`Nat.toFloat` يحوّل عددًا طبيعيًا إلى {moduleTerm (module:=Aux)}`Float`.
ويمكن إتاحته باسم {moduleName (module:=Aux)}`toFloat` باستعمال {moduleTerm (module:=Aux)}`open Nat (toFloat)`.
