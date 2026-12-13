module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "FelineLib"

example_module Examples.Cat

#doc (Manual) "مثال تطبيقي: {lit}`cat`" =>
%%%
tag := "example-cat"
file := "example-cat"
%%%

تأخذ الأداة المعيارية {lit}`cat` في Unix عددًا من خيارات {term "command line"}[سطر الأوامر]، يليها صفر أو أكثر من {term "file"}[ملفات] {term "input"}[المُدخَل].
فإذا لم تُعطَ أي ملفات، أو إذا كان أحدها شَرطة ({lit}`-`)، فإنها تأخذ {term "standard input"}[الدخل القياسي] مُدخَلًا مقابلًا بدلًا من قراءة ملف.
وتُكتب محتويات المُدخَلات، واحدًا تلو الآخر، إلى {term "standard output"}[الخرج القياسي].
وإذا كان ملف مُدخَل محدَّد غير موجود، يُذكر ذلك على {term "standard error"}[الخطأ القياسي]، لكن {lit}`cat` تواصل {term "concatenation"}[وصل] المُدخَلات الباقية.
ويُرجَع {term "exit code"}[رمز خروج] غير صفري إذا كان أيٌّ من ملفات المُدخَل غير موجود.

يصف هذا القسم نسخة مبسّطة من {lit}`cat`، تُسمّى {lit}`feline`.
وعلى خلاف النسخ الشائعة الاستعمال من {lit}`cat`، ليس لـ {lit}`feline` خيارات سطر أوامر لميزات مثل ترقيم الأسطر، أو إظهار {term "character"}[المحارف] غير القابلة للطباعة، أو عرض نصّ المساعدة.
وفوق ذلك، لا تستطيع القراءة أكثر من مرة من دخل قياسي مرتبط بجهاز طرفية.

ولتحقيق أكبر فائدة من هذا القسم، تابِع بنفسك.
لا بأس بنسخ أمثلة الشفرة ولصقها، لكن الأفضل كتابتها يدويًا.
فهذا يسهّل تعلّم العملية الآلية لكتابة الشفرة، والتعافي من الأخطاء، وتفسير {term "feedback"}[التغذية الراجعة] من {term "compiler"}[المترجم].

# البداية
%%%
tag := "example-cat-start"
file := "example-cat-start"
%%%

الخطوة الأولى في {term "implementation"}[تنفيذ] {lit}`feline` إنشاء {term "package"}[حزمة] وتقرير طريقة تنظيم الشفرة.
وفي هذه الحالة، لأن البرنامج بسيط جدًا، ستوضع الشفرة كلها في {lit}`Main.lean`.
والخطوة الأولى تشغيل {lit}`lake new feline`.
حرِّر ملف Lake لحذف {term "library"}[المكتبة]، واحذف شفرة المكتبة المولَّدة والإشارة إليها من {lit}`Main.lean`.
وبعد ذلك، ينبغي أن يحتوي {lit}`lakefile.toml` على:

```plainFile "feline/1/lakefile.toml"
name = "feline"
version = "0.1.0"
defaultTargets = ["feline"]

[[lean_exe]]
name = "feline"
root = "Main"
```

وأن يحتوي {lit}`Main.lean` على شيء مثل:
```plainFile "feline/1/Main.lean"
def main : IO Unit :=
  IO.println s!"Hello, cats!"
```
أو يمكن بدلًا من ذلك تشغيل {lit}`lake new feline exe`، الذي يوجّه {lit}`lake` إلى استعمال قالب لا يتضمّن قسم مكتبة، فلا يلزم تحرير الملف.

تأكّد من إمكان {term "build (verb/noun)"}[بناء] الشفرة بتشغيل {command feline1 "feline/1"}`lake build`.


# وصل {term "stream"}[الدفوق]
%%%
tag := "example-cat-streams"
file := "example-cat-streams"
%%%

