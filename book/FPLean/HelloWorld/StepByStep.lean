module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "HelloName"

example_module Examples.HelloWorld



#doc (Manual) "خطوة خطوة" =>
%%%
tag := "step-by-step"
file := "step-by-step"
%%%

:::paragraph
يمكن {term "execution"}[تنفيذ] كتلة {moduleTerm}`do` سطرًا سطرًا.
ابدأ بالبرنامج من القسم السابق:

```anchor block1
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```
:::

# {term "standard input"}[الدخل] و{term "standard output"}[الخرج القياسيان]
%%%
tag := "stdio"
file := "stdio"
%%%

:::paragraph
السطر الأول هو {anchor line1}`let stdin ← IO.getStdin`، والباقي هو:
```anchor block2
  let stdout ← IO.getStdout
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```
:::

لتنفيذ {term "statement (programming)"}[تعليمة] {kw}`let` تستعمل {anchorTerm block2}`←`، ابدأ {term "evaluation"}[بتقييم] {term "expression"}[التعبير] الواقع على يمين السهم (وهو في هذه الحالة {moduleTerm}`IO.getStdin`).
ولأن هذا التعبير مجرّد {term "variable"}[متغيّر]، يُبحث عن قيمته.
والقيمة الناتجة {term "IO action"}[إجراء] {moduleTerm}`IO` {term "primitive"}[أصلي] مضمَّن.
والخطوة التالية تنفيذ إجراء {moduleTerm}`IO` هذا، مما ينتج قيمة تمثّل {term "stream"}[دفق] {term "standard input"}[الدخل القياسي]، نوعها {moduleTerm}`IO.FS.Stream`.
ثم يُربط الدخل القياسي بالاسم الواقع على يسار السهم (وهو هنا {anchorTerm line1}`stdin`) في بقية كتلة {moduleTerm}`do`.

ويجري تنفيذ السطر الثاني، {anchor line2}`let stdout ← IO.getStdout`، بالطريقة نفسها.
فأولًا، يُقيَّم التعبير {moduleTerm}`IO.getStdout`، فينتج إجراء {moduleTerm}`IO` سيُرجع {term "standard output"}[الخرج القياسي].
ثم يُنفَّذ هذا الإجراء، فيُرجع الخرج القياسي فعلًا.
وأخيرًا، تُربط هذه القيمة بالاسم {anchorTerm line2}`stdout` في بقية كتلة {moduleTerm}`do`.

# طرح سؤال
%%%
tag := "asking-a-question"
file := "asking-a-question"
%%%

:::paragraph
والآن بعد أن وُجد {anchorTerm line1}`stdin` و {anchorTerm line2}`stdout`، تتألّف بقية الكتلة من سؤال وجواب:
```anchor block3
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```
:::

تتألّف {term "statement (programming)"}[التعليمة] الأولى في الكتلة، {anchor line3}`stdout.putStrLn "How would you like to be addressed?"`، من {term "expression"}[تعبير].
ولتنفيذ تعبير، يُقيَّم أولًا.
وفي هذه الحالة، نوع {moduleTerm}`IO.FS.Stream.putStrLn` هو {moduleTerm}`IO.FS.Stream → String → IO Unit`.
وهذا يعني أنها {term "function"}[دالة] تقبل {term "stream"}[دفقًا] و{term "string"}[سلسلة نصية]، وتُرجع إجراء {moduleTerm}`IO`.
ويستعمل التعبير {ref "behind-the-scenes"}[ترميز الوصول] {term "function call"}[لاستدعاء دالة].
وتُطبَّق هذه الدالة على {term "argument"}[وسيطين]: دفق الخرج القياسي وسلسلة نصية.
وقيمة التعبير إجراء {moduleTerm}`IO` سيكتب السلسلة النصية ومحرف سطر جديد إلى دفق الخرج.
وبعد إيجاد هذه القيمة، تكون الخطوة التالية تنفيذها، مما يؤدّي إلى كتابة السلسلة النصية ومحرف السطر الجديد فعلًا إلى {anchorTerm setup}`stdout`.
والتعليمات التي لا تتألّف إلا من تعابير لا تُدخل أي {term "variable"}[متغيّرات] جديدة.

