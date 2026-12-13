module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "FelineLib"


#doc (Manual) "تسهيلات إضافية" =>
%%%
tag := "hello-world-conveniences"
file := "hello-world-conveniences"
%%%

# {term "nested action"}[الإجراءات المتداخلة]
%%%
tag := "nested-actions"
file := "nested-actions"
%%%

:::paragraph
تُظهر كثير من {term "function"}[الدوال] في {lit}`feline` نمطًا متكرّرًا تُعطى فيه نتيجة {term "IO action"}[إجراء] {anchorName dump}`IO` اسمًا، ثم تُستعمل فورًا ومرة واحدة فقط.
فمثلًا، في {moduleName}`dump`:
```anchor dump
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    let stdout ← IO.getStdout
    stdout.write buf
    dump stream
```

يظهر النمط في {moduleName (anchor:=stdoutBind)}`stdout`:
```anchor stdoutBind
    let stdout ← IO.getStdout
    stdout.write buf
```

وبالمثل، تحتوي {moduleName}`fileStream` على المقطع الآتي:
```anchor fileExistsBind
  let fileExists ← filename.pathExists
  if not fileExists then
```
:::

:::paragraph
حين {term "compilation"}[يترجم] Lean كتلة {moduleTerm}`do`، فإن {term "expression"}[التعابير] المؤلّفة من سهم متّجه إلى اليسار تحت {term "parentheses"}[قوسين] مباشرةً {term "lifting"}[تُرفع] إلى أقرب {moduleTerm}`do` محيطة، وتُربط نتائجها باسم فريد.
ويحلّ هذا الاسم الفريد محلّ موضع التعبير الأصلي.
وهذا يعني أنه يمكن أيضًا كتابة {moduleName (module := Examples.Cat)}`dump` كما يأتي:

```anchor dump (module:=Examples.Cat)
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    (← IO.getStdout).write buf
    dump stream
```

وتتجنّب هذه النسخة من {anchorName dump (module := Examples.Cat)}`dump` إدخال أسماء لا تُستعمل إلا مرة واحدة، مما قد يبسّط البرنامج كثيرًا.
وتُسمّى إجراءات {moduleName (module := Examples.Cat)}`IO` التي يرفعها Lean من سياق تعبير متداخل _{term "nested action"}[الإجراءات المتداخلة]_ (nested actions).
:::

:::paragraph
ويمكن تبسيط {moduleName (module := Examples.Cat)}`fileStream` بالتقنية نفسها:

```anchor fileStream (module := Examples.Cat)
def fileStream (filename : System.FilePath) : IO (Option IO.FS.Stream) := do
  if not (← filename.pathExists) then
    (← IO.getStderr).putStrLn s!"File not found: {filename}"
    pure none
  else
    let handle ← IO.FS.Handle.mk filename IO.FS.Mode.read
    pure (some (IO.FS.Stream.ofHandle handle))
```

وفي هذه الحالة، كان يمكن أيضًا التخلّص من الاسم المحلي {anchorName fileStream (module := Examples.Cat)}`handle` باستعمال {term "nested action"}[الإجراءات المتداخلة]، لكن التعبير الناتج كان سيكون طويلًا ومعقّدًا.
ومع أن استعمال الإجراءات المتداخلة كثيرًا ما يكون أسلوبًا جيدًا، فقد يظلّ من المفيد أحيانًا تسمية النتائج الوسيطة.
:::

لكن من المهم تذكّر أن {term "nested action"}[الإجراءات المتداخلة] ليست إلا {term "notation"}[ترميزًا] أقصر لإجراءات {moduleName (module := Examples.Cat)}`IO` تقع في كتلة {moduleTerm (module := Examples.Cat)}`do` محيطة.
فالآثار الجانبية المترتّبة على تنفيذها لا تزال تقع بالترتيب نفسه، و{term "execution"}[تنفيذ] {term "side effect"}[الآثار الجانبية] لا يتخلّل {term "evaluation"}[تقييم] التعابير.
لذلك، لا يمكن رفع الإجراءات المتداخلة من {term "branch"}[فروع] {kw}`if`.