والآن بعد أن بُني الهيكل الأساسي للبرنامج، حان وقت كتابة الشفرة فعلًا.
فالتنفيذ السليم لـ {lit}`cat` يمكن استعماله مع {term "stream"}[دفوق] IO لانهائية، مثل {lit}`/dev/random`، مما يعني أنه لا يستطيع قراءة مُدخَله إلى {term "memory"}[الذاكرة] قبل إخراجه.
وفوق ذلك، لا ينبغي أن يعمل {term "character"}[محرفًا] محرفًا، لأن هذا يؤدّي إلى أداء بطيء بطئًا محبطًا.
بل الأفضل قراءة كتل متّصلة من البيانات دفعةً واحدة، وتوجيه البيانات إلى الخرج القياسي كتلةً كتلة.

والخطوة الأولى تقرير حجم الكتلة التي تُقرأ.
وللتبسيط، يستعمل هذا التنفيذ كتلة متحفّظة حجمها 20 كيلوبايت.
و {anchorName bufsize}`USize` يناظر {c}`size_t` في C، فهو نوع {term "unsigned integer"}[أعداد صحيحة غير مؤشَّرة] كبير بما يكفي لتمثيل كل أحجام {term "array"}[المصفوفات] الصالحة.
```module (anchor:=bufsize)
def bufsize : USize := 20 * 1024
```


## {term "stream"}[الدفوق]
%%%
tag := "streams"
file := "streams"
%%%

يقوم بالعمل الرئيسي في {lit}`feline` {anchorName dump}`dump`، التي تقرأ المُدخَل كتلةً كتلة، وتفرغ النتيجة إلى الخرج القياسي، حتى تبلغ نهاية المُدخَل.
ويُشار إلى نهاية المُدخَل بأن تُرجع {anchorName dump}`read` {term "array"}[مصفوفة] {term "byte"}[بايتات] فارغة:
```module (anchor:=dump)
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    let stdout ← IO.getStdout
    stdout.write buf
    dump stream
```

يُصرَّح بالدالة {anchorName dump}`dump` على أنها {anchorTerm dump}`partial`، لأنها تستدعي نفسها عوديًا على مُدخَل ليس أصغر مباشرةً من وسيط.
وحين يُصرَّح بأن دالة {term "partial function"}[جزئية]، لا يطلب Lean {term "proof"}[برهانًا] على أنها تنتهي.
لكن من ناحية أخرى، الدوال الجزئية أقلّ طواعية بكثير لبراهين {term "correctness"}[الصحة]، لأن السماح {term "infinite loop"}[بالحلقات اللانهائية] في {term "logic"}[منطق] Lean سيجعله غير {term "soundness"}[سليم].
غير أنه لا توجد طريقة لبرهنة أن {anchorName dump}`dump` تنتهي، لأن المُدخَل اللانهائي (كالآتي من {lit}`/dev/random`) سيعني أنها في الواقع لا تنتهي.
وفي حالات كهذه، لا بديل عن التصريح بأن الدالة {anchorTerm dump}`partial`.

يمثّل النوع {anchorName dump}`IO.FS.Stream` {term "stream"}[دفقًا] من دفوق POSIX.
وخلف الكواليس، يُمثَّل {term "structure"}[بنيةً] لها {term "field"}[حقل] لكل عملية من عمليات دفوق POSIX.
وتُمثَّل كل عملية {term "IO action"}[بإجراء] IO يوفّر العملية المقابلة:

```anchor Stream (module := Examples.Cat)
structure Stream where
  flush   : IO Unit
  read    : USize → IO ByteArray
  write   : ByteArray → IO Unit
  getLine : IO String
  putStr  : String → IO Unit
  isTty   : BaseIO Bool
```