والتعليمة التالية في الكتلة هي {anchor line4}`let input ← stdin.getLine`.
ونوع {moduleTerm}`IO.FS.Stream.getLine` هو {moduleTerm}`IO.FS.Stream → IO String`، مما يعني أنها دالة من دفق إلى إجراء {moduleTerm}`IO` سيُرجع سلسلة نصية.
ومرة أخرى، هذا مثال على ترميز الوصول.
فيُنفَّذ إجراء {moduleTerm}`IO` هذا، وينتظر البرنامج حتى يكتب المستخدم سطر {term "input"}[مُدخَل] كاملًا.
لنفترض أن المستخدم كتب «{lit}`David`».
فيُربط السطر الناتج ({lit}`"David\n"`) بـ {anchorTerm block5}`input`، حيث تدلّ سلسلة الهروب {lit}`\n` على محرف السطر الجديد.

```anchor block5
  let name := input.dropEndWhile Char.isWhitespace
  stdout.putStrLn s!"Hello, {name}!"
```

:::paragraph
والسطر التالي، {anchor line5}`let name := input.dropEndWhile Char.isWhitespace`، تعليمة {kw}`let`.
وعلى خلاف تعليمات {kw}`let` الأخرى في هذا البرنامج، فإنها تستعمل {anchorTerm block5}`:=` بدلًا من {anchorTerm line4}`←`.
وهذا يعني أن التعبير سيُقيَّم، لكن القيمة الناتجة لا يلزم أن تكون إجراء {moduleTerm}`IO` ولن تُنفَّذ.
وفي هذه الحالة، تأخذ {moduleName}`String.dropEndWhile` سلسلة نصية و{ref "string-matching"}[نمطًا] وتُرجع {tech (key := "string slices")}[شريحة سلسلة نصية] حُذفت منها كل {term "substring"}[السلاسل الفرعية] المطابِقة للنمط في نهاية السلسلة النصية.
فمثلًا،

```anchorTerm dropBang (module := Examples.HelloWorld)
#eval "Hello!!!".dropEndWhile (· == '!')
```

يعطي

```anchorInfo dropBang (module := Examples.HelloWorld)
Hello
```

و

```anchorTerm dropNonLetter (module := Examples.HelloWorld)
#eval "Hello...   ".dropEndWhile (fun c => not (c.isAlphanum))
```

يعطي

```anchorInfo dropNonLetter (module := Examples.HelloWorld)
Hello
```

حيث حُذفت كل {term "character"}[المحارف] غير الأبجدية الرقمية من الجهة اليمنى للسلسلة النصية.
وفي السطر الحالي من البرنامج، تُحذف محارف {term "whitespace"}[الفواصل] (ومنها محرف السطر الجديد) من الجهة اليمنى لسلسلة المُدخَل، فينتج {lit}`David`، الذي يُربط بـ {anchorTerm block5}`name` في بقية الكتلة.
:::

# تحيّة المستخدم
%%%
tag := "greeting"
file := "greeting"
%%%

:::paragraph
كل ما بقي لتنفيذه في كتلة {moduleTerm}`do` {term "statement (programming)"}[تعليمة] واحدة:
```anchor line6
  stdout.putStrLn s!"Hello, {name}!"
```
:::

يُبنى {term "argument"}[الوسيط] النصّي لـ {anchorTerm line6}`putStrLn` {term "string interpolation"}[باستيفاء السلاسل النصية]، فينتج السلسلة النصية {moduleTerm (module := Examples.HelloWorld)}`"Hello, David!"`.
ولأن هذه التعليمة {term "expression"}[تعبير]، فإنها تُقيَّم لتنتج {term "IO action"}[إجراء] {moduleTerm}`IO` سيطبع هذه السلسلة النصية مع سطر جديد إلى {term "standard output"}[الخرج القياسي].
وبعد تقييم التعبير، يُنفَّذ إجراء {moduleTerm}`IO` الناتج، فتظهر التحيّة.

# إجراءات {lit}`IO` بوصفها قيمًا
%%%
tag := "actions-as-values"
file := "actions-as-values"
%%%


في الوصف أعلاه، قد يصعب أن نرى لماذا يلزم التمييز بين {term "evaluation"}[تقييم] التعابير و{term "execution"}[تنفيذ] {term "IO action"}[إجراءات] {moduleTerm}`IO`.
فكل إجراء في النهاية يُنفَّذ مباشرةً بعد إنتاجه.
فلماذا لا تُنفَّذ {term "effect"}[الآثار] ببساطة في أثناء التقييم، كما يحدث في اللغات الأخرى؟