ومثالًا على موضع قد يكون فيه هذا محيّرًا، لنأخذ التعريفات المساعدة الآتية التي تُرجع بيانات بعد أن تعلن للعالم أنها قد نُفِّذت:

```anchor getNumA (module := Examples.Cat)
def getNumA : IO Nat := do
  (← IO.getStdout).putStrLn "A"
  pure 5
```

```anchor getNumB (module := Examples.Cat)
def getNumB : IO Nat := do
  (← IO.getStdout).putStrLn "B"
  pure 7
```

والمقصود بهذه التعريفات أن تنوب عن شفرة {anchorName getNumB (module:=Examples.Cat)}`IO` أعقد قد {term "validation"}[تتحقّق من صحة] ما أدخله المستخدم، أو تقرأ {term "database"}[قاعدة بيانات]، أو تفتح {term "file"}[ملفًا].

والبرنامج الذي يطبع {moduleTerm (module := Examples.Cat)}`0` حين يكون العدد A خمسة، أو العدد B في غير ذلك، قد يُكتب كما يأتي:

```anchor testEffects (module := Examples.Cat)
def test : IO Unit := do
  let a : Nat := if (← getNumA) == 5 then 0 else (← getNumB)
  (← IO.getStdout).putStrLn s!"The answer is {a}"
```

وهذا البرنامج سيكون مكافئًا لـ:

```anchor testEffectsExpanded (module := Examples.Cat)
def test : IO Unit := do
  let x ← getNumA
  let y ← getNumB
  let a : Nat := if x == 5 then 0 else y
  (← IO.getStdout).putStrLn s!"The answer is {a}"
```

الذي يشغّل {moduleName (module := Examples.Cat)}`getNumB` سواء كانت نتيجة {moduleName (module := Examples.Cat)}`getNumA` تساوي {moduleTerm (module := Examples.Cat)}`5` أم لا.
ولمنع هذا الالتباس، لا يُسمح بالإجراءات المتداخلة في {kw}`if` ليس هو نفسه سطرًا في {moduleTerm (module := Examples.Cat)}`do`، فتظهر {term "error message"}[رسالة الخطأ] الآتية:

```anchorError testEffects (module := Examples.Cat)
Nested action `← getNumB` must be nested inside a `do` expression.
```


# تخطيطات مرنة لـ {lit}`do`
%%%
tag := "do-layout-syntax"
file := "do-layout-syntax"
%%%

في Lean، تعابير {moduleTerm (module := Examples.Cat)}`do` حسّاسة {term "whitespace"}[للفواصل].
فيُتوقَّع أن يبدأ كل إجراء {moduleName (module := Examples.Cat)}`IO` أو {term "binding"}[ربط] محلي في {moduleTerm (module := Examples.Cat)}`do` على سطر خاص به، وأن تكون {term "indentation"}[إزاحتها] كلها واحدة.
ويجب أن تُكتب كل استعمالات {moduleTerm (module := Examples.Cat)}`do` تقريبًا بهذه الطريقة.
لكن في بعض السياقات النادرة، قد يلزم التحكّم اليدوي في الفواصل والإزاحة، أو قد يكون من المريح وضع عدّة إجراءات صغيرة على سطر واحد.
وفي هذه الحالات، يمكن وضع {term "semicolon"}[فاصلة منقوطة] مكان الأسطر الجديدة، و{term "curly braces"}[أقواس معقوصة] مكان الإزاحة.

فمثلًا، كل البرامج الآتية متكافئة:

```anchor helloOne (module := Examples.Cat)
-- This version uses only whitespace-sensitive layout
def main : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout

  stdout.putStrLn "How would you like to be addressed?"
  let name := (← stdin.getLine).trimAscii
  stdout.putStrLn s!"Hello, {name}!"
```

```anchor helloTwo (module := Examples.Cat)
-- This version is as explicit as possible
def main : IO Unit := do {
  let stdin ← IO.getStdin;
  let stdout ← IO.getStdout;

  stdout.putStrLn "How would you like to be addressed?";
  let name := (← stdin.getLine).trimAscii;
  stdout.putStrLn s!"Hello, {name}!"
}
```