والنوع {anchorName Stream (module:=Examples.Cat)}`BaseIO` صيغة من {anchorName Stream (module:=Examples.Cat)}`IO` تستبعد أخطاء {term "runtime"}[وقت التنفيذ].
ويتضمّن مترجم Lean إجراءات {anchorName Stream (module:=Examples.Cat)}`IO` (مثل {anchorName dump}`IO.getStdout`، التي تُستدعى في {anchorName dump}`dump`) للحصول على دفوق تمثّل الدخل القياسي والخرج القياسي والخطأ القياسي.
وهي إجراءات {anchorName Stream (module:=Examples.Cat)}`IO` لا تعريفات عادية لأن Lean يسمح باستبدال دفوق POSIX المعيارية هذه في عملية ما، مما يسهّل أمورًا مثل التقاط مُخرَجات برنامج في سلسلة نصية بكتابة {anchorName dump}`IO.FS.Stream` مخصّص.

و{term "control flow"}[مجرى التحكّم] في {anchorName dump}`dump` هو في جوهره حلقة {lit}`while`.
فحين تُستدعى {anchorName dump}`dump`، إذا كان الدفق قد بلغ نهاية الملف، فإن {anchorTerm dump}`pure ()` تُنهي الدالة بإرجاع {term "constructor"}[مُنشئ] {anchorName dump}`Unit`.
وإذا لم يبلغ الدفق نهاية الملف بعد، تُقرأ كتلة واحدة، وتُكتب محتوياتها إلى {anchorName dump}`stdout`، ثم تستدعي {anchorName dump}`dump` نفسها مباشرةً.
وتستمرّ {term "recursive call"}[الاستدعاءات العودية] حتى تُرجع {anchorTerm dump}`stream.read` مصفوفة بايتات فارغة، مما يدلّ على نهاية الملف.

وحين يظهر {term "expression"}[تعبير] {kw}`if` {term "statement (programming)"}[تعليمةً] في {kw}`do`، كما في {anchorName dump}`dump`، يُزوَّد كل {term "branch"}[فرع] من {kw}`if` ضمنيًا بـ {kw}`do`.
بعبارة أخرى، تُعامَل سلسلة الخطوات التي تلي {kw}`else` على أنها سلسلة من إجراءات {anchorName dump}`IO` يجب تنفيذها، تمامًا كما لو كان في بدايتها {kw}`do`.
والأسماء المُدخَلة بـ {kw}`let` في فروع {kw}`if` مرئية في فروعها فقط، وليست في {term "scope"}[النطاق] خارج {kw}`if`.

ولا خطر من نفاد مساحة {term "stack"}[المكدّس] عند استدعاء {anchorName dump}`dump` لأن الاستدعاء العودي يحدث في آخر خطوة من الدالة تمامًا، وتُرجَع نتيجته مباشرةً بدلًا من معالجتها أو الحساب بها.
ويُسمّى هذا النوع من العودية _{term "tail recursion"}[العودية الذيلية]_ (tail recursion)، ويُشرح بمزيد من التفصيل {ref "tail-recursion"}[لاحقًا في هذا الكتاب].
ولأن الشفرة المترجَمة لا تحتاج إلى الاحتفاظ بأي {term "state"}[حالة]، يستطيع مترجم Lean ترجمة الاستدعاء العودي إلى قفزة.

ولو كانت {lit}`feline` تكتفي بإعادة توجيه الدخل القياسي إلى الخرج القياسي، لكفت {anchorName dump}`dump`.
لكنها تحتاج أيضًا إلى القدرة على فتح الملفات المعطاة {term "command-line argument"}[وسائطَ في سطر الأوامر] وإخراج محتوياتها.
فحين يكون وسيطها اسم ملف موجود، تُرجع {anchorName fileStream}`fileStream` دفقًا يقرأ محتويات الملف.
وحين لا يكون الوسيط ملفًا، تُخرج {anchorName fileStream}`fileStream` خطأً وتُرجع {anchorName fileStream}`none`.
```module (anchor:=fileStream)
def fileStream (filename : System.FilePath) : IO (Option IO.FS.Stream) := do
  let fileExists ← filename.pathExists
  if not fileExists then
    let stderr ← IO.getStderr
    stderr.putStrLn s!"File not found: {filename}"
    pure none
  else
    let handle ← IO.FS.Handle.mk filename IO.FS.Mode.read
    pure (some (IO.FS.Stream.ofHandle handle))
```