للجواب شقّان.
فأولًا، فصل التقييم عن التنفيذ يعني أن على البرامج أن تصرّح بالدوال التي يمكن أن تكون لها {term "side effect"}[آثار جانبية].
ولأن أجزاء البرنامج التي لا آثار لها أطوع بكثير للاستدلال الرياضي، سواء في أذهان المبرمجين أو باستعمال إمكانات Lean في {term "formal proof"}[البرهان الصوري]، فإن هذا الفصل قد يسهّل تجنّب الأخطاء البرمجية.
وثانيًا، لا يلزم تنفيذ كل إجراءات {moduleTerm}`IO` لحظة ظهورها إلى الوجود.
والقدرة على ذكر إجراء دون القيام به تتيح استعمال الدوال العادية {term "control structure"}[بنى تحكّم].

:::paragraph
فمثلًا، تأخذ {term "function"}[الدالة] {anchorName twice (module:=Examples.HelloWorld)}`twice` إجراء {moduleTerm}`IO` {term "argument"}[وسيطًا] لها، وتُرجع إجراءً جديدًا سينفّذ الإجراء الوسيط مرتين.

```anchor twice (module := Examples.HelloWorld)
def twice (action : IO Unit) : IO Unit := do
  action
  action
```

تنفيذ

```anchorTerm twiceShy (module := Examples.HelloWorld)
twice (IO.println "shy")
```

يؤدّي إلى طباعة

```anchorInfo twiceShy (module := Examples.HelloWorld)
shy
shy
```

على الشاشة.
ويمكن تعميم هذا إلى نسخة تشغّل الإجراء الأساسي أي عدد من المرات:

```anchor nTimes (module := Examples.HelloWorld)
def nTimes (action : IO Unit) : Nat → IO Unit
  | 0 => pure ()
  | n + 1 => do
    action
    nTimes action n
```
:::

:::paragraph
في {term "base case"}[الحالة القاعدية] لـ {moduleTerm (module := Examples.HelloWorld)}`Nat.zero`، تكون النتيجة {moduleTerm (module := Examples.HelloWorld)}`pure ()`.
وتُنشئ الدالة {moduleTerm (module := Examples.HelloWorld)}`pure` إجراء {moduleTerm (module := Examples.HelloWorld)}`IO` لا {term "side effect"}[آثار جانبية] له، لكنه يُرجع وسيط {moduleTerm (module := Examples.HelloWorld)}`pure`، وهو في هذه الحالة {term "constructor"}[مُنشئ] {moduleTerm (module := Examples.HelloWorld)}`Unit`.
وبوصفه إجراءً لا يفعل شيئًا ولا يُرجع شيئًا ذا شأن، فإن {moduleTerm (module := Examples.HelloWorld)}`pure ()` مملّ تمامًا ومفيد جدًا في آنٍ معًا.
وفي الخطوة العودية، تُستعمل كتلة {moduleTerm (module := Examples.HelloWorld)}`do` لإنشاء إجراء ينفّذ أولًا {moduleTerm (module := Examples.HelloWorld)}`action` ثم ينفّذ نتيجة {term "recursive call"}[الاستدعاء العودي].
وتنفيذ {anchor nTimes3 (module := Examples.HelloWorld)}`#eval nTimes (IO.println "Hello") 3` يؤدّي إلى {term "output"}[المُخرَج] الآتي:

```anchorInfo nTimes3 (module := Examples.HelloWorld)
Hello
Hello
Hello
```

:::

:::paragraph
وإلى جانب استعمال الدوال {term "control structure"}[بنى تحكّم]، فإن كون إجراءات {moduleTerm (module := Examples.HelloWorld)}`IO` {term "value"}[قيمًا] {term "first-class"}[من الدرجة الأولى] يعني أنه يمكن حفظها في {term "data structure"}[بنى البيانات] لتنفيذها لاحقًا.
فمثلًا، تأخذ الدالة {moduleName (module := Examples.HelloWorld)}`countdown` عددًا من النوع {moduleTerm (module := Examples.HelloWorld)}`Nat` وتُرجع {term "list"}[قائمة] من إجراءات {moduleTerm (module := Examples.HelloWorld)}`IO` غير المنفَّذة، إجراءً لكل {moduleTerm (module := Examples.HelloWorld)}`Nat`:

```anchor countdown (module := Examples.HelloWorld)
def countdown : Nat → List (IO Unit)
  | 0 => [IO.println "Blast off!"]
  | n + 1 => IO.println s!"{n + 1}" :: countdown n
```

ليس لهذه الدالة {term "side effect"}[آثار جانبية]، ولا تطبع شيئًا.
فمثلًا، يمكن تطبيقها على وسيط، ثم التحقّق من {term "length"}[طول] قائمة الإجراءات الناتجة:

