module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads.Do"

#doc (Manual) "{term \"notation\"}[ترميز] {kw}`do` لـ {term \"monad\"}[المونادات]" =>
%%%
tag := "monad-do-notation"
file := "monad-do-notation"
%%%

مع أن {term "API"}[واجهات البرمجة] المبنية على المونادات قوية جدًا، فإن الاستعمال الصريح لـ {lit}`>>=` مع {term "anonymous function"}[الدوال المجهولة] يبقى مزدحمًا بعض الشيء.
وكما تُستعمل {term "infix operator"}[المؤثِّرات الوسطية] بدلًا من الاستدعاءات الصريحة لـ {anchorName names}`HAdd.hAdd`، يوفّر Lean {term "syntax"}[صياغة] للمونادات تُسمّى _ترميز {kw}`do`_ يمكن أن تجعل البرامج التي تستعمل المونادات أسهل قراءةً وكتابةً.
وهو ترميز {kw}`do` نفسه تمامًا الذي يُستعمل لكتابة البرامج في {anchorName names}`IO`، و{anchorName names}`IO` موناد أيضًا.

في {ref "hello-world"}[مرحبًا بالعالم!]، تُستعمل صياغة {kw}`do` لتركيب {term "IO action"}[إجراءات] {anchorName names}`IO`، لكن معنى هذه البرامج يُشرح مباشرةً.
وفهم كيفية البرمجة بالمونادات يعني أنه يمكن الآن شرح {kw}`do` بدلالة كيفية ترجمتها إلى استعمالات لمؤثِّرات الموناد الأساسية.

تُستعمل الترجمة الأولى لـ {kw}`do` حين تكون {term "statement (programming)"}[التعليمة] الوحيدة في {kw}`do` تعبيرًا واحدًا {anchorName doSugar1a}`E`.
في هذه الحالة، تُحذف {kw}`do`، فإن
```anchor doSugar1a
do E
```
يُترجم إلى
```anchor doSugar1b
E
```

وتُستعمل الترجمة الثانية حين تكون التعليمة الأولى في {kw}`do` تعليمة {kw}`let` بسهم، تربط {term "local variable"}[متغيّرًا محليًا].
وهذا يُترجم إلى استعمال {lit}`>>=` مع دالة تربط المتغيّر نفسه تمامًا، فإن
```anchor doSugar2a
 do let x ← E₁
    Stmt
    …
    Eₙ
```
يُترجم إلى
```anchor doSugar2b
E₁ >>= fun x =>
  do Stmt
     …
     Eₙ
```

وحين تكون التعليمة الأولى في كتلة {kw}`do` تعبيرًا، فإنها تُعدّ إجراءً مونادياً يُرجع {anchorName names}`Unit`، فتطابق الدالة المُنشئ {anchorName names}`Unit`، وإن
```anchor doSugar3a
  do E₁
     Stmt
     …
     Eₙ
```
يُترجم إلى
```anchor doSugar3b
E₁ >>= fun () =>
  do Stmt
     …
     Eₙ
```

وأخيرًا، حين تكون التعليمة الأولى في كتلة {kw}`do` تعليمة {kw}`let` تستعمل {lit}`:=`، يكون الشكل المترجَم تعبير let عاديًا، فإن
```anchor doSugar4a
do let x := E₁
   Stmt
   …
   Eₙ
```
يُترجم إلى
```anchor doSugar4b
let x := E₁
do Stmt
   …
   Eₙ
```

:::paragraph
يبدو تعريف {anchorName firstThirdFifthSeventhMonad (module := Examples.Monads.Class)}`firstThirdFifthSeventh` الذي يستعمل الفئة {anchorName firstThirdFifthSeventhMonad (module := Examples.Monads.Class)}`Monad` هكذا:

```anchor firstThirdFifthSeventhMonad (module := Examples.Monads.Class)
def firstThirdFifthSeventh [Monad m] (lookup : List α → Nat → m α)
    (xs : List α) : m (α × α × α × α) :=
  lookup xs 0 >>= fun first =>
  lookup xs 2 >>= fun third =>
  lookup xs 4 >>= fun fifth =>
  lookup xs 6 >>= fun seventh =>
  pure (first, third, fifth, seventh)
```
وباستعمال ترميز {kw}`do`، يصبح أسهل قراءةً بكثير:
```anchor firstThirdFifthSeventhDo
def firstThirdFifthSeventh [Monad m] (lookup : List α → Nat → m α)
    (xs : List α) : m (α × α × α × α) := do
  let first ← lookup xs 0
  let third ← lookup xs 2
  let fifth ← lookup xs 4
  let seventh ← lookup xs 6
  pure (first, third, fifth, seventh)
```
:::

:::paragraph
من دون {term "type class"}[فئة الأنواع] {anchorName mapM}`Monad`، كُتبت الدالة {anchorName numberMonadicish (module := Examples.Monads)}`number` التي ترقّم عُقد {term "tree"}[شجرة] هكذا:

```anchor numberMonadicish (module := Examples.Monads)
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => ok BinTree.leaf
    | BinTree.branch left x right =>
      helper left ~~> fun numberedLeft =>
      get ~~> fun n =>
      set (n + 1) ~~> fun () =>
      helper right ~~> fun numberedRight =>
      ok (BinTree.branch numberedLeft (n, x) numberedRight)
  (helper t 0).snd
```
ومع {anchorName mapM}`Monad` و{kw}`do`، يصبح تعريفها أقل ازدحامًا بكثير:

```anchor numberDo
def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => pure BinTree.leaf
    | BinTree.branch left x right => do
      let numberedLeft ← helper left
      let n ← get
      set (n + 1)
      let numberedRight ← helper right
      ok (BinTree.branch numberedLeft (n, x) numberedRight)
  (helper t 0).snd
```
:::

كل التسهيلات التي توفّرها {kw}`do` مع {anchorName names}`IO` متاحة أيضًا عند استعمالها مع مونادات أخرى.
فمثلًا، تعمل {term "nested action"}[الإجراءات المتداخلة] أيضًا في أي موناد.
كان التعريف الأصلي لـ {anchorName mapM (module:=Examples.Monads.Class)}`mapM`:

```anchor mapM (module := Examples.Monads.Class)
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs =>
    f x >>= fun hd =>
    mapM f xs >>= fun tl =>
    pure (hd :: tl)
```
وبترميز {kw}`do`، يمكن كتابته هكذا:

```anchor mapM
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs => do
    let hd ← f x
    let tl ← mapM f xs
    pure (hd :: tl)
```
واستعمال الإجراءات المتداخلة يجعله تقريبًا بقِصَر {anchorName names}`map` الأصلية غير المونادية:

```anchor mapMNested
def mapM [Monad m] (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs => do
    pure ((← f x) :: (← mapM f xs))
```
وباستعمال الإجراءات المتداخلة، يمكن جعل {anchorName numberDoShort}`number` أوجز بكثير:

```anchor numberDoShort
def increment : State Nat Nat := do
  let n ← get
  set (n + 1)
  pure n

def number (t : BinTree α) : BinTree (Nat × α) :=
  let rec helper : BinTree α → State Nat (BinTree (Nat × α))
    | BinTree.leaf => pure BinTree.leaf
    | BinTree.branch left x right => do
      pure
        (BinTree.branch
          (← helper left)
          ((← increment), x)
          (← helper right))
  (helper t 0).snd
```



# تمارين
%%%
tag := "monad-do-notation-exercises"
file := "monad-do-notation-exercises"
%%%

 * أعِد كتابة {anchorName evaluateM (module:=Examples.Monads.Class)}`evaluateM` ودوالها المساعدة وحالات الاستعمال المحدّدة المختلفة باستعمال ترميز {kw}`do` بدلًا من الاستدعاءات الصريحة لـ {lit}`>>=`.
 * أعِد كتابة {anchorName firstThirdFifthSeventhDo}`firstThirdFifthSeventh` باستعمال الإجراءات المتداخلة.
