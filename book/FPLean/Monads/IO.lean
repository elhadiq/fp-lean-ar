module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.IO"

#doc (Manual) "{term \"monad\"}[الموناد] IO" =>
%%%
tag := "io-monad"
file := "io-monad"
%%%

يمكن فهم {anchorName names}`IO` بوصفه مونادًا من منظورين، وُصفا في القسم عن {ref "running-a-program"}[تشغيل البرامج].
ويمكن لكلٍّ منهما أن يساعد على فهم معنى {anchorName names}`pure` و{anchorName names}`bind` من أجل {anchorName names}`IO`.

من المنظور الأول، {term "IO action"}[إجراء] {anchorName names}`IO` تعليمة موجَّهة إلى {term "run-time system"}[نظام وقت التشغيل] في Lean.
فمثلًا، قد تكون التعليمة «اقرأ سلسلة نصية من {term "file descriptor"}[واصف الملف] هذا، ثم أعِد استدعاء شفرة Lean النقية مع السلسلة النصية».
وهذا المنظور منظور _خارجي_، ينظر إلى البرنامج من منظور {term "operating system"}[نظام التشغيل].
في هذه الحالة، {anchorName names}`pure` إجراء {anchorName names}`IO` لا يطلب أي {term "effect"}[آثار] من نظام وقت التشغيل (RTS)، و{anchorName names}`bind` توجّه نظام وقت التشغيل إلى تنفيذ عملية قد يكون لها آثار أولًا، ثم استدعاء بقية البرنامج مع القيمة الناتجة.

ومن المنظور الثاني، إجراء {anchorName names}`IO` يحوّل العالم كله.
فإجراءات {anchorName names}`IO` نقية في الحقيقة، لأنها تتلقّى عالمًا فريدًا {term "argument"}[وسيطًا] ثم تُرجع العالم المعدَّل.
وهذا المنظور منظور _داخلي_ يطابق كيفية تمثيل {anchorName names}`IO` داخل Lean.
يُمثَّل العالم في Lean {term "token"}[رمزًا مميَّزًا]، والموناد {anchorName names}`IO` مبني بحيث يضمن أن كل رمز مميَّز يُستعمل مرة واحدة بالضبط.

لرؤية كيفية عمل ذلك، قد يكون من المفيد نزع التعريفات واحدًا تلو الآخر.
يكشف الأمر {kw}`#print` البنية الداخلية لأنواع البيانات والتعريفات في Lean.
فمثلًا،
```anchor printNat
#print Nat
```
ينتج
```anchorInfo printNat
inductive Nat : Type
number of parameters: 0
constructors:
Nat.zero : Nat
Nat.succ : Nat → Nat
```
و
```anchor printStringToLower
#print String.toLower
```
ينتج
```anchorInfo printStringToLower
def String.toLower : String → String :=
fun s => String.map Char.toLower s
```

أحيانًا، يتضمّن خرج {kw}`#print` ميزات من Lean لم تُعرض بعد في هذا الكتاب.
فمثلًا،
```anchor printListHeadHuh
#print List.head?
```
ينتج
```anchorInfo printListHeadHuh
def List.head?.{u} : {α : Type u} → List α → Option α :=
fun {α} x =>
  match x with
  | [] => none
  | a :: tail => some a
```
الذي يتضمّن {lit}`.{u}` بعد اسم التعريف، ويعلّق على الأنواع بـ {anchorTerm names}`Type u` بدلًا من {anchorTerm names}`Type` فقط.
ويمكن تجاهل هذا بأمان في الوقت الحالي.