يتمّ فتح ملف بوصفه دفقًا في خطوتين.
أولًا، يُنشأ {term "file handle"}[مقبض ملف] بفتح الملف في وضع القراءة.
ومقبض الملف في Lean يتتبّع {term "file descriptor"}[واصف ملف] أساسيًا.
وحين لا تبقى أي {term "reference"}[مراجع] إلى قيمة مقبض الملف، يغلق مُنهٍ (finalizer) واصف الملف.
ثانيًا، يُعطى مقبض الملف {term "interface"}[الواجهة] نفسها التي لدفق POSIX باستعمال {anchorName fileStream}`IO.FS.Stream.ofHandle`، التي تملأ كل حقل من حقول البنية {anchorName Names}`Stream` بإجراء {anchorName fileStream}`IO` المقابل الذي يعمل على مقابض الملفات.

## معالجة {term "input"}[المُدخَل]
%%%
tag := "handling-input"
file := "handling-input"
%%%

الحلقة الرئيسية في {lit}`feline` دالة أخرى {term "tail recursion"}[عودية ذيليًا]، تُسمّى {anchorName process}`process`.
ولكي تُرجع {term "exit code"}[رمز خروج] غير صفري إذا تعذّرت قراءة أيٍّ من المُدخَلات، تأخذ {anchorName process}`process` {term "argument"}[وسيطًا] {anchorName process}`exitCode` يمثّل رمز الخروج الحالي للبرنامج كله.
وإضافةً إلى ذلك، تأخذ {term "list"}[قائمة] بملفات المُدخَل التي يجب معالجتها.
```module (anchor:=process)
def process (exitCode : UInt32) (args : List String) : IO UInt32 := do
  match args with
  | [] => pure exitCode
  | "-" :: args =>
    let stdin ← IO.getStdin
    dump stdin
    process exitCode args
  | filename :: args =>
    let stream ← fileStream ⟨filename⟩
    match stream with
    | none =>
      process 1 args
    | some stream =>
      dump stream
      process exitCode args
```

وكما في {kw}`if`، يُزوَّد كل {term "branch"}[فرع] من {kw}`match` مستعمل {term "statement (programming)"}[تعليمةً] في {kw}`do` ضمنيًا بـ {kw}`do` خاص به.

ثمة ثلاثة احتمالات.
أحدها ألّا تبقى ملفات أخرى لمعالجتها، وفي هذه الحالة تُرجع {anchorName process}`process` رمز الخطأ دون تغيير.
والآخر أن يكون اسم الملف المحدَّد {anchorTerm process}`"-"`، وفي هذه الحالة تفرغ {anchorName process}`process` محتويات الدخل القياسي ثم تعالج أسماء الملفات الباقية.
والاحتمال الأخير أن يكون قد حُدِّد اسم ملف فعلي.
وفي هذه الحالة، تُستعمل {anchorName process}`fileStream` لمحاولة فتح الملف دفقًا من دفوق POSIX.
ويُحاط وسيطها بـ {lit}`⟨ ... ⟩` لأن {anchorName Names}`FilePath` {term "structure"}[بنية] ذات حقل واحد يحتوي على سلسلة نصية.
فإذا تعذّر فتح الملف، يُتخطّى، ويجعل {term "recursive call"}[الاستدعاء العودي] لـ {anchorName process}`process` رمز الخروج {anchorTerm process}`1`.
وإن أمكن فتحه، يُفرَغ، ويُبقي الاستدعاء العودي لـ {anchorName process}`process` رمز الخروج دون تغيير.

