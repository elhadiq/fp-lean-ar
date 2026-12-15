module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Do"


#doc (Manual) "مزيد من ميزات do" =>
%%%
tag := "more-do-features"
file := "more-do-features"
%%%

يوفّر {term "do notation"}[ترميز] {kw}`do` في Lean {term "syntax"}[صياغة] لكتابة البرامج بالمونادات تشبه لغات البرمجة {term "imperative"}[الأمرية].
وإلى جانب توفير صياغة مريحة للبرامج ذات {term "monad"}[المونادات]، يوفّر ترميز {kw}`do` صياغة لاستعمال {term "monad transformer"}[محوِّلات مونادات] معيّنة.

# {kw}`if` ذات الفرع الواحد
%%%
tag := "single-branched-if"
file := "single-branched-if"
%%%

عند العمل في موناد، من الأنماط الشائعة تنفيذ {term "side effect"}[أثر جانبي] فقط إذا كان شرط ما صحيحًا.
فمثلًا، تحتوي {anchorName countLettersModify (module := Examples.MonadTransformers.Defs)}`countLetters` على فحص للحروف الصائتة أو الصامتة، والحروف التي ليست من هذه ولا تلك لا أثر لها في {term "state"}[الحالة].
ويُعبَّر عن ذلك بجعل {term "branch"}[فرع] {kw}`else` يُقيَّم إلى {anchorTerm countLettersModify (module := Examples.MonadTransformers.Defs)}`pure ()`، التي ليس لها آثار:

```anchor countLettersModify (module := Examples.MonadTransformers.Defs)
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
        else -- modified or non-English letter
          pure ()
      else throw (.notALetter c)
      loop cs
  loop str.toList
```

حين تكون {kw}`if` {term "statement (programming)"}[تعليمة] في {term "do block"}[كتلة] {kw}`do`، لا {term "expression"}[تعبيرًا]، يمكن ببساطة حذف {anchorTerm countLettersModify (module:=Examples.MonadTransformers.Defs)}`else pure ()`، ويُدرجها Lean تلقائيًا.
والتعريف الآتي لـ {anchorName countLettersNoElse}`countLetters` مكافئ تمامًا:

```anchor countLettersNoElse
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
      else throw (.notALetter c)
      loop cs
  loop str.toList
```
يمكن كتابة برنامج يستعمل {term "state monad"}[موناد الحالة] لعدّ العناصر في {term "list"}[قائمة] التي تحقّق فحصًا مونادياً ما كما يأتي:

```anchor count
def count [Monad m] [MonadState Nat m] (p : α → m Bool) : List α → m Unit
  | [] => pure ()
  | x :: xs => do
    if ← p x then
      modify (· + 1)
    count p xs
```

وبالمثل، يمكن كتابة {lit}`if not E1 then STMT...` بدلًا من ذلك على الصورة {lit}`unless E1 do STMT...`.
وعكس {anchorName count}`count`، الذي يعدّ العناصر التي لا تحقّق الفحص المونادي، يمكن كتابته بوضع {kw}`unless` مكان {kw}`if`:

```anchor countNot
def countNot [Monad m] [MonadState Nat m] (p : α → m Bool) : List α → m Unit
  | [] => pure ()
  | x :: xs => do
    unless ← p x do
      modify (· + 1)
    countNot p xs
```

لا يتطلّب فهم {kw}`if` ذات الفرع الواحد و{kw}`unless` التفكير في محوِّلات المونادات.
فهما ببساطة تضعان {anchorTerm count}`pure ()` مكان الفرع الناقص.
أما بقية الإضافات في هذا القسم فتتطلّب أن {term "rewriting"}[يعيد] Lean تلقائيًا كتابة كتلة {kw}`do` لإضافة محوِّل محلي فوق الموناد الذي كُتبت فيه كتلة {kw}`do`.

# {term "early return"}[الإرجاع المبكر]
%%%
tag := "early-return"
file := "early-return"
%%%

تحتوي {term "standard library"}[المكتبة المعيارية] على دالة {anchorName findHuh}`List.find?` تُرجع أول عنصر في قائمة يحقّق فحصًا ما.
وثمة تنفيذ بسيط لا يستفيد من كون {anchorName findHuh}`Option` مونادًا، يمرّ على القائمة باستعمال {term "recursive function"}[دالة عودية]، مع {kw}`if` لإيقاف {term "loop"}[الحلقة] حين يُعثر على العنصر المطلوب:

```anchor findHuhSimple
def List.find? (p : α → Bool) : List α → Option α
  | [] => none
  | x :: xs =>
    if p x then
      some x
    else
      find? p xs
```

تحتوي {term "imperative language"}[اللغات الأمرية] عادةً على {term "keyword"}[الكلمة المفتاحية] {kw}`return` التي توقف تنفيذ الدالة وتُرجع فورًا قيمة ما إلى {term "caller"}[المستدعي].
وفي Lean، هذا متاح في ترميز {kw}`do`، إذ توقف {kw}`return` تنفيذ كتلة {kw}`do`، ويكون وسيط {kw}`return` هو القيمة التي يُرجعها الموناد.
وبعبارة أخرى، كان يمكن كتابة {anchorName findHuhFancy}`List.find?` هكذا:

```anchor findHuhFancy
def List.find? (p : α → Bool) : List α → Option α
  | [] => failure
  | x :: xs => do
    if p x then return x
    find? p xs
```

الإرجاع المبكر في اللغات الأمرية يشبه قليلًا {term "exception"}[استثناءً] لا يستطيع إلا أن يتسبّب في التراجع عن {term "stack frame"}[إطار المكدس] الحالي.
فالإرجاع المبكر والاستثناءات كلاهما يُنهي تنفيذ كتلة من الشفرة، وتحلّ القيمة المرمية فعليًا محلّ الشفرة المحيطة.
وخلف الكواليس، يُنفَّذ الإرجاع المبكر في Lean باستعمال نسخة من {anchorName runCatch}`ExceptT`.
تُغلَّف كل كتلة {kw}`do` تستعمل الإرجاع المبكر في {term "handler"}[معالِج] استثناءات (بمعنى الدالة {anchorName MonadExcept (module:=Examples.MonadTransformers.Defs)}`tryCatch`).
وتُترجم حالات الإرجاع المبكر إلى رمي القيمة بوصفها استثناءً، وتلتقط المعالِجات القيمة المرمية وتُرجعها فورًا.
وبعبارة أخرى، يُستعمل أيضًا نوع {term "return value"}[قيمة الإرجاع] الأصلي لكتلة {kw}`do` نوعًا للاستثناء.

ولجعل هذا أكثر تحديدًا، تنزع {term "helper function"}[الدالة المساعدة] {anchorName runCatch}`runCatch` طبقة من {anchorName runCatch}`ExceptT` من أعلى {term "stack"}[مكدّس] محوِّلات المونادات حين يكون نوع الاستثناء ونوع الإرجاع متطابقين:

```anchor runCatch
def runCatch [Monad m] (action : ExceptT α m α) : m α := do
  match ← action with
  | Except.ok x => pure x
  | Except.error x => pure x
```
تُترجم كتلة {kw}`do` في {anchorName findHuh}`List.find?` التي تستعمل الإرجاع المبكر إلى كتلة {kw}`do` لا تستعمله، وذلك بتغليفها في استعمال لـ {anchorName desugaredFindHuh}`runCatch`، ووضع {anchorName desugaredFindHuh}`throw` مكان حالات الإرجاع المبكر:

```anchor desugaredFindHuh
def List.find? (p : α → Bool) : List α → Option α
  | [] => failure
  | x :: xs =>
    runCatch do
      if p x then throw x else pure ()
      monadLift (find? p xs)
```

ومن الحالات الأخرى التي يفيد فيها الإرجاع المبكر تطبيقات {term "command line"}[سطر الأوامر] التي تنتهي مبكرًا إذا كانت الوسائط أو المُدخَل غير صحيحة.
فبرامج كثيرة تبدأ بقسم {term "validation"}[يتحقّق] من الوسائط والمُدخَلات قبل الانتقال إلى المتن الرئيسي للبرنامج.
تتحقّق النسخة الآتية من {ref "running-a-program"}[برنامج التحية {lit}`hello-name`] من أنه لم تُقدَّم أي {term "command-line argument"}[وسائط سطر الأوامر]:
```anchor main (module := EarlyReturn)
def main (argv : List String) : IO UInt32 := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  let stderr ← IO.getStderr

  unless argv == [] do
    stderr.putStrLn s!"Expected no arguments, but got {argv.length}"
    return 1

  stdout.putStrLn "How would you like to be addressed?"
  stdout.flush

  let name := (← stdin.getLine).trimAscii
  if name.isEmpty then
    stderr.putStrLn s!"No name provided"
    return 1

  stdout.putStrLn s!"Hello, {name}!"

  return 0
```
وتشغيله دون وسائط وكتابة الاسم {lit}`David` ينتج النتيجة نفسها التي تنتجها النسخة السابقة:
```interaction «early-return» "early-return"
{ command := "lean", args := #["--run", "EarlyReturn.lean"],
  script := #[
    .expect "How would you like to be addressed?",
    .send "David",
    .expect "Hello, David!",
    .exitCode 0] }
---
$ lean --run EarlyReturn.lean
< How would you like to be addressed?
> David
< Hello, David!
```

وتقديم الاسم وسيطًا من وسائط سطر الأوامر بدلًا من كتابته إجابةً يسبّب خطأ:
```interaction «early-return» "early-return"
{ command := "lean", args := #["--run", "EarlyReturn.lean", "David"],
  script := #[
    .expect "Expected no arguments, but got 1",
    .exitCode 1] }
---
$ lean --run EarlyReturn.lean David
< Expected no arguments, but got 1
```

وعدم تقديم أي اسم يسبّب الخطأ الآخر:
```interaction «early-return» "early-return"
{ command := "lean", args := #["--run", "EarlyReturn.lean"],
  script := #[
    .expect "How would you like to be addressed?",
    .send "",
    .expect "No name provided",
    .exitCode 1] }
---
$ lean --run EarlyReturn.lean
< How would you like to be addressed?
>
< No name provided
```