طباعة تعريف {anchorName names}`IO` تُظهر أنه معرَّف بدلالة {term "structure"}[بنى] أبسط:
```anchor printIO
#print IO
```
```anchorInfo printIO
@[reducible] def IO : Type → Type :=
EIO IO.Error
```
يمثّل {anchorName printIOError}`IO.Error` كل الأخطاء التي يمكن أن يرميها إجراء {anchorName names}`IO`:
```anchor printIOError
#print IO.Error
```
```anchorInfo printIOError
inductive IO.Error : Type
number of parameters: 0
constructors:
IO.Error.alreadyExists : Option String → UInt32 → String → IO.Error
IO.Error.otherError : UInt32 → String → IO.Error
IO.Error.resourceBusy : UInt32 → String → IO.Error
IO.Error.resourceVanished : UInt32 → String → IO.Error
IO.Error.unsupportedOperation : UInt32 → String → IO.Error
IO.Error.hardwareFault : UInt32 → String → IO.Error
IO.Error.unsatisfiedConstraints : UInt32 → String → IO.Error
IO.Error.illegalOperation : UInt32 → String → IO.Error
IO.Error.protocolError : UInt32 → String → IO.Error
IO.Error.timeExpired : UInt32 → String → IO.Error
IO.Error.interrupted : String → UInt32 → String → IO.Error
IO.Error.noFileOrDirectory : String → UInt32 → String → IO.Error
IO.Error.invalidArgument : Option String → UInt32 → String → IO.Error
IO.Error.permissionDenied : Option String → UInt32 → String → IO.Error
IO.Error.resourceExhausted : Option String → UInt32 → String → IO.Error
IO.Error.inappropriateType : Option String → UInt32 → String → IO.Error
IO.Error.noSuchThing : Option String → UInt32 → String → IO.Error
IO.Error.unexpectedEof : IO.Error
IO.Error.userError : String → IO.Error
```
يمثّل {anchorTerm names}`EIO ε α` إجراءات {anchorName names}`IO` التي إما أن تنتهي بخطأ من النوع {anchorName names}`ε` وإما أن تنجح بقيمة من النوع {anchorName names}`α`.
وهذا يعني أن الموناد {anchorName names}`IO`، مثل الموناد {anchorTerm names}`Except ε`، يتضمّن القدرة على تعريف معالجة الأخطاء و{term "exception"}[الاستثناءات].

وبنزع طبقة أخرى، فإن {anchorName names}`EIO` نفسه معرَّف بدلالة بنية أبسط:
```anchor printEIO
#print EIO
```
```anchorInfo printEIO
def EIO : Type → Type → Type :=
fun ε α => EST ε IO.RealWorld α
```
يتضمّن الموناد {anchorName printEStateM}`EST` الأخطاء و{term "state"}[الحالة] معًا، فهو يشبه تركيبًا من {anchorName names}`Except` و{anchorName State (module := Examples.Monads)}`State`.
وهو معرَّف باستعمال نوع آخر، {anchorName printEStateMResult}`EST.Out`:
```anchor printEStateM
#print EST
```
```anchorInfo printEStateM
def EST : Type → Type → Type → Type :=
fun ε σ α => Void σ → EST.Out ε σ α
```
وبعبارة أخرى، البرنامج الذي نوعه {anchorTerm EStateMNames}`EST ε σ α` دالة تقبل حالة ابتدائية من النوع {anchorName EStateMNames}`σ` وتُرجع {anchorTerm EStateMNames}`EST.Out ε σ α`.
والحالة مغلَّفة في النوع {anchorName VoidSigma}`Void`، وهو عنصر أولي داخلي يجعل القيمة تُمحى من الشفرة المترجَمة؛ وتمثيل {anchorTerm VoidSigma}`Void σ` هو نفسه تمثيل {anchorName save (module:=Examples.Monads)}`Unit`.

يشبه {anchorName EStateMNames}`EST.Out` تعريف {anchorName names}`Except` كثيرًا، بمُنشئ يدلّ على انتهاء ناجح ومُنشئ يدلّ على خطأ:
```anchor printEStateMResult
#print EST.Out
```
```anchorInfo printEStateMResult
inductive EST.Out : Type → Type → Type → Type
number of parameters: 3
constructors:
EST.Out.ok : {ε σ α : Type} → α → Void σ → EST.Out ε σ α
EST.Out.error : {ε σ α : Type} → ε → Void σ → EST.Out ε σ α
```
تمامًا مثل {anchorTerm Except (module:=Examples.Monads)}`Except ε α`، يتضمّن المُنشئ {anchorName names (show := ok)}`EST.Out.ok` نتيجة من النوع {anchorName Except (module:=Examples.Monads)}`α`، ويتضمّن المُنشئ {anchorName names (show := error)}`EST.Out.error` استثناءً من النوع {anchorName Except (module:=Examples.Monads)}`ε`.
وخلافًا لـ {anchorName names}`Except`، لكلا المُنشئَين {term "field"}[حقل] حالة إضافي يتضمّن الحالة النهائية للحساب.

