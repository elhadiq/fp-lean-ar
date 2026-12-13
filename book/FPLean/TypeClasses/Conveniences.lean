module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true


#doc (Manual) "تسهيلات إضافية" =>
%%%
tag := "type-class-conveniences"
file := "type-class-conveniences"
%%%

# صياغة {term "constructor"}[المُنشئ] {term "instance"}[للمثيلات]
%%%
tag := "instance-constructor-syntax"
file := "instance-constructor-syntax"
%%%

خلف الكواليس، {term "type class"}[فئات الأنواع] أنواعُ {term "structure"}[بنى]، و{term "instance"}[المثيلات] قيم من هذه الأنواع.
والفرقان الوحيدان أن Lean يخزّن معلومات إضافية عن فئات الأنواع، مثل أيّ المعاملات معاملات خرج، وأن المثيلات تُسجَّل للبحث.
ومع أن القيم التي أنواعها أنواع بنى تُعرَّف عادةً إما بصياغة {lit}`⟨...⟩` وإما بالأقواس المعقوصة والحقول، وأن المثيلات تُعرَّف عادةً باستعمال {kw}`where`، فإن كلتا الصياغتين تعملان مع كلا نوعَي التعريف.

:::paragraph
فمثلًا، قد يمثّل تطبيق للحراجة الأشجار كما يأتي:

```anchor trees
structure Tree : Type where
  latinName : String
  commonNames : List String

def oak : Tree :=
  ⟨"Quercus robur", ["common oak", "European oak"]⟩

def birch : Tree :=
  { latinName := "Betula pendula",
    commonNames := ["silver birch", "warty birch"]
  }

def sloe : Tree where
  latinName := "Prunus spinosa"
  commonNames := ["sloe", "blackthorn"]
```
والصياغات الثلاث كلها متكافئة.
:::

:::paragraph
وبالمثل، يمكن تعريف مثيلات فئات الأنواع باستعمال الصياغات الثلاث كلها:

```anchor Display
class Display (α : Type) where
  displayName : α → String

instance : Display Tree :=
  ⟨Tree.latinName⟩

instance : Display Tree :=
  { displayName := Tree.latinName }

instance : Display Tree where
  displayName t := t.latinName
```

تُستعمل صياغة {kw}`where` عادةً للمثيلات، بينما تستعمل البنى إما صياغة {term "curly braces"}[الأقواس المعقوصة] وإما صياغة {kw}`where`.
وقد تفيد صياغة {lit}`⟨...⟩` عند التأكيد على أن نوع البنية يشبه كثيرًا {term "tuple"}[صفًّا] تتصادف حقوله أن تكون مسمّاة، لكن الأسماء ليست مهمّة في الوقت الحالي.
لكن هناك حالات قد يكون فيها من المعقول استعمال بدائل أخرى.
وعلى وجه التحديد، قد توفّر {term "library"}[مكتبة] دالة تُنشئ قيمة مثيل.
ووضع استدعاء لهذه الدالة بعد {lit}`:=` في تصريح مثيل هو أسهل طريقة لاستعمال مثل هذه الدالة.
:::

# الأمثلة
%%%
tag := "example-command"
file := "example-command"
%%%

عند التجريب بشفرة Lean، قد تكون التعريفات أكثر راحة في الاستعمال من أوامر {kw}`#eval` أو {kw}`#check`.
أولًا، لا تنتج التعريفات أي خرج، مما قد يساعد على إبقاء تركيز القارئ على الخرج الأكثر أهمية.
ثانيًا، الأسهل كتابة معظم برامج Lean بالبدء {term "type signature"}[ببصمة النوع]، مما يسمح لـ Lean بتقديم مزيد من المساعدة ورسائل خطأ أفضل في أثناء كتابة البرنامج نفسه.
ومن جهة أخرى، يكون استعمال {kw}`#eval` و{kw}`#check` أسهل في السياقات التي يستطيع فيها Lean تحديد النوع من التعبير المعطى.
ثالثًا، لا يمكن استعمال {kw}`#eval` مع التعابير التي ليس لأنواعها مثيلات {moduleName}`ToString` أو {moduleName}`Repr`، مثل الدوال.
وأخيرًا، كتل {kw}`do` متعددة الخطوات، وتعابير {kw}`let`، وغيرها من الصيغ النحوية التي تمتدّ على عدة أسطر صعبة الكتابة على وجه الخصوص مع {term "type annotation"}[تصريح بالنوع] في {kw}`#eval` أو {kw}`#check`، ببساطة لأن وضع الأقواس المطلوب قد يصعب توقّعه.

:::paragraph
وللالتفاف على هذه المشكلات، يدعم Lean الإشارة الصريحة إلى الأمثلة في ملف مصدري.
والمثال يشبه تعريفًا بلا اسم.
فمثلًا، يمكن كتابة قائمة غير فارغة من الطيور الشائعة في المساحات الخضراء في كوبنهاغن:

```anchor birdExample
example : NonEmptyList String :=
  { head := "Sparrow",
    tail := ["Duck", "Swan", "Magpie", "Eurasian coot", "Crow"]
  }
```
:::

:::paragraph
ويمكن للأمثلة أن تعرّف دوالّ بقبول {term "argument"}[وسائط]:

```anchor commAdd
example (n : Nat) (k : Nat) : Bool :=
  n + k == k + n
```
ومع أن هذا يُنشئ دالة خلف الكواليس، فإن هذه الدالة لا اسم لها ولا يمكن استدعاؤها.
ومع ذلك، فهذا مفيد لبيان كيف يمكن استعمال مكتبة مع قيم اعتباطية أو مجهولة من نوع معطى.
وفي الملفات المصدرية، الأفضل أن تقترن تصريحات {kw}`example` {term "comment"}[بتعليقات] تشرح كيف يوضّح المثال مفاهيم المكتبة.
:::