```anchor from5  (module := Examples.HelloWorld)
def from5 : List (IO Unit) := countdown 5
```

تحتوي هذه القائمة على ستة {term "element"}[عناصر] (عنصر لكل عدد، إضافةً إلى إجراء {moduleTerm (module := Examples.HelloWorld)}`"Blast off!"` للصفر):

```anchorTerm from5length (module := Examples.HelloWorld)
#eval from5.length
```

```anchorInfo from5length (module := Examples.HelloWorld)
6
```

:::

:::paragraph
تأخذ الدالة {moduleTerm (module := Examples.HelloWorld)}`runActions` قائمة من الإجراءات وتبني إجراءً واحدًا يشغّلها كلها بالترتيب:

```anchor runActions (module := Examples.HelloWorld)
def runActions : List (IO Unit) → IO Unit
  | [] => pure ()
  | act :: actions => do
    act
    runActions actions
```

وبنيتها في جوهرها مثل بنية {moduleName (module := Examples.HelloWorld)}`nTimes`، إلا أنه بدلًا من وجود إجراء واحد يُنفَّذ لكل {moduleName (module := Examples.HelloWorld)}`Nat.succ`، يُنفَّذ الإجراء الواقع تحت كل {moduleName (module := Examples.HelloWorld)}`List.cons`.
وبالمثل، لا تشغّل {moduleName (module := Examples.HelloWorld)}`runActions` الإجراءات بنفسها.
بل تُنشئ إجراءً جديدًا سيشغّلها، ويجب وضع هذا الإجراء في موضع يُنفَّذ فيه جزءًا من {moduleName (module := Examples.HelloWorld)}`main`:

```anchor main (module := Examples.HelloWorld)
def main : IO Unit := runActions from5
```

ويؤدّي تشغيل هذا البرنامج إلى المُخرَج الآتي:

```commands countdownFromFive ""
$ countdown
5
4
3
2
1
Blast off!
```

:::

:::paragraph
ماذا يحدث حين يُشغَّل هذا البرنامج؟
الخطوة الأولى تقييم {moduleName (module := Examples.HelloWorld)}`main`. ويجري ذلك كما يأتي:

```anchorEvalSteps evalMain  (module := Examples.HelloWorld)
main
===>
runActions from5
===>
runActions (countdown 5)
===>
runActions
  [IO.println "5",
   IO.println "4",
   IO.println "3",
   IO.println "2",
   IO.println "1",
   IO.println "Blast off!"]
===>
do IO.println "5"
   IO.println "4"
   IO.println "3"
   IO.println "2"
   IO.println "1"
   IO.println "Blast off!"
   pure ()
```

وإجراء {moduleTerm (module := Examples.HelloWorld)}`IO` الناتج كتلة {moduleTerm (module := Examples.HelloWorld)}`do`.
ثم تُنفَّذ كل خطوة من خطوات كتلة {moduleTerm (module := Examples.HelloWorld)}`do`، واحدةً تلو الأخرى، فينتج المُخرَج المتوقَّع.
والخطوة الأخيرة، {moduleTerm (module := Examples.HelloWorld)}`pure ()`، ليس لها أي {term "effect"}[آثار]، ولا وجود لها إلا لأن تعريف {moduleTerm (module := Examples.HelloWorld)}`runActions` يحتاج إلى {term "base case"}[حالة قاعدية].
:::

# تمرين
%%%
tag := "step-by-step-exercise"
file := "step-by-step-exercise"
%%%

:::paragraph
تتبّع خطوةً خطوة على ورقة {term "execution"}[تنفيذ] البرنامج الآتي:

```anchor ExMain (module := Examples.HelloWorld)
def main : IO Unit := do
  let englishGreeting := IO.println "Hello!"
  IO.println "Bonjour!"
  englishGreeting
```

وفي أثناء تتبّع تنفيذ البرنامج، حدِّد متى يُقيَّم {term "expression"}[تعبير] ومتى يُنفَّذ {term "IO action"}[إجراء] {moduleTerm (module := Examples.HelloWorld)}`IO`.
وحين يؤدّي تنفيذ إجراء {moduleTerm (module := Examples.HelloWorld)}`IO` إلى {term "side effect"}[أثر جانبي]، اكتبه.
وبعد ذلك، شغّل البرنامج بـ Lean وتحقّق من صحة توقّعاتك عن الآثار الجانبية.
:::