يتطلّب مثيل {anchorName names}`Monad` من أجل {anchorTerm names}`EST ε σ` الدالتين {anchorName names}`pure` و{anchorName names}`bind`.
وتمامًا كما في {anchorName State (module:=Examples.Monads)}`State`، يقبل تنفيذ {anchorName names}`pure` من أجل {anchorName names}`EST` حالة ابتدائية ويُرجعها دون تغيير، وتمامًا كما في {anchorName names}`Except`، فإنه يُرجع وسيطه في المُنشئ {anchorName names (show := ok)}`EST.Out.ok`:
```anchor printEStateMpure
#print EST.pure
```
```anchorInfo printEStateMpure
protected def EST.pure : {α ε σ : Type} → α → EST ε σ α :=
fun {α ε σ} a s => EST.Out.ok a s
```
تعني {kw}`protected` أن الاسم الكامل {anchorName printEStateMpure}`EST.pure` لازم حتى لو فُتح {term "namespace"}[فضاء الأسماء] {anchorName names}`EST`.

وبالمثل، تأخذ {anchorName names}`bind` من أجل {anchorName names}`EST` حالة ابتدائية وسيطًا.
وتمرّر هذه الحالة الابتدائية إلى إجرائها الأول.
ثم تفحص، مثل {anchorName names}`bind` من أجل {anchorName names}`Except`، ما إذا كانت النتيجة خطأً.
فإن كانت كذلك، يُرجَع الخطأ دون تغيير ويبقى الوسيط الثاني لـ {anchorName names}`bind` غير مستعمل.
وإن كانت النتيجة نجاحًا، يُطبَّق الوسيط الثاني على القيمة المُرجَعة وعلى الحالة الناتجة كلتيهما.
```anchor printEStateMbind
#print EST.bind
```
```anchorInfo printEStateMbind
protected def EST.bind : {ε σ α β : Type} → EST ε σ α → (α → EST ε σ β) → EST ε σ β :=
fun {ε σ α β} x f s =>
  match x s with
  | EST.Out.ok a s => f a s
  | EST.Out.error e s => EST.Out.error e s
```

بجمع كل هذا، فإن {anchorName names}`IO` موناد يتتبّع الحالة والأخطاء في آن واحد.
ومجموعة الأخطاء المتاحة هي التي يعطيها نوع البيانات {anchorName printIOError}`IO.Error`، الذي له مُنشئات تصف أشياء كثيرة يمكن أن تسوء في برنامج.
والحالة نوع يمثّل العالم الحقيقي، يُسمّى {anchorTerm RealWorld}`IO.RealWorld`.
وكل إجراء {anchorName names}`IO` أساسي يتلقّى هذا العالم الحقيقي ويُرجع عالمًا آخر، مقرونًا إما بخطأ وإما بنتيجة.
وفي {anchorName names}`IO`، تُرجع {anchorName names}`pure` العالم دون تغيير، بينما تمرّر {anchorName names}`bind` العالم المعدَّل من إجراء إلى الإجراء التالي.

ولأن الكون كله لا يتّسع في ذاكرة الحاسوب، فإن العالم المُمرَّر ليس إلا تمثيلًا.
وما دامت رموز العالم المميَّزة لا يُعاد استعمالها، فإن التمثيل آمن.
والنوع {anchorTerm RealWorld}`IO.RealWorld` نوع أولي تافه لا يحتاج إلى أي تمثيل على الإطلاق، لأنه لا يُستعمل إلا داخل {anchorName VoidSigma}`Void`.