يتجنّب البرنامج الذي يستعمل الإرجاع المبكر الحاجة إلى تداخل {term "control flow"}[مجرى التحكّم]، كما يحدث في هذه النسخة التي لا تستعمل الإرجاع المبكر:
```anchor nestedmain (module := EarlyReturn)
def main (argv : List String) : IO UInt32 := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  let stderr ← IO.getStderr

  if argv != [] then
    stderr.putStrLn s!"Expected no arguments, but got {argv.length}"
    pure 1
  else
    stdout.putStrLn "How would you like to be addressed?"
    stdout.flush

    let name := (← stdin.getLine).trimAscii
    if name.isEmpty then
      stderr.putStrLn s!"No name provided"
      pure 1
    else
      stdout.putStrLn s!"Hello, {name}!"
      pure 0
```

من الفروق المهمّة بين الإرجاع المبكر في Lean والإرجاع المبكر في اللغات الأمرية أن الإرجاع المبكر في Lean لا ينطبق إلا على كتلة {kw}`do` الحالية.
وحين يكون تعريف الدالة كله في كتلة {kw}`do` نفسها، لا يهمّ هذا الفرق.
لكن إذا وردت {kw}`do` تحت بنى أخرى، يصبح الفرق ظاهرًا.
فمثلًا، بمعلومية التعريف الآتي لـ {anchorName greet}`greet`:

```anchor greet
def greet (name : String) : String :=
  "Hello, " ++ Id.run do return name
```
يُقيَّم التعبير {anchorTerm greetDavid}`greet "David"` إلى {anchorTerm greetDavid}`"Hello, David"`، لا إلى {anchorTerm greetDavid}`"David"` فحسب.

# {term "loop"}[الحلقات]
%%%
tag := "loops"
file := "loops"
%%%

كما يمكن إعادة كتابة كل برنامج له {term "mutable state"}[حالة قابلة للتغيير] برنامجًا يمرّر الحالة وسائطَ، يمكن إعادة كتابة كل حلقة دالةً عودية.
ومن منظور ما، تكون {anchorName findHuh}`List.find?` أوضح ما تكون بوصفها دالة عودية.
فتعريفها في النهاية يعكس بنية القائمة: إذا اجتاز {term "head (of list)"}[الرأس] الفحص، فينبغي إرجاعه؛ وإلا فابحث في {term "tail (of list)"}[الذيل].
وحين لا تبقى عناصر أخرى، تكون الإجابة {anchorName findHuhSimple}`none`.
ومن منظور آخر، تكون {anchorName findHuh}`List.find?` أوضح ما تكون بوصفها حلقة.
فالبرنامج في النهاية يفحص العناصر بالترتيب حتى يعثر على عنصر مناسب، وعندئذ ينتهي.
وإذا انتهت الحلقة دون أن تُرجع شيئًا، تكون الإجابة {anchorName findHuhSimple}`none`.

## الحلقات باستعمال ForM
%%%
tag := "looping-with-forM"
file := "looping-with-forM"
%%%

تتضمّن Lean {term "type class"}[فئة أنواع] تصف المرور على نوع {term "container"}[حاوية].
وتُسمّى هذه الفئة {anchorName ForM}`ForM`:

```anchor ForM
class ForM (m : Type u → Type v) (γ : Type w₁)
    (α : outParam (Type w₂)) where
  forM (coll : γ) (f : α → m PUnit) : m PUnit
```
هذه الفئة عامة جدًا.
يسمح {term "parameter"}[المعامل] {anchorName ForM}`m` ببعض الآثار المطلوبة وهو موناد في العادة، و{anchorName ForM}`γ` هو {term "collection"}[المجموعة] المراد المرور عليها، و{anchorName ForM}`α` هو نوع العناصر في المجموعة.
وعادةً، يُسمح لـ {anchorName ForM}`m` أن يكون أي موناد، لكن من الممكن أن توجد {term "data structure"}[بنية بيانات] لا تدعم، مثلًا، المرور عليها إلا في {anchorName printArray}`IO`.
تأخذ {term "method"}[الطريقة] {anchorName ForM}`forM` مجموعة وإجراءً يُشغَّل من أجل آثاره على كل عنصر من المجموعة، ثم تتولّى تشغيل الإجراءات.

يسمح المثيل من أجل {anchorName ListForM}`List` لـ {anchorName ListForM}`m` أن يكون أي موناد، ويجعل {anchorName ForM}`γ` هو {anchorTerm ListForM}`List α`، ويجعل {anchorName ForM}`α` الخاص بالفئة هو {anchorName ListForM}`α` نفسه الموجود في القائمة:

```anchor ListForM
def List.forM [Monad m] : List α → (α → m PUnit) → m PUnit
  | [], _ => pure ()
  | x :: xs, action => do
    action x
    forM xs action

instance [Monad m] : ForM m (List α) α where
  forM := List.forM
```
{ref "reader-io-implementation"}[الدالة {anchorName doList (module := DirTree)}`doList` من {lit}`doug`] هي {anchorName ForM}`forM` للقوائم.
ويمكن استعمال {anchorName ForM}`forM` لجعل {anchorName countLettersForM}`countLetters` أقصر بكثير:

```anchor countLettersForM
def countLetters (str : String) : StateT LetterCounts (Except Err) Unit :=
  forM str.toList fun c => do
    if c.isAlpha then
      if vowels.contains c then
        modify fun st => {st with vowels := st.vowels + 1}
      else if consonants.contains c then
        modify fun st => {st with consonants := st.consonants + 1}
    else throw (.notALetter c)
```


والمثيل من أجل {anchorName ManyForM}`Many` مشابه جدًا:

```anchor ManyForM
def Many.forM [Monad m] : Many α → (α → m PUnit) → m PUnit
  | Many.none, _ => pure ()
  | Many.more first rest, action => do
    action first
    forM (rest ()) action

instance [Monad m] : ForM m (Many α) α where
  forM := Many.forM
```

ولأن {anchorName ForM}`γ` يمكن أن يكون أي نوع على الإطلاق، تستطيع {anchorName ForM}`ForM` دعم مجموعات ليست متعددة الأشكال.
ومن المجموعات البسيطة جدًا مجموعة {term "natural numbers"}[الأعداد الطبيعية] الأصغر من عدد معطى، بترتيب معكوس:

```anchor AllLessThan
structure AllLessThan where
  num : Nat
```
ويطبّق مؤثِّر {anchorName ForM}`ForM` الخاص بها الإجراء المعطى على كل {anchorName ListCount}`Nat` أصغر:

```anchor AllLessThanForM
def AllLessThan.forM [Monad m]
    (coll : AllLessThan) (action : Nat → m Unit) :
    m Unit :=
  let rec countdown : Nat → m Unit
    | 0 => pure ()
    | n + 1 => do
      action n
      countdown n
  countdown coll.num

instance [Monad m] : ForM m AllLessThan Nat where
  forM := AllLessThan.forM
```
ويمكن إنجاز تشغيل {anchorName AllLessThanForMRun}`IO.println` على كل عدد أصغر من خمسة باستعمال {anchorName ForM}`ForM`:
```anchor AllLessThanForMRun
#eval forM { num := 5 : AllLessThan } IO.println
```
```anchorInfo AllLessThanForMRun
4
3
2
1
0
```

من أمثلة مثيلات {anchorName ForM}`ForM` التي لا تعمل إلا في موناد معيّن مثيل يمرّ على الأسطر المقروءة من {term "stream"}[دفق] IO، مثل {term "standard input"}[الدخل القياسي]:
```anchor LinesOf (module := ForMIO)
structure LinesOf where
  stream : IO.FS.Stream

partial def LinesOf.forM
    (readFrom : LinesOf) (action : String → IO Unit) :
    IO Unit := do
  let line ← readFrom.stream.getLine
  if line == "" then return ()
  action line
  forM readFrom action

instance : ForM IO LinesOf String where
  forM := LinesOf.forM
```
تعريف {anchorName LinesOf (module := ForMIO)}`LinesOf.forM` موسوم بـ {kw}`partial` لأنه لا يوجد ضمان بأن الدفق منتهٍ.
وفي هذه الحالة، لا تعمل {anchorName names}`IO.FS.Stream.getLine` إلا في الموناد {anchorName countToThree}`IO`، لذا لا يمكن استعمال أي موناد آخر للمرور.

يستعمل هذا البرنامج المثال بنية المرور هذه لاستبعاد الأسطر التي لا تحتوي على حروف:
```anchor main (module := ForMIO)
def main (argv : List String) : IO UInt32 := do
  if argv != [] then
    IO.eprintln "Unexpected arguments"
    return 1

  forM (LinesOf.mk (← IO.getStdin)) fun line => do
    if line.any (·.isAlpha) then
      IO.print line

  return 0
```
```commands formio "formio" (show := false)
$ ls
expected
test-data
$ cp ../ForMIO.lean .
$ ls
ForMIO.lean
expected
test-data
```
يحتوي الملف {lit}`test-data` على:
```file formio "formio/test-data"
Hello!
!!!!!
12345
abc123

Ok
```
واستدعاء هذا البرنامج، المخزَّن في {lit}`ForMIO.lean`، ينتج المُخرَج الآتي:
```commands formio "formio"
$ lean --run ForMIO.lean < test-data
Hello!
abc123
Ok
```

## إيقاف التكرار
%%%
tag := "break"
file := "break"
%%%

إنهاء الحلقة مبكرًا صعب باستعمال {anchorName ForM}`ForM`.
فكتابة دالة تمرّ على قيم {anchorName AllLessThan}`Nat` في {anchorName AllLessThan}`AllLessThan` فقط حتى يُبلغ {anchorTerm OptionTcountToThree}`3` تتطلّب وسيلة لإيقاف الحلقة في منتصف الطريق.
ومن طرق تحقيق ذلك استعمال {anchorName ForM}`ForM` مع محوِّل المونادات {anchorName OptionTExec}`OptionT`.
الخطوة الأولى هي تعريف {anchorName OptionTExec}`OptionT.exec`، التي تُهمل المعلومات المتعلّقة بقيمة الإرجاع وبنجاح {term "computation"}[الحساب] المحوَّل أو فشله على السواء:

```anchor OptionTExec
def OptionT.exec [Applicative m] (action : OptionT m α) : m Unit :=
  action *> pure ()
```
ثم يمكن استعمال الفشل في مثيل {anchorName AlternativeOptionT (module:=Examples.MonadTransformers.Defs)}`Alternative` الخاص بـ {anchorName OptionTExec}`OptionT` لإنهاء المرور مبكرًا:

```anchor OptionTcountToThree
def countToThree (n : Nat) : IO Unit :=
  let nums : AllLessThan := ⟨n⟩
  OptionT.exec (forM nums fun i => do
    if i < 3 then failure else IO.println i)
```
ويبيّن اختبار سريع أن هذا الحل يعمل:
```anchor optionTCountSeven
#eval countToThree 7
```
```anchorInfo optionTCountSeven
6
5
4
3
```

لكن هذه الشفرة ليست سهلة القراءة.
وإنهاء الحلقة مبكرًا مهمّة شائعة، ويوفّر Lean مزيدًا من {term "syntactic sugar"}[السكر النحوي] لتسهيلها.
ويمكن أيضًا كتابة هذه الدالة نفسها كما يأتي:

```anchor countToThree
def countToThree (n : Nat) : IO Unit := do
  let nums : AllLessThan := ⟨n⟩
  for i in nums do
    if i < 3 then break
    IO.println i
```
ويُظهر اختبارها أنها تعمل تمامًا مثل النسخة السابقة:
```anchor countSevenFor
#eval countToThree 7
```
```anchorInfo countSevenFor
6
5
4
3
```

:::paragraph
تصير الصياغة {kw}`for`{lit}` ...`{kw}`in`{lit}` ...`{kw}`do`{lit}` ...` بعد إزالة السكر النحوي استعمالًا لفئة أنواع تُسمّى {anchorName ForInIOAllLessThan}`ForIn`، وهي نسخة أعقد قليلًا من {anchorName ForM}`ForM` تتتبّع الحالة والإنهاء المبكر.
وتوفّر المكتبة المعيارية مهايِئًا يحوّل مثيل {anchorName ForM}`ForM` إلى مثيل {anchorName ForInIOAllLessThan}`ForIn`، يُسمّى {anchorName ForInIOAllLessThan}`ForM.forIn`.
ويستعمل هذا المهايِئ {anchorName countLettersForM}`StateT` و{anchorName runCatch}`ExceptT` داخليًا، لذا يتطلّب أن يكون مثيل {anchorName ForM}`ForM` قابلًا للاستعمال مع مونادات مبنية من محوِّلات المونادات، لا مع موناد معيّن واحد فحسب.
ولإتاحة حلقات {kw}`for` المبنية على مثيل {anchorName ForM}`ForM`، أضف شيئًا كالآتي، مع البدائل المناسبة لـ {anchorName AllLessThan}`AllLessThan` و{anchorName AllLessThan}`Nat`:
```anchor ForInIOAllLessThan
instance [Monad m] : ForIn m AllLessThan Nat where
  forIn := ForM.forIn
```
:::

الإرجاع المبكر مدعوم في حلقات {kw}`for`.
فترجمة كتل {kw}`do` ذات الإرجاع المبكر إلى استعمال لمحوِّل موناد استثناءات تنطبق تحت {anchorName ForM}`ForM` بالقدر نفسه الذي ينطبق به الاستعمال السابق لـ {anchorName OptionTExec}`OptionT` لإيقاف {term "iteration"}[التكرار].
وتستفيد هذه النسخة من {anchorName findHuh}`List.find?` من كليهما:

```anchor findHuh
def List.find? (p : α → Bool) (xs : List α) : Option α := do
  for x in xs do
    if p x then return x
  failure
```

إضافة إلى {kw}`break`، تدعم حلقات {kw}`for` التعليمة {kw}`continue` لتخطّي بقية متن الحلقة في تكرار ما.
وثمة صياغة بديلة (لكنها مُربكة) لـ {anchorName findHuhCont}`List.find?` تتخطّى العناصر التي لا تحقّق الفحص:

```anchor findHuhCont
def List.find? (p : α → Bool) (xs : List α) : Option α := do
  for x in xs do
    if not (p x) then continue
    return x
  failure
```

يمثّل {deftech (key := "range")}_المدى_ (range) سلسلة من العناصر المتتالية من نوع ما، من {term "lower bound"}[حد سفلي] إلى {term "upper bound"}[حد علوي].
وقد تكون الحدود _مفتوحة_، وفي هذه الحالة لا يدخل الحدّ في المدى، أو _مغلقة_، وفي هذه الحالة يدخل الحدّ في المدى.
وقد تكون المديات أيضًا غير محدودة، فتستمرّ إما إلى ما لا نهاية وإما إلى أن تبلغ أصغر قيمة في النوع أو أكبرها.

:::paragraph
تُمثَّل المديات بمجموعة من الأنواع لها {term "naming convention"}[اصطلاح تسمية] يصف حدودها.
يبدأ اسم كل نوع بـ {lit}`R`، ويحدّد الحرفان التاليان الحدّ السفلي والحدّ العلوي على الترتيب:

* يمثّل {lit}`o` حدًا مفتوحًا (open)، لا تدخل فيه قيمة الحدّ.
* يمثّل {lit}`c` حدًا مغلقًا (closed)، تدخل فيه قيمة الحدّ.
* يمثّل {lit}`i` حدًا لانهائيًا (infinite) لا يقيّد المدى.

فمثلًا، يمثّل النوع {anchorTerm names}`Std.Rco Nat` متتاليات من قيم {anchorName names}`Nat` مغلقة من اليسار ومفتوحة من اليمين، تتضمّن حدّها السفلي ولا تتضمّن حدّها العلوي، ويمثّل {anchorTerm names}`Std.Roi Nat` متتاليات لانهائية من قيم {anchorName names}`Nat` تبدأ فوق حدّها السفلي مباشرةً.
ولا تؤدّي الحدود اللانهائية دائمًا إلى مديات لانهائية؛ فمثلًا، مع أن {anchorTerm names}`Std.Rio Nat` ليس له حدّ سفلي، فالمتتالية منتهية لأن لـ {anchorName names}`Nat` نفسه حدًا سفليًا أصيلًا هو {anchorTerm names}`0`.
:::