```anchor helloThree (module := Examples.Cat)
-- This version uses a semicolon to put two actions on the same line
def main : IO Unit := do
  let stdin ← IO.getStdin; let stdout ← IO.getStdout

  stdout.putStrLn "How would you like to be addressed?"
  let name := (← stdin.getLine).trimAscii
  stdout.putStrLn s!"Hello, {name}!"
```


وشفرة Lean المكتوبة بأسلوبها المعتاد نادرًا جدًا ما تستعمل {term "curly braces"}[الأقواس المعقوصة] مع {moduleTerm (module := Examples.Cat)}`do`.

# تشغيل إجراءات {lit}`IO` بـ {kw}`#eval`
%%%
tag := "eval-io"
file := "eval-io"
%%%

يمكن استعمال {term "command"}[الأمر] {moduleTerm (module := Examples.Cat)}`#eval` في Lean {term "execution"}[لتنفيذ] {term "IO action"}[إجراءات] {moduleName (module := Examples.Cat)}`IO`، لا لتقييمها فقط.
فعادةً، تؤدّي إضافة أمر {moduleTerm (module := Examples.Cat)}`#eval` إلى ملف Lean إلى أن {term "evaluation"}[يقيّم] Lean {term "expression"}[التعبير] المعطى، ويحوّل القيمة الناتجة إلى سلسلة نصية، ويعرض هذه السلسلة {term "tooltip"}[تلميحًا] وفي نافذة المعلومات.
وبدلًا من أن يفشل لأن إجراءات {moduleName (module := Examples.Cat)}`IO` لا يمكن تحويلها إلى سلاسل نصية، ينفّذها {moduleTerm (module := Examples.Cat)}`#eval`، فيُحدث {term "side effect"}[آثارها الجانبية].
فإذا كانت نتيجة التنفيذ قيمة {moduleName (module := Examples.Cat)}`Unit` {moduleTerm (module := Examples.Cat)}`()`، فلا تُعرض أي سلسلة نتيجة، أما إذا كانت من نوع يمكن تحويله إلى سلسلة نصية، فإن Lean يعرض القيمة الناتجة.

:::paragraph
وهذا يعني أنه، مع التعريفين السابقين لـ {moduleName (module := Examples.HelloWorld)}`countdown` و {moduleName (module := Examples.HelloWorld)}`runActions`، فإن

```anchor evalDoesIO (module := Examples.HelloWorld)
#eval runActions (countdown 3)
```

يعرض

```anchorInfo evalDoesIO (module := Examples.HelloWorld)
3
2
1
Blast off!
```
:::

وهذا هو {term "output"}[المُخرَج] الناتج عن تشغيل إجراء {moduleName (module := Examples.HelloWorld)}`IO`، لا تمثيلًا مبهمًا للإجراء نفسه.
بعبارة أخرى، في حالة إجراءات {moduleName (module := Examples.HelloWorld)}`IO`، فإن {moduleTerm (module := Examples.HelloWorld)}`#eval` _يقيّم_ التعبير المعطى و_ينفّذ_ قيمة الإجراء الناتجة معًا.

واختبار إجراءات {moduleName (module := Examples.HelloWorld)}`IO` سريعًا بـ {moduleTerm (module := Examples.HelloWorld)}`#eval` قد يكون أيسر بكثير من {term "compilation"}[ترجمة] برامج كاملة وتشغيلها.
لكن ثمة بعض القيود.
فمثلًا، القراءة من {term "standard input"}[الدخل القياسي] تُرجع ببساطة مُدخَلًا فارغًا.
وإضافةً إلى ذلك، يُعاد تنفيذ إجراء {moduleName (module := Examples.HelloWorld)}`IO` كلما احتاج Lean إلى تحديث معلومات التشخيص التي يقدّمها للمستخدمين، وقد يحدث هذا في أوقات لا يمكن التنبّؤ بها.
فالإجراء الذي يقرأ الملفات ويكتبها، مثلًا، قد يفعل ذلك على غير توقّع.
