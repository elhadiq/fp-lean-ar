module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "DirTree"

#doc (Manual) "الجمع بين IO والقارئ" =>
%%%
tag := "io-reader"
file := "io-reader"
%%%

من الحالات التي قد يفيد فيها {term "reader monad"}[موناد القارئ] وجود ما يشبه «الإعدادات الحالية» للتطبيق، تُمرَّر عبر {term "recursive call"}[استدعاءات عودية] كثيرة.
ومن أمثلة هذه البرامج {lit}`tree`، الذي يطبع على نحو عودي الملفات الموجودة في {term "directory"}[الدليل] الحالي وأدلّته الفرعية، مبيّنًا بنيتها {term "tree"}[الشجرية] باستعمال {term "character"}[المحارف].
ونسخة {lit}`tree` في هذا الفصل، المسمّاة {lit}`doug` نسبةً إلى شجرة تنّوب دوغلاس (Douglas Fir) العظيمة التي تزيّن الساحل الغربي لأمريكا الشمالية، تتيح الاختيار بين محارف {term "unicode"}[يونيكود] لرسم الإطارات وما يكافئها من محارف {term "ASCII"}[أسكي] عند بيان بنية الأدلّة.


فمثلًا، تُنشئ {term "command"}[الأوامر] الآتية بنية أدلّة وبعض الملفات الفارغة في دليل يُسمّى {lit}`doug-demo`:
```commands doug "doug-demo"
$$ cd doug-demo
$ mkdir -p a/b/c
$ mkdir -p a/d
$ mkdir -p a/e/f
$ touch a/b/hello
$ touch a/d/another-file
$ touch a/e/still-another-file-again
```
وتشغيل {lit}`doug` ينتج ما يأتي:
```commands doug "doug-demo"
$ doug
├── doug-demo/
│   ├── a/
│   │   ├── b/
│   │   │   ├── c/
│   │   │   ├── hello
│   │   ├── d/
│   │   │   ├── another-file
│   │   ├── e/
│   │   │   ├── f/
│   │   │   ├── still-another-file-again
```

# التنفيذ
%%%
tag := "reader-io-implementation"
file := "reader-io-implementation"
%%%

داخليًا، يمرّر {lit}`doug` قيمة {term "configuration"}[إعدادات] نزولًا وهو يجتاز بنية الأدلّة اجتيازًا عوديًا.
وتحتوي هذه الإعدادات على {term "field"}[حقلين]: يحدّد {anchorName Config}`useASCII` ما إذا كانت ستُستعمل محارف يونيكود لرسم الإطارات أم محارف أسكي من خطوط رأسية وشرطات لبيان البنية، ويحتوي {anchorName Config}`currentPrefix` على {term "string"}[سلسلة نصية] تُضاف في بداية كل سطر من {term "output"}[المُخرَج].
وكلما تعمّق الدليل الحالي، راكمت السلسلة {term "prefix"}[السابقة] علامات على الوجود داخل دليل.
والإعدادات {term "structure"}[بنية]:

```anchor Config
structure Config where
  useASCII : Bool := false
  currentPrefix : String := ""
```
ولهذه البنية تعريفات افتراضية لكلا الحقلين.
وتستعمل {anchorName Config}`Config` الافتراضية عرض يونيكود دون سابقة.

:::paragraph
سيحتاج المستعملون الذين يستدعون {lit}`doug` إلى أن يكون بإمكانهم توفير {term "command-line argument"}[وسائط سطر الأوامر].
ومعلومات الاستعمال كما يأتي:

```anchor usage
def usage : String :=
  "Usage: doug [--ascii]
Options:
\t--ascii\tUse ASCII characters to display the directory structure"
```
وبناءً على ذلك، يمكن بناء الإعدادات بفحص {term "list"}[قائمة] من وسائط سطر الأوامر:

```anchor configFromArgs
def configFromArgs : List String → Option Config
  | [] => some {} -- both fields default
  | ["--ascii"] => some {useASCII := true}
  | _ => none
```
:::