ولدى Lean صياغة خاصة لبناء المديات، يمكن فيها تحديد كل حدّ.
يُحدَّد المدى بوضع ثلاث نقاط بين حدّيه، ويمكن تحديد الحدّين نفسيهما إما بقيم معيّنة وإما بنجمتين في المديات غير المحدودة.
فمثلًا، يُكتب المدى من {anchorTerm ranges}`3` إلى {anchorTerm ranges}`10` هكذا: {anchorTerm ranges}`3...10`، ونوعه {anchorTerm ranges}`Std.Rco Nat`.
والمديات في الأصل مغلقة من اليسار ومفتوحة من اليمين.
وهذا يعني أن {anchorTerm ranges}`3...10` يتضمّن {anchorTerm ranges}`3` لكنه لا يتضمّن {anchorTerm ranges}`10`.
ويمكن تجاوز هذه القيم الافتراضية: إذ يمكن استعمال {lit}`<` لتحديد حدّ علوي أو سفلي مفتوح، ويمكن استعمال {lit}`=` لتحديد حدّ علوي مغلق.
فلا يتضمّن {anchorTerm ranges}`3<...=10` العدد {anchorTerm ranges}`3`، لكنه يتضمّن {anchorTerm ranges}`10`، بينما يتضمّن {anchorTerm ranges}`3...=10` كليهما، ولا يتضمّن {anchorTerm ranges}`3<...10` أيًا منهما.
ونوع {anchorTerm ranges}`3<...=10` هو {anchorTerm ranges}`Std.Roc Nat`، ونوع {anchorTerm ranges}`3<...10` هو {anchorTerm ranges}`Std.Roo Nat`.
ويحتوي المدى {anchorTerm ranges}`*...5` على الأعداد {anchorTerm ranges}`0` و{anchorTerm ranges}`1` و{anchorTerm ranges}`2` و{anchorTerm ranges}`3` و{anchorTerm ranges}`4`، بينما يحتوي {anchorTerm ranges}`3...*` على كل الأعداد الطبيعية الأكبر من {anchorTerm ranges}`3` أو المساوية له.

والمديات دائمًا بترتيب تصاعدي.
فإذا كان الحدّ السفلي لمدى أكبر من حدّه العلوي، فإنه لا يتضمّن أي قيم، بدلًا من أن يسير بترتيب معكوس.
فمثلًا، {anchorTerm ranges}`10...3` فارغ.

:::paragraph
يمكن استعمال المديات مع حلقات {kw}`for` لأخذ القيم من المدى حين توجد مثيلات لفئات الأنواع المناسبة.
يطبع هذا البرنامج الأعداد الزوجية من أربعة إلى ثمانية:
```anchor fourToEight
def fourToEight : IO Unit := do
  for i in 2...5 do
    IO.println (i * 2)
```
وتشغيله ينتج:
```anchorInfo fourToEightOut
4
6
8
```
ويعرض هذا الحروف من {anchorTerm showLetters}`'l'` إلى {anchorTerm showLetters}`'p'`:
```anchor showLetters
#eval do
  for letter in 'l'...='p' do
    IO.println letter
```
```anchorInfo showLetters
l
m
n
o
p
```
:::


وأخيرًا، تدعم حلقات {kw}`for` المرور على مجموعات متعددة بالتوازي، بالفصل بين عبارات {kw}`in` بفواصل.
ويتوقّف المرور حين تنفد عناصر المجموعة الأولى، فإن التصريح:

```anchor parallelLoop
def parallelLoop := do
  for x in ["currant", "gooseberry", "rowan"], y in 'a'...'e' do
    IO.println (x, y)
```
ينتج ثلاثة أسطر من المُخرَج:
```anchor parallelLoopOut
#eval parallelLoop
```
```anchorInfo parallelLoopOut
(currant, a)
(gooseberry, b)
(rowan, c)
```

تنفّذ بنى بيانات كثيرة نسخة محسَّنة من فئة الأنواع {anchorName ForInIOAllLessThan}`ForIn` تضيف إلى متن الحلقة {term "evidence"}[دليلًا] على أن العنصر أُخذ من المجموعة.
ويمكن استعمالها بإعطاء اسم للدليل قبل اسم العنصر.
تطبع هذه الدالة كل عناصر {term "array"}[مصفوفة] مع {term "index"}[فهارسها]، ويستطيع {term "compiler"}[المترجِم] أن يحدّد أن كل عمليات البحث في المصفوفة آمنة بفضل الدليل {anchorName printArray}`h`:

```anchor printArray
def printArray [ToString α] (xs : Array α) : IO Unit := do
  for h : i in 0...xs.size do
    IO.println s!"{i}:\t{xs[i]}"
```
في هذا المثال، {anchorName printArray}`h` دليل على أن {anchorTerm printArrayEv}`i ∈ 0...xs.size`، ويستطيع {term "tactic"}[التكتيك] الذي يفحص ما إذا كان {anchorTerm printArrayEv}`xs[i]` آمنًا أن يحوّل هذا إلى دليل على أن {anchorTerm printArrayEv}`i < xs.size`.