لا يلزم وسم {anchorName process}`process` بـ {kw}`partial` لأنها {term "structural recursion"}[عودية بنيويًا].
فكل استدعاء عودي يُعطى {term "tail (of list)"}[ذيل] قائمة المُدخَل، وكل قوائم Lean منتهية.
لذا لا تُدخل {anchorName process}`process` أي عدم {term "termination"}[انتهاء].

## الدالة الرئيسية
%%%
tag := "example-cat-main"
file := "example-cat-main"
%%%

الخطوة الأخيرة كتابة الإجراء {anchorName main}`main`.
وعلى خلاف الأمثلة السابقة، {anchorName main}`main` في {lit}`feline` {term "function"}[دالة].
ففي Lean، يمكن أن يكون لـ {anchorName main}`main` أحد ثلاثة أنواع:
 * {anchorTerm Names}`main : IO Unit` يقابل البرامج التي لا تستطيع قراءة {term "command-line argument"}[وسائط سطر الأوامر] وتدلّ دائمًا على النجاح برمز الخروج {anchorTerm Names}`0`،
 * {anchorTerm Names}`main : IO UInt32` يقابل {c}`int main(void)` في C، للبرامج التي لا وسائط لها وتُرجع رموز خروج، و
 * {anchorTerm Names}`main : List String → IO UInt32` يقابل {c}`int main(int argc, char **argv)` في C، للبرامج التي تأخذ وسائط وتدلّ على النجاح أو الفشل.

فإذا لم تُعطَ أي وسائط، ينبغي أن تقرأ {lit}`feline` من الدخل القياسي كما لو استُدعيت بوسيط واحد {anchorTerm main}`"-"`.
وإلا، فينبغي معالجة الوسائط واحدًا تلو الآخر.
```module (anchor:=main)
def main (args : List String) : IO UInt32 :=
  match args with
  | [] => process 0 ["-"]
  | _ =>  process 0 args
```

# مياو!
%%%
tag := "example-cat-running"
file := "example-cat-running"
%%%

:::paragraph
للتحقّق مما إذا كانت {lit}`feline` تعمل، الخطوة الأولى بناؤها بـ {command feline2 "feline/2"}`lake build`.
أولًا، حين تُستدعى دون وسائط، ينبغي أن تُخرج ما تتلقّاه من الدخل القياسي.
تحقّق من أن
```command feline2 "feline/2" (shell := true)
echo "It works!" | lake exe feline
```
يُخرج {commandOut feline2}`echo "It works!" | lake exe feline`.
:::

:::paragraph
ثانيًا، حين تُستدعى مع ملفات وسائطَ، ينبغي أن تطبعها.
فإذا كان الملف {lit}`test1.txt` يحتوي على
```plainFile "feline/2/test1.txt"
It's time to find a warm spot
```

و {lit}`test2.txt` يحتوي على
```plainFile "feline/2/test2.txt"
and curl up!
```

فإن الأمر

{command feline2 "feline/2" "lake exe feline test1.txt test2.txt"}

ينبغي أن يُخرج
```commandOut feline2 "lake exe feline test1.txt test2.txt"
It's time to find a warm spot
and curl up!
```
:::

وأخيرًا، ينبغي معالجة الوسيط {lit}`-` معالجة ملائمة.
```command feline2 "feline/2" (shell := true)
echo "and purr" | lake exe feline test1.txt - test2.txt
```

ينبغي أن يعطي
```commandOut feline2 "echo \"and purr\" | lake exe feline test1.txt - test2.txt"
It's time to find a warm spot
and purr
and curl up!
```


# تمرين
%%%
tag := "example-cat-exercise"
file := "example-cat-exercise"
%%%

وسِّع {lit}`feline` بدعم لمعلومات الاستعمال.
ينبغي أن تقبل النسخة الموسَّعة {term "command-line argument"}[وسيط سطر الأوامر] {lit}`--help` الذي يؤدّي إلى كتابة توثيق عن خيارات سطر الأوامر المتاحة إلى {term "standard output"}[الخرج القياسي].