الدالة {anchorName OldMain}`main` {term "wrapper"}[غلاف] حول دالة داخلية تؤدّي العمل، تُسمّى {anchorName OldMain}`dirTree`، تعرض محتويات دليل باستعمال إعدادات.
وقبل استدعاء {anchorName OldMain}`dirTree`، تتولّى {anchorName OldMain}`main` معالجة وسائط سطر الأوامر.
ويجب عليها أيضًا إرجاع {term "exit code"}[رمز الخروج] المناسب إلى {term "operating system"}[نظام التشغيل]:

```anchor OldMain
def main (args : List String) : IO UInt32 := do
  match configFromArgs args with
  | some config =>
    dirTree config (← IO.currentDir)
    pure 0
  | none =>
    IO.eprintln s!"Didn't understand argument(s) {" ".separate args}\n"
    IO.eprintln usage
    pure 1
```
{anchorName OldMain}`IO.eprintln` نسخة من {anchorName OldShowFile}`IO.println` تكتب في {term "standard error"}[الخطأ القياسي].

لا ينبغي عرض كل {term "path"}[المسارات] في شجرة الأدلّة.
وعلى وجه الخصوص، ينبغي تخطّي الملفات المسمّاة {lit}`.` أو {lit}`..`، لأنها في الواقع ميزات تُستعمل للتنقّل وليست ملفات _بالمعنى الدقيق_.
والملفات التي ينبغي عرضها نوعان: ملفات عادية وأدلّة:

```anchor Entry
inductive Entry where
  | file : String → Entry
  | dir : String → Entry
```
لتحديد ما إذا كان ينبغي عرض ملف، وأي نوع من المدخلات هو، يستعمل {lit}`doug` الدالة {anchorName toEntry}`toEntry`:

```anchor toEntry
def toEntry (path : System.FilePath) : IO (Option Entry) := do
  match path.components.getLast? with
  | none => pure (some (.dir ""))
  | some "." | some ".." => pure none
  | some name =>
    pure (some (if (← path.isDir) then .dir name else .file name))
```
تحوّل {anchorName names}`System.FilePath.components` مسارًا إلى قائمة من مكوّنات المسار، بتقسيم الاسم عند فواصل الأدلّة.
فإذا لم يكن هناك مكوّن أخير، فالمسار هو {term "root directory"}[الدليل الجذر].
وإذا كان المكوّن الأخير ملف تنقّل خاصًا ({lit}`.` أو {lit}`..`)، فينبغي استبعاد الملف.
وإلا، تُغلَّف الأدلّة والملفات في {term "constructor"}[المُنشئات] المقابلة.

ليس لمنطق Lean سبيل إلى معرفة أن شجرات الأدلّة منتهية.
بل إن بعض الأنظمة تسمح ببناء بنى أدلّة دائرية.
ولذلك، يُصرَّح بأن {anchorName OldDirTree}`dirTree` هي {kw}`partial`:

```anchor OldDirTree
partial def dirTree (cfg : Config) (path : System.FilePath) : IO Unit := do
  match ← toEntry path with
  | none => pure ()
  | some (.file name) => showFileName cfg name
  | some (.dir name) =>
    showDirName cfg name
    let contents ← path.readDir
    let newConfig := cfg.inDirectory
    doList (contents.qsort dirLT).toList fun d =>
      dirTree newConfig d.path
```
استدعاء {anchorName OldDirTree}`toEntry` هو {ref "nested-actions"}[إجراء متداخل]؛ {term "parentheses"}[والقوسان] اختياريان في المواضع التي لا يمكن أن يكون للسهم فيها أي معنى آخر، مثل {kw}`match`.
حين لا يقابل اسم الملف مدخلًا في الشجرة (لأنه {lit}`..` مثلًا)، لا تفعل {anchorName OldDirTree}`dirTree` شيئًا.
وحين يشير اسم الملف إلى ملف عادي، تستدعي {anchorName OldDirTree}`dirTree` دالة مساعدة لعرضه بالإعدادات الحالية.
وحين يشير اسم الملف إلى دليل، يُعرض بدالة مساعدة، ثم تُعرض محتوياته عوديًا بإعدادات جديدة مُدِّدت فيها السابقة لتعبّر عن الوجود في دليل جديد.
وتُرتَّب محتويات الدليل كي يكون المُخرَج حتميًا، وتُقارَن وفق {anchorName compareEntries'}`dirLT`.
```anchor compareEntries'
def dirLT (e1 : IO.FS.DirEntry) (e2 : IO.FS.DirEntry) : Bool :=
  e1.fileName < e2.fileName
```

يتمّ عرض أسماء الملفات والأدلّة بـ {anchorName OldShowFile}`showFileName` و{anchorName OldShowFile}`showDirName`:

```anchor OldShowFile
def showFileName (cfg : Config) (file : String) : IO Unit := do
  IO.println (cfg.fileName file)

def showDirName (cfg : Config) (dir : String) : IO Unit := do
  IO.println (cfg.dirName dir)
```
تفوّض كلتا الدالتين المساعدتين إلى دوال على {anchorName filenames}`Config` تأخذ في الحسبان الاختيار بين أسكي ويونيكود:

```anchor filenames
def Config.preFile (cfg : Config) :=
  if cfg.useASCII then "|--" else "├──"

def Config.preDir (cfg : Config) :=
  if cfg.useASCII then "|  " else "│  "

def Config.fileName (cfg : Config) (file : String) : String :=
  s!"{cfg.currentPrefix}{cfg.preFile} {file}"

def Config.dirName (cfg : Config) (dir : String) : String :=
  s!"{cfg.currentPrefix}{cfg.preFile} {dir}/"
```
وبالمثل، تمدّد {anchorName inDirectory}`Config.inDirectory` السابقة بعلامة دليل:

```anchor inDirectory
def Config.inDirectory (cfg : Config) : Config :=
  {cfg with currentPrefix := cfg.preDir ++ " " ++ cfg.currentPrefix}
```

يتمّ {term "iteration"}[تكرار] {term "IO action"}[إجراء IO] على قائمة من محتويات دليل باستعمال {anchorName doList}`doList`.
ولأن {anchorName doList}`doList` تنفّذ كل الإجراءات في قائمة ولا تبني قرارات {term "control flow"}[مجرى التحكّم] على القيم التي يُرجعها أيٌّ من الإجراءات، لا تلزم القوة الكاملة لـ {anchorName ConfigIO}`Monad`، وستعمل مع أي {anchorName doList}`Applicative`:

```anchor doList
def doList [Applicative f] : List α → (α → f Unit) → f Unit
  | [], _ => pure ()
  | x :: xs, action =>
    action x *>
    doList xs action
```


# استعمال موناد مخصَّص
%%%
tag := "reader-io-custom-monad"
file := "reader-io-custom-monad"
%%%

مع أن هذا التنفيذ لـ {lit}`doug` يعمل، فإن تمرير الإعدادات يدويًا مُسهَب وعُرضة للخطأ.
فلن يكتشف {term "type system"}[نظام الأنواع]، مثلًا، أن الإعدادات الخطأ مُرِّرت نزولًا.
ويضمن {term "effect"}[أثر] القارئ أن تُمرَّر الإعدادات نفسها إلى كل الاستدعاءات العودية، ما لم {term "override"}[تُتجاوز] يدويًا، ويساعد على جعل الشفرة أقل إسهابًا.

لإنشاء نسخة من {anchorName ConfigIO}`IO` هي أيضًا قارئ لـ {anchorName ConfigIO}`Config`، عرّف أولًا النوع ومثيل {anchorName ConfigIO}`Monad` الخاص به، باتّباع الوصفة الواردة في {ref "custom-environments"}[مثال المقيِّم]:

```anchor ConfigIO
def ConfigIO (α : Type) : Type :=
  Config → IO α

instance : Monad ConfigIO where
  pure x := fun _ => pure x
  bind result next := fun cfg => do
    let v ← result cfg
    next v cfg
```
الفرق بين مثيل {anchorName ConfigIO}`Monad` هذا والمثيل الخاص بـ {anchorName Reader (module := Examples.Monads.Class)}`Reader` أن هذا يستعمل {term "do notation"}[ترميز] {kw}`do` في الموناد {anchorName ConfigIO}`IO` {term "function body"}[متنًا] للدالة التي تُرجعها {anchorName ConfigIO}`bind`، بدلًا من تطبيق {anchorName ConfigIO}`next` مباشرةً على القيمة التي تُرجعها {anchorName ConfigIO}`result`.
فأي آثار {anchorName ConfigIO}`IO` تُحدثها {anchorName ConfigIO}`result` يجب أن تقع قبل استدعاء {anchorName ConfigIO}`next`، وهو ما يضمنه المؤثِّر {anchorName ConfigIO}`bind` الخاص بالموناد {anchorName ConfigIO}`IO`.
وليس {anchorName ConfigIO}`ConfigIO` متعدد الأكوان لأن النوع {anchorName ConfigIO}`IO` الذي يقوم عليه ليس متعدد الأكوان أيضًا.

تشغيل إجراء {anchorName ConfigIO}`ConfigIO` يتضمّن تحويله إلى إجراء {anchorName ConfigIO}`IO` بتزويده بإعدادات:

```anchor ConfigIORun
def ConfigIO.run (action : ConfigIO α) (cfg : Config) : IO α :=
  action cfg
```
هذه الدالة ليست ضرورية في الحقيقة، إذ يستطيع {term "caller"}[المستدعي] توفير الإعدادات مباشرةً.
لكن تسمية العملية قد تسهّل معرفة أجزاء الشفرة المقصود تشغيلها وفي أي موناد.

والخطوة التالية تعريف وسيلة للوصول إلى الإعدادات الحالية بوصفها جزءًا من {anchorName ConfigIO}`ConfigIO`:

```anchor currentConfig
def currentConfig : ConfigIO Config :=
  fun cfg => pure cfg
```
وهذا مثل {anchorName Reader (module := Examples.Monads.Class)}`read` تمامًا من {ref "custom-environments"}[مثال المقيِّم]، إلا أنه يستعمل {anchorName ConfigIO}`pure` الخاصة بـ {anchorName ConfigIO}`IO` لإرجاع قيمته بدلًا من إرجاعها مباشرةً.
ولأن دخول دليل يعدّل الإعدادات الحالية في {term "scope"}[نطاق] استدعاء عودي، ستلزم طريقة لتجاوز الإعدادات:

```anchor locally
def locally (change : Config → Config) (action : ConfigIO α) : ConfigIO α :=
  fun cfg => action (change cfg)
```

جزء كبير من الشفرة المستعملة في {lit}`doug` لا حاجة له إلى الإعدادات، ويستدعي {lit}`doug` إجراءات {anchorName ConfigIO}`IO` عادية من {term "standard library"}[المكتبة المعيارية] في Lean لا تحتاج بالتأكيد إلى {anchorName ConfigIO}`Config`.
ويمكن تشغيل إجراءات {anchorName ConfigIO}`IO` العادية باستعمال {anchorName runIO}`runIO`، التي تتجاهل {term "argument"}[وسيط] الإعدادات:

```anchor runIO
def runIO (action : IO α) : ConfigIO α :=
  fun _ => action
```

وبهذه المكوّنات، يمكن تحديث {anchorName MedShowFileDir}`showFileName` و{anchorName MedShowFileDir}`showDirName` لتأخذا وسيط الإعدادات ضمنيًا عبر الموناد {anchorName ConfigIO}`ConfigIO`.
وهما تستعملان {ref "nested-actions"}[الإجراءات المتداخلة] لاستخراج الإعدادات، و{anchorName runIO}`runIO` لتنفيذ استدعاء {anchorName MedShowFileDir}`IO.println` فعليًا:

```anchor MedShowFileDir
def showFileName (file : String) : ConfigIO Unit := do
  runIO (IO.println ((← currentConfig).fileName file))

def showDirName (dir : String) : ConfigIO Unit := do
  runIO (IO.println ((← currentConfig).dirName dir))
```

في النسخة الجديدة من {anchorName MedDirTree}`dirTree`، يُغلَّف استدعاءا {anchorName MedDirTree}`toEntry` و{anchorName MedDirTree}`readDir` في {anchorName runIO}`runIO`.
وإضافة إلى ذلك، بدلًا من بناء إعدادات جديدة ثم مطالبة المبرمج بتتبّع أيٍّ منها ينبغي تمريره إلى الاستدعاءات العودية، تستعمل {anchorName MedDirTree}`locally` لحصر الإعدادات المعدَّلة طبيعيًا في منطقة صغيرة فقط من البرنامج، تكون فيها هي الإعدادات الصالحة _الوحيدة_:

```anchor MedDirTree
partial def dirTree (path : System.FilePath) : ConfigIO Unit := do
  match ← runIO (toEntry path) with
    | none => pure ()
    | some (.file name) => showFileName name
    | some (.dir name) =>
      showDirName name
      let contents ← runIO path.readDir
      locally (·.inDirectory)
        (doList (contents.qsort dirLT).toList fun d =>
          dirTree d.path)
```

وتستعمل النسخة الجديدة من {anchorName MedMain}`main` الدالة {anchorName ConfigIORun}`ConfigIO.run` لاستدعاء {anchorName MedMain}`dirTree` بالإعدادات الابتدائية:

```anchor MedMain
def main (args : List String) : IO UInt32 := do
    match configFromArgs args with
    | some config =>
      (dirTree (← IO.currentDir)).run config
      pure 0
    | none =>
      IO.eprintln s!"Didn't understand argument(s) {" ".separate args}\n"
      IO.eprintln usage
      pure 1
```

لهذا الموناد المخصَّص عدد من المزايا على تمرير الإعدادات يدويًا:

 1. من الأسهل ضمان تمرير الإعدادات نزولًا دون تغيير، إلا حين يكون التغيير مطلوبًا
 2. مهمّة تمرير الإعدادات مفصولة فصلًا أوضح عن مهمّة طباعة محتويات الأدلّة
 3. مع نموّ البرنامج، سيزداد عدد الطبقات الوسيطة التي لا تفعل بالإعدادات شيئًا سوى نقلها، ولا تحتاج هذه الطبقات إلى إعادة كتابة عند تغيّر منطق الإعدادات

لكن هناك أيضًا بعض العيوب الواضحة:

 1. مع تطوّر البرنامج واحتياج الموناد إلى ميزات أكثر، سيلزم تحديث كل من المؤثِّرات الأساسية مثل {anchorName locally}`locally` و{anchorName currentConfig}`currentConfig`
 2. تغليف إجراءات {anchorName ConfigIO}`IO` العادية في {anchorName runIO}`runIO` مزدحم ويصرف الانتباه عن سير البرنامج
 3. كتابة مثيلات المونادات يدويًا عمل متكرّر، وتقنية إضافة أثر القارئ إلى موناد آخر نمط تصميم يتطلّب كلفة إضافية في التوثيق والتواصل

باستعمال تقنية تُسمّى _{term "monad transformer"}[محوِّلات المونادات]_، يمكن معالجة كل هذه العيوب.
يأخذ محوِّل المونادات مونادًا وسيطًا ويُرجع مونادًا جديدًا.
وتتكوّن محوِّلات المونادات من:
 1. تعريف للمحوِّل نفسه، وهو عادةً دالة من أنواع إلى أنواع
 2. مثيل {anchorName ConfigIO}`Monad` يفترض أن النوع الداخلي موناد أصلًا
 3. مؤثِّر {term "lifting"}[«يرفع»] إجراءً من الموناد الداخلي إلى الموناد المحوَّل، على غرار {anchorName runIO}`runIO`

# إضافة قارئ إلى أي موناد
%%%
tag := "ReaderT"
file := "ReaderT"
%%%

أُنجزت إضافة أثر القارئ إلى {anchorName ConfigIO}`IO` في {anchorName ConfigIO}`ConfigIO` بتغليف {anchorTerm ConfigIO}`IO α` في {term "function type"}[نوع دالة].
وتحتوي مكتبة Lean المعيارية على دالة تستطيع فعل ذلك بـ _أي_ {term "polymorphic type"}[نوع متعدد الأشكال]، تُسمّى {anchorName MyReaderT}`ReaderT`:

```anchor MyReaderT
def ReaderT (ρ : Type u) (m : Type u → Type v) (α : Type u) :
    Type (max u v) :=
  ρ → m α
```
ووسائطها كما يأتي:
 * {anchorName MyReaderT}`ρ` هي {term "environment"}[البيئة] التي يستطيع القارئ الوصول إليها
 * {anchorName MyReaderT}`m` هو الموناد الذي يجري تحويله، مثل {anchorName ConfigIO}`IO`
 * {anchorName MyReaderT}`α` هو نوع القيم التي يُرجعها {term "computation"}[الحساب] المونادي
يقع {anchorName MyReaderT}`α` و{anchorName MyReaderT}`ρ` كلاهما في {term "universe"}[الكون] نفسه لأن المؤثِّر الذي يستخرج البيئة في الموناد سيكون نوعه {anchorTerm MyReaderTread}`m ρ`.

:::paragraph
وباستعمال {anchorName MyReaderT}`ReaderT`، يصبح {anchorName ConfigIO}`ConfigIO`:

```anchor ReaderTConfigIO
abbrev ConfigIO (α : Type) : Type := ReaderT Config IO α
```
وهو {kw}`abbrev` لأن لـ {anchorName ReaderTConfigIO}`ReaderT` ميزات مفيدة كثيرة معرَّفة في المكتبة المعيارية، كان سيخفيها تعريف غير {term "reducible"}[قابل للاختزال].
وبدلًا من تولّي مسؤولية جعل هذه الميزات تعمل مباشرةً مع {anchorName ConfigIO}`ConfigIO`، فالأسهل أن يتصرّف {anchorName ReaderTConfigIO}`ConfigIO` تمامًا مثل {anchorTerm ReaderTConfigIO}`ReaderT Config IO`.
:::

:::paragraph
كانت {anchorName currentConfig}`currentConfig` المكتوبة يدويًا تستخرج البيئة من القارئ.
ويمكن تعريف هذا الأثر في صورة عامة لكل استعمالات {anchorName MyReaderTread}`ReaderT`، بالاسم {anchorName MonadReader}`read`:

```anchor MyReaderTread
def read [Monad m] : ReaderT ρ m ρ :=
   fun env => pure env
```
لكن ليس كل موناد يوفّر أثر القارئ مبنيًا بـ {anchorName MyReaderT}`ReaderT`.
وتسمح {term "type class"}[فئة الأنواع] {anchorName MonadReader}`MonadReader` لأي موناد بتوفير المؤثِّر {anchorName MonadReader}`read`:

```anchor MonadReader
class MonadReader (ρ : outParam (Type u)) (m : Type u → Type v) :
    Type (max (u + 1) v) where
  read : m ρ

instance [Monad m] : MonadReader ρ (ReaderT ρ m) where
  read := fun env => pure env

export MonadReader (read)
```
النوع {anchorName MonadReader}`ρ` {term "output parameter"}[معامل خرج] لأن أي موناد معيّن لا يوفّر عادةً إلا نوعًا واحدًا من البيئات عبر قارئ، لذا فإن اختياره تلقائيًا حين يكون الموناد معروفًا يجعل كتابة البرامج أيسر.
:::

مثيل {anchorName ConfigIO}`Monad` من أجل {anchorName MyReaderT}`ReaderT` هو في جوهره نفسه مثيل {anchorName ConfigIO}`Monad` من أجل {anchorName ConfigIO}`ConfigIO`، إلا أن وسيطًا مونادياً اعتباطيًا {anchorName MonadMyReaderT}`m` حلّ محلّ {anchorName ConfigIO}`IO`:

```anchor MonadMyReaderT
instance [Monad m] : Monad (ReaderT ρ m) where
  pure x := fun _ => pure x
  bind result next := fun env => do
    let v ← result env
    next v env
```


الخطوة التالية هي التخلّص من استعمالات {anchorName runIO}`runIO`.
حين يصادف Lean عدم تطابق في أنواع المونادات، يحاول تلقائيًا استعمال فئة أنواع تُسمّى {anchorName MyMonadLift}`MonadLift` لتحويل الموناد الفعلي إلى الموناد المتوقَّع.
وتشبه هذه العملية استعمال {term "coercion"}[الإكراهات].
تُعرَّف {anchorName MyMonadLift}`MonadLift` كما يأتي:

```anchor MyMonadLift
class MonadLift (m : Type u → Type v) (n : Type u → Type w) where
  monadLift : {α : Type u} → m α → n α
```
تنقل الطريقة {anchorName MyMonadLift}`monadLift` من الموناد {anchorName MyMonadLift}`m` إلى الموناد {anchorName MyMonadLift}`n`.
وتُسمّى هذه العملية «الرفع» لأنها تأخذ إجراءً في الموناد المضمَّن وتجعله إجراءً في الموناد المحيط.
وفي هذه الحالة، ستُستعمل «للرفع» من {anchorName ConfigIO}`IO` إلى {anchorTerm ReaderTConfigIO}`ReaderT Config IO`، مع أن المثيل يعمل مع _أي_ موناد داخلي {anchorName MonadLiftReaderT}`m`:

```anchor MonadLiftReaderT
instance : MonadLift m (ReaderT ρ m) where
  monadLift action := fun _ => action
```
تنفيذ {anchorName MonadLiftReaderT}`monadLift` يشبه كثيرًا تنفيذ {anchorName runIO}`runIO`.
بل يكفي تعريف {anchorName showFileAndDir}`showFileName` و{anchorName showFileAndDir}`showDirName` دون استعمال {anchorName runIO}`runIO`:

```anchor showFileAndDir
def showFileName (file : String) : ConfigIO Unit := do
  IO.println s!"{(← read).currentPrefix} {file}"

def showDirName (dir : String) : ConfigIO Unit := do
  IO.println s!"{(← read).currentPrefix} {dir}/"
```

بقيت عملية أخيرة من {anchorName ConfigIO}`ConfigIO` الأصلي ينبغي نقلها إلى استعمال لـ {anchorName MyReaderT}`ReaderT`، وهي {anchorName locally}`locally`.
يمكن نقل التعريف مباشرةً إلى {anchorName MyReaderT}`ReaderT`، لكن مكتبة Lean المعيارية توفّر نسخة أعمّ.
تُسمّى النسخة المعيارية {anchorName MyMonadWithReader}`withReader`، وهي جزء من فئة أنواع تُسمّى {anchorName MyMonadWithReader}`MonadWithReader`:

```anchor MyMonadWithReader
class MonadWithReader (ρ : outParam (Type u)) (m : Type u → Type v) where
  withReader {α : Type u} : (ρ → ρ) → m α → m α
```
وكما في {anchorName MonadReader}`MonadReader`، البيئة {anchorName MyMonadWithReader}`ρ` هي {anchorName MyMonadWithReader}`outParam`.
والعملية {anchorName exportWithReader}`withReader` مصدَّرة، فلا يلزم كتابة اسم فئة الأنواع قبلها:

```anchor exportWithReader
export MonadWithReader (withReader)
```
والمثيل من أجل {anchorName ReaderTWithReader}`ReaderT` هو في جوهره نفسه تعريف {anchorName locally}`locally`:

```anchor ReaderTWithReader
instance : MonadWithReader ρ (ReaderT ρ m) where
  withReader change action :=
    fun cfg => action (change cfg)
```

وبهذه التعريفات، يمكن كتابة النسخة الجديدة من {anchorName readerTDirTree}`dirTree`:

```anchor readerTDirTree
partial def dirTree (path : System.FilePath) : ConfigIO Unit := do
  match ← toEntry path with
    | none => pure ()
    | some (.file name) => showFileName name
    | some (.dir name) =>
      showDirName name
      let contents ← path.readDir
      withReader (·.inDirectory)
        (doList (contents.qsort dirLT).toList fun d =>
          dirTree d.path)
```
وباستثناء أن {anchorName readerTDirTree}`withReader` حلّت محلّ {anchorName locally}`locally`، فهي كما كانت.


لم يوفّر إحلال {anchorName MonadMyReaderT}`ReaderT` محلّ النوع المخصَّص {anchorName ConfigIO}`ConfigIO` عددًا كبيرًا من أسطر الشفرة في هذا القسم.
لكن إعادة كتابة الشفرة بمكوّنات من المكتبة المعيارية لها فوائد بعيدة المدى.
أولًا، القرّاء الذين يعرفون {anchorName MyReaderT}`ReaderT` لا يحتاجون إلى وقت لفهم مثيل {anchorName ConfigIO}`Monad` من أجل {anchorName ConfigIO}`ConfigIO`، رجوعًا إلى معنى الموناد نفسه.
بل يمكنهم أن يثقوا بفهمهم الأولي.
ثانيًا، إضافة آثار أخرى إلى الموناد (مثل أثر {term "state"}[حالة] لعدّ الملفات في كل دليل وعرض العدد في النهاية) تتطلّب تغييرات أقل بكثير في الشفرة، لأن محوِّلات المونادات ومثيلات {anchorName MonadLiftReaderT}`MonadLift` التي توفّرها المكتبة تعمل معًا جيدًا.
وأخيرًا، باستعمال مجموعة من فئات الأنواع الموجودة في المكتبة المعيارية، يمكن كتابة شفرة متعددة الأشكال تعمل مع مونادات متنوّعة دون أن تهتمّ بتفاصيل مثل الترتيب الذي طُبِّقت به محوِّلات المونادات.
فكما أن بعض الدوال تعمل في أي موناد، تستطيع دوال أخرى العمل في أي موناد يوفّر نوعًا معيّنًا من الحالة، أو نوعًا معيّنًا من {term "exception"}[الاستثناءات]، دون الحاجة إلى وصف _الطريقة_ التي يوفّر بها موناد معيّن الحالة أو الاستثناءات.

# تمارين
%%%
tag := "reader-io-exercises"
file := "reader-io-exercises"
%%%

## التحكم في عرض الملفات المبدوءة بنقطة
%%%
tag := none
%%%

الملفات التي تبدأ أسماؤها بنقطة ({lit}`'.'`) تمثّل عادةً ملفات ينبغي إخفاؤها في الغالب، مثل البيانات الوصفية لأنظمة إدارة النسخ وملفات الإعدادات.
عدّل {lit}`doug` بإضافة خيار لإظهار أسماء الملفات التي تبدأ بنقطة أو إخفائها.
وينبغي التحكم في هذا الخيار بخيار سطر الأوامر {lit}`-a`.

## دليل البداية وسيطًا
%%%
tag := none
%%%

عدّل {lit}`doug` بحيث يأخذ دليل بداية وسيطًا إضافيًا من وسائط سطر الأوامر.