# {term "mutable variable"}[المتغيّرات القابلة للتغيير]
%%%
tag := "let-mut"
file := "let-mut"
%%%

إضافة إلى {kw}`return` المبكر، و{kw}`if` بلا {kw}`else`، وحلقات {kw}`for`، يدعم Lean متغيّرات محلية قابلة للتغيير داخل كتلة {kw}`do`.
وخلف الكواليس، تصير هذه المتغيّرات القابلة للتغيير بعد إزالة السكر النحوي شفرة مكافئة لـ {anchorName twoStateT}`StateT`، بدلًا من أن تُنفَّذ بمتغيّرات قابلة للتغيير حقًا.
ومرة أخرى، تُستعمل {term "functional programming"}[البرمجة الدالية] لمحاكاة البرمجة الأمرية.

يُدخَل المتغيّر المحلي القابل للتغيير بـ {kw}`let mut` بدلًا من {kw}`let` وحدها.
والتعريف {anchorName two}`two`، الذي يستعمل {term "identity monad"}[موناد الهوية] {anchorName sameBlock}`Id` لإتاحة صياغة {kw}`do` دون إدخال أي آثار، يعدّ إلى {anchorTerm two_spec}`2`:

```anchor two
def two : Nat := Id.run do
  let mut x := 0
  x := x + 1
  x := x + 1
  return x
```
وهذه الشفرة مكافئة لتعريف يستعمل {anchorName twoStateT}`StateT` لإضافة {anchorTerm twoStateT}`1` مرتين:

```anchor twoStateT
def two : Nat :=
  let block : StateT Nat Id Nat := do
    modify (· + 1)
    modify (· + 1)
    return (← get)
  let (result, _finalState) := block 0
  result
```

تعمل المتغيّرات المحلية القابلة للتغيير جيدًا مع كل الميزات الأخرى لترميز {kw}`do` التي توفّر صياغة مريحة لمحوِّلات المونادات.
يعدّ التعريف {anchorName three}`three` عدد العناصر في قائمة من ثلاثة عناصر:

```anchor three
def three : Nat := Id.run do
  let mut x := 0
  for _ in [1, 2, 3] do
    x := x + 1
  return x
```
وبالمثل، يجمع {anchorName six}`six` العناصر في قائمة:

```anchor six
def six : Nat := Id.run do
  let mut x := 0
  for y in [1, 2, 3] do
    x := x + y
  return x
```

وتعدّ {anchorName ListCount}`List.count` عدد العناصر في قائمة التي تحقّق فحصًا ما:

```anchor ListCount
def List.count (p : α → Bool) (xs : List α) : Nat := Id.run do
  let mut found := 0
  for x in xs do
    if p x then found := found + 1
  return found
```

قد تكون المتغيّرات المحلية القابلة للتغيير أيسر استعمالًا وأسهل قراءةً من استعمال محلي صريح لـ {anchorName twoStateT}`StateT`.
لكن ليست لها القوة الكاملة للمتغيّرات القابلة للتغيير غير المقيَّدة في اللغات الأمرية.
وعلى وجه الخصوص، لا يمكن تعديلها إلا في كتلة {kw}`do` التي أُدخلت فيها.
وهذا يعني، مثلًا، أنه لا يمكن أن تحلّ محلّ حلقات {kw}`for` دوال مساعدة عودية مكافئة لها فيما عدا ذلك.
هذه النسخة من {anchorName nonLocalMut}`List.count`:
```anchor nonLocalMut
def List.count (p : α → Bool) (xs : List α) : Nat := Id.run do
  let mut found := 0
  let rec go : List α → Id Unit
    | [] => pure ()
    | y :: ys => do
      if p y then found := found + 1
      go ys
  return found
```
تنتج الخطأ الآتي عند محاولة تغيير {anchorName nonLocalMut}`found`:
```anchorError nonLocalMut
Variable `found` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `found`, consider using `let found` instead
```
وسبب ذلك أن الدالة العودية مكتوبة في موناد الهوية، ولا يُحوَّل بـ {anchorName twoStateT}`StateT` إلا موناد كتلة {kw}`do` التي أُدخل فيها المتغيّر.

# ما الذي يُعدّ كتلة {kw}`do`؟
%%%
tag := "do-block-boundaries"
file := "do-block-boundaries"
%%%

لا تنطبق كثير من ميزات ترميز {kw}`do` إلا على كتلة {kw}`do` واحدة.
فالإرجاع المبكر يُنهي الكتلة الحالية، والمتغيّرات القابلة للتغيير لا يمكن تغييرها إلا في الكتلة التي عُرِّفت فيها.
ولاستعمالها بفاعلية، من المهم معرفة ما يُعدّ «الكتلة نفسها».

