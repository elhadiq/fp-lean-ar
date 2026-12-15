module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Conveniences"

#doc (Manual) "تسهيلات إضافية" =>
%%%
tag := "monad-transformer-conveniences"
file := "monad-transformer-conveniences"
%%%

# {term "pipeline operator"}[مؤثِّرات الأنابيب]
%%%
tag := "pipe-operators"
file := "pipe-operators"
%%%

تُكتب {term "function"}[الدوال] عادةً قبل {term "argument"}[وسائطها].
وعند قراءة برنامج من اليسار إلى اليمين، يعزّز هذا نظرة يكون فيها _{term "output"}[مُخرَج]_ الدالة هو الأهم؛ فللدالة هدف تحقّقه (أي قيمة تحسبها)، وهي تتلقّى وسائط تعينها على ذلك.
لكن بعض البرامج أسهل فهمًا بدلالة {term "input"}[مُدخَل] يُصقل على مراحل متتالية لإنتاج المُخرَج.
ومن أجل هذه المواقف، يوفّر Lean مؤثِّر _أنابيب_ (pipeline) يشبه الذي توفّره F#‎.
ومؤثِّرات الأنابيب مفيدة في المواقف نفسها التي تفيد فيها {term "macro"}[وحدات الماكرو] الخاصة بالتسلسل في Clojure.

التعبير {anchorTerm pipelineShort}`E₁ |> E₂` اختصار لـ {anchorTerm pipelineShort}`E₂ E₁`.
فمثلًا، تقييم:
```anchor some5
#eval some 5 |> toString
```
ينتج:
```anchorInfo some5
"(some 5)"
```
ومع أن هذا التغيير في موضع التركيز قد يجعل قراءة بعض البرامج أيسر، فإن الأنابيب تُظهر قيمتها الحقيقية حين تحتوي على مكوّنات كثيرة.

فبالتعريف:

```anchor times3
def times3 (n : Nat) : Nat := n * 3
```
ينتج خط الأنابيب الآتي:
```anchor itIsFive
#eval 5 |> times3 |> toString |> ("It is " ++ ·)
```
ما يأتي:
```anchorInfo itIsFive
"It is 15"
```
وبوجه أعمّ، سلسلة الأنابيب {anchorTerm pipeline}`E₁ |> E₂ |> E₃ |> E₄` اختصار لتطبيقات الدوال المتداخلة {anchorTerm pipeline}`E₄ (E₃ (E₂ E₁))`.

ويمكن أيضًا كتابة الأنابيب معكوسة.
وفي هذه الحالة، لا تضع موضوع تحويل البيانات أولًا؛ لكن في الحالات التي تشكّل فيها {term "parentheses"}[الأقواس] المتداخلة الكثيرة تحديًا للقرّاء، يمكنها أن توضّح خطوات التطبيق.
وكان يمكن كتابة المثال السابق على نحو مكافئ هكذا:
```anchor itIsAlsoFive
#eval ("It is " ++ ·) <| toString <| times3 <| 5
```
وهو اختصار لـ:
```anchor itIsAlsoFiveParens
#eval ("It is " ++ ·) (toString (times3 5))
```

{term "dot notation"}[ترميز النقطة] للطرائق في Lean، الذي يستعمل اسم النوع الواقع قبل النقطة لتحديد {term "namespace"}[فضاء أسماء] المؤثِّر الواقع بعدها، يخدم غرضًا مشابهًا للأنابيب.
فحتى من دون مؤثِّر الأنابيب، يمكن كتابة {anchorTerm listReverse}`[1, 2, 3].reverse` بدلًا من {anchorTerm listReverse}`List.reverse [1, 2, 3]`.
لكن مؤثِّر الأنابيب مفيد أيضًا للدوال المكتوبة بالنقطة عند استعمال كثير منها.
فيمكن أيضًا كتابة {anchorTerm listReverseDropReverse}`([1, 2, 3].reverse.drop 1).reverse` هكذا: {anchorTerm listReverseDropReverse}`[1, 2, 3] |> List.reverse |> List.drop 1 |> List.reverse`.
وتتجنّب هذه النسخة الاضطرار إلى وضع التعابير بين أقواس لمجرد أنها تقبل وسائط، وتستعيد يُسر سلسلة استدعاءات الطرائق في لغات مثل Kotlin أو C#‎.
لكنها لا تزال تتطلّب كتابة فضاء الأسماء يدويًا.
وتسهيلًا أخيرًا، يوفّر Lean مؤثِّر «نقطة الأنابيب»، الذي يجمّع الدوال كما يفعل مؤثِّر الأنابيب لكنه يستعمل اسم النوع لتحديد فضاءات الأسماء.
وباستعمال «نقطة الأنابيب»، يمكن إعادة كتابة المثال إلى {anchorTerm listReverseDropReversePipe}`[1, 2, 3] |>.reverse |>.drop 1 |>.reverse`.

# {term "infinite loop"}[الحلقات اللانهائية]
%%%
tag := "infinite-loops"
file := "infinite-loops"
%%%

داخل {term "do block"}[كتلة] {kw}`do`، تُدخل {term "keyword"}[الكلمة المفتاحية] {kw}`repeat` حلقة لانهائية.
فمثلًا، يمكن أن يستعملها برنامج يطبع السلسلة النصية {anchorTerm spam}`"Spam!"` بلا توقّف:

```anchor spam
def spam : IO Unit := do
  repeat IO.println "Spam!"
```
تدعم حلقة {kw}`repeat` التعليمتين {kw}`break` و{kw}`continue`، تمامًا مثل حلقات {kw}`for`.

تستعمل الدالة {anchorName dump (module := FelineLib)}`dump` من {ref "streams"}[تنفيذ {lit}`feline`] {term "recursive function"}[دالة عودية] لتعمل إلى الأبد:
```anchor dump (module := FelineLib)
partial def dump (stream : IO.FS.Stream) : IO Unit := do
  let buf ← stream.read bufsize
  if buf.isEmpty then
    pure ()
  else
    let stdout ← IO.getStdout
    stdout.write buf
    dump stream
```
ويمكن اختصار هذه الدالة كثيرًا باستعمال {kw}`repeat`:

```anchor dump
def dump (stream : IO.FS.Stream) : IO Unit := do
  let stdout ← IO.getStdout
  repeat do
    let buf ← stream.read bufsize
    if buf.isEmpty then break
    stdout.write buf
```

ولا يلزم التصريح بأن {anchorName spam}`spam` أو {anchorName dump}`dump` هي {kw}`partial` لأنهما ليستا نفسيهما عوديتين إلى ما لا نهاية.
بل تستفيد {kw}`repeat` من نوع مثيل {anchorTerm names}`ForM` الخاص به هو {kw}`partial`.
و{term "partiality"}[الجزئية] لا «تُعدي» الدوال المستدعية.

# حلقات while
%%%
tag := "while-loops"
file := "while-loops"
%%%

عند البرمجة بمتغيّرات محلية قابلة للتغيير، يمكن أن تكون حلقات {kw}`while` بديلًا مريحًا عن {kw}`repeat` مع {kw}`break` يحرسها {kw}`if`:

```anchor dumpWhile
def dump (stream : IO.FS.Stream) : IO Unit := do
  let stdout ← IO.getStdout
  let mut buf ← stream.read bufsize
  while not buf.isEmpty do
    stdout.write buf
    buf ← stream.read bufsize
```
خلف الكواليس، {kw}`while` ليست إلا {term "notation"}[ترميزًا] أبسط لـ {kw}`repeat`.