وعمومًا، تُعدّ كتلةً الكتلةُ {term "indentation"}[المُزاحة] التي تلي الكلمة المفتاحية {kw}`do`، والتعليمات المتتالية الواقعة تحتها مباشرةً جزء من تلك الكتلة.
أما التعليمات الواقعة في كتل مستقلة محتواة مع ذلك في كتلة ما فلا تُعدّ جزءًا من هذه الكتلة.
لكن القواعد التي تحكم ما يُعدّ بالضبط الكتلة نفسها دقيقة بعض الشيء، لذا تلزم بعض الأمثلة.
ويمكن اختبار الطبيعة الدقيقة للقواعد بإعداد برنامج فيه متغيّر قابل للتغيير ورؤية المواضع التي يُسمح فيها بالتغيير.
في هذا البرنامج تغيير يقع بوضوح في الكتلة نفسها التي فيها المتغيّر القابل للتغيير:

```anchor sameBlock
example : Id Unit := do
  let mut x := 0
  x := x + 1
```

حين يقع تغيير في كتلة {kw}`do` هي جزء من تعليمة {kw}`let` تعرّف اسمًا باستعمال {lit}`:=`، فإنه لا يُعدّ جزءًا من الكتلة:
```anchor letBodyNotBlock
example : Id Unit := do
  let mut x := 0
  let other := do
    x := x + 1
  other
```
```anchorError letBodyNotBlock
Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
```
لكن كتلة {kw}`do` الواقعة تحت تعليمة {kw}`let` تعرّف اسمًا باستعمال {lit}`←` تُعدّ جزءًا من الكتلة المحيطة.
فالبرنامج الآتي مقبول:

```anchor letBodyArrBlock
example : Id Unit := do
  let mut x := 0
  let other ← do
    x := x + 1
  pure other
```

وبالمثل، كتل {kw}`do` الواقعة وسائطَ للدوال مستقلة عن الكتل المحيطة بها.
فالبرنامج الآتي غير مقبول:
```anchor funArgNotBlock
example : Id Unit := do
  let mut x := 0
  let addFour (y : Id Nat) := Id.run y + 4
  addFour do
    x := 5
```
```anchorError funArgNotBlock
Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
```

وإذا كانت الكلمة المفتاحية {kw}`do` زائدة تمامًا، فإنها لا تُدخل كتلة جديدة.
فهذا البرنامج مقبول، ومكافئ للبرنامج الأول في هذا القسم:

```anchor collapsedBlock
example : Id Unit := do
  let mut x := 0
  do x := x + 1
```

وتُعدّ محتويات الفروع الواقعة تحت {kw}`do` (مثل التي تُدخلها {kw}`match` أو {kw}`if`) جزءًا من الكتلة المحيطة، سواء أُضيفت {kw}`do` زائدة أم لا.
فالبرامج الآتية كلها مقبولة:

```anchor ifDoSame
example : Id Unit := do
  let mut x := 0
  if x > 2 then
    x := x + 1
```

```anchor ifDoDoSame
example : Id Unit := do
  let mut x := 0
  if x > 2 then do
    x := x + 1
```

```anchor matchDoSame
example : Id Unit := do
  let mut x := 0
  match true with
  | true => x := x + 1
  | false => x := 17
```

```anchor matchDoDoSame
example : Id Unit := do
  let mut x := 0
  match true with
  | true => do
    x := x + 1
  | false => do
    x := 17
```
وبالمثل، {kw}`do` التي تقع جزءًا من صياغة {kw}`for` و{kw}`unless` ليست إلا جزءًا من صياغتهما، ولا تُدخل كتلة {kw}`do` جديدة.
فهذه البرامج مقبولة أيضًا:

```anchor doForSame
example : Id Unit := do
  let mut x := 0
  for y in 1...5 do
   x := x + y
```

```anchor doUnlessSame
example : Id Unit := do
  let mut x := 0
  unless 1 < 5 do
    x := x + 1
```


# برمجة أمرية أم دالية؟
%%%
tag := none
%%%

تسمح الميزات الأمرية التي يوفّرها ترميز {kw}`do` في Lean لبرامج كثيرة بأن تشبه كثيرًا نظيراتها في لغات مثل Rust أو Java أو C#‎.
وهذا الشبه مريح جدًا عند نقل {term "algorithm"}[خوارزمية] أمرية إلى Lean، وبعض المهام يكون التفكير فيها بطريقة أمرية هو الأكثر طبيعية.
يتيح إدخال المونادات ومحوِّلات المونادات كتابة برامج أمرية في لغات دالية نقية، ويسمح ترميز {kw}`do`، بوصفه صياغة متخصّصة للمونادات (التي قد تُحوَّل محليًا)، للمبرمجين الداليين بالجمع بين مزيّتين: مبادئ الاستدلال القوية التي تتيحها {term "immutability"}[عدم القابلية للتغيير] والتحكّم المحكم في الآثار المتاحة عبر {term "type system"}[نظام الأنواع]، مع صياغة ومكتبات تجعل البرامج التي تستعمل الآثار مألوفة المظهر وسهلة القراءة.
وتجعل المونادات ومحوِّلات المونادات المفاضلة بين البرمجة الدالية والبرمجة الأمرية مسألة منظور.


# تمارين
%%%
tag := "monad-transformer-do-exercises"
file := "monad-transformer-do-exercises"
%%%

 * أعِد كتابة {lit}`doug` بحيث يستعمل {kw}`for` بدلًا من الدالة {anchorName doList (module:=DirTree)}`doList`.
 * هل هناك فرص أخرى لاستعمال الميزات المقدَّمة في هذا القسم لتحسين الشفرة؟ إن كان الأمر كذلك، فاستعملها!
