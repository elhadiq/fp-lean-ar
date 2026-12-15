module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "{term \"structure\"}[البنى] و{term \"inheritance\"}[الوراثة]" =>
%%%
tag := "structure-inheritance"
file := "structure-inheritance"
%%%

لفهم التعريفات الكاملة لـ {anchorName ApplicativeLaws}`Functor` و{anchorName ApplicativeLaws}`Applicative` و{anchorName ApplicativeLaws}`Monad`، تلزم ميزة أخرى من ميزات Lean: {term "structure inheritance"}[وراثة البنى].
تسمح وراثة البنى لنوع {term "structure"}[بنية] بأن يوفّر {term "interface"}[واجهة] نوع بنية آخر، مع {term "field"}[حقول] إضافية.
وقد يفيد هذا عند نمذجة مفاهيم بينها علاقة تصنيفية واضحة.
خذ مثلًا نموذجًا للمخلوقات الأسطورية.
بعضها كبير، وبعضها صغير:

```anchor MythicalCreature
structure MythicalCreature where
  large : Bool
deriving Repr
```
خلف الكواليس، يُنشئ تعريف البنية {anchorName MythicalCreature}`MythicalCreature` {term "inductive type"}[نوعًا استقرائيًا] له {term "constructor"}[مُنشئ] واحد يُسمّى {anchorName MythicalCreatureMore}`mk`:
```anchor MythicalCreatureMk
#check MythicalCreature.mk
```
```anchorInfo MythicalCreatureMk
MythicalCreature.mk (large : Bool) : MythicalCreature
```
وبالمثل، تُنشأ دالة {anchorName MythicalCreatureLarge}`MythicalCreature.large` تستخرج الحقل فعليًا من المُنشئ:
```anchor MythicalCreatureLarge
#check MythicalCreature.large
```
```anchorInfo MythicalCreatureLarge
MythicalCreature.large (self : MythicalCreature) : Bool
```

في معظم القصص القديمة، يمكن هزيمة كل وحش بطريقة ما.
وينبغي أن يتضمّن وصف الوحش هذه المعلومة، إلى جانب كونه كبيرًا أم لا:

```anchor Monster
structure Monster extends MythicalCreature where
  vulnerability : String
deriving Repr
```
تنصّ العبارة {anchorTerm Monster}`extends MythicalCreature` في السطر الأول على أن كل وحش مخلوق أسطوري أيضًا.
ولتعريف {anchorName Monster}`Monster`، ينبغي توفير حقول {anchorName Monster}`MythicalCreature` وحقول {anchorName Monster}`Monster` معًا.
الترول وحش كبير نقطة ضعفه ضوء الشمس:

```anchor troll
def troll : Monster where
  large := true
  vulnerability := "sunlight"
```

خلف الكواليس، تُنفَّذ الوراثة باستعمال التركيب.
فالمُنشئ {anchorName MonsterMk}`Monster.mk` يأخذ {anchorName Monster}`MythicalCreature` {term "argument"}[وسيطًا]:
```anchor MonsterMk
#check Monster.mk
```
```anchorInfo MonsterMk
Monster.mk (toMythicalCreature : MythicalCreature) (vulnerability : String) : Monster
```
إضافة إلى تعريف دوال لاستخراج قيمة كل حقل جديد، تُعرَّف دالة {anchorTerm MonsterToCreature}`Monster.toMythicalCreature` نوعها {anchorTerm MonsterToCreature}`Monster → MythicalCreature`.
ويمكن استعمالها لاستخراج المخلوق الكامن في الوحش.

الصعود في {term "hierarchy"}[هرمية] الوراثة في Lean ليس هو نفسه {term "upcast"}[التحويل إلى النوع الأعلى] في اللغات كائنية التوجه.
فمؤثِّر التحويل إلى النوع الأعلى يجعل قيمة من صنف مشتقّ تُعامَل على أنها مثيل من {term "superclass"}[الصنف الأب]، لكن القيمة تحتفظ بهويتها وبنيتها.
أما في Lean، فالصعود في هرمية الوراثة يمحو فعلًا المعلومات الكامنة.
ولرؤية ذلك عمليًا، انظر إلى نتيجة تقييم {anchorTerm evalTrollCast}`troll.toMythicalCreature`:
```anchor evalTrollCast
#eval troll.toMythicalCreature
```
```anchorInfo evalTrollCast
{ large := true }
```
لم تبقَ إلا حقول {anchorName MythicalCreature}`MythicalCreature`.


ومثل صياغة {kw}`where` تمامًا، يعمل الترميز {term "curly braces"}[بالأقواس المعقوصة] مع أسماء الحقول أيضًا مع وراثة البنى:

```anchor troll2
def troll : Monster := {large := true, vulnerability := "sunlight"}
```
لكن الترميز المجهول {term "angle brackets"}[بالأقواس الزاوية]، الذي يفوّض إلى المُنشئ الكامن، يكشف التفاصيل الداخلية:
```anchor wrongTroll1
def troll : Monster := ⟨true, "sunlight"⟩
```
```anchorError wrongTroll1
Application type mismatch: The argument
  true
has type
  Bool
but is expected to have type
  MythicalCreature
in the application
  Monster.mk true
```
تلزم مجموعة إضافية من الأقواس الزاوية، تستدعي {anchorName MythicalCreatureMk}`MythicalCreature.mk` على {anchorName troll3}`true`:

```anchor troll3
def troll : Monster := ⟨⟨true⟩, "sunlight"⟩
```


{term "dot notation"}[ترميز النقطة] في Lean قادر على أخذ الوراثة في الحسبان.
وبعبارة أخرى، يمكن استعمال {anchorName trollLargeNoDot}`MythicalCreature.large` الموجودة مع {anchorName Monster}`Monster`، ويُدرج Lean تلقائيًا استدعاء {anchorTerm MonsterToCreature}`Monster.toMythicalCreature` قبل استدعاء {anchorName trollLargeNoDot}`MythicalCreature.large`.
لكن هذا لا يحدث إلا عند استعمال ترميز النقطة، أما تطبيق دالة الوصول إلى الحقل بصياغة استدعاء الدوال العادية فيؤدّي إلى {term "type error"}[خطأ في الأنواع]:
```anchor trollLargeNoDot
#eval MythicalCreature.large troll
```
```anchorError trollLargeNoDot
Application type mismatch: The argument
  troll
has type
  Monster
but is expected to have type
  MythicalCreature
in the application
  MythicalCreature.large troll
```
ويستطيع ترميز النقطة أيضًا أخذ الوراثة في الحسبان مع الدوال التي يعرّفها المستعمل.
المخلوق الصغير هو الذي ليس كبيرًا:

```anchor small
def MythicalCreature.small (c : MythicalCreature) : Bool := !c.large
```
تقييم {anchorTerm smallTroll}`troll.small` ينتج {anchorTerm smallTroll}`false`، بينما تؤدّي محاولة تقييم {anchorTerm smallTrollWrong}`MythicalCreature.small troll` إلى:
```anchorError smallTrollWrong
Application type mismatch: The argument
  troll
has type
  Monster
but is expected to have type
  MythicalCreature
in the application
  MythicalCreature.small troll
```

# {term "multiple inheritance"}[الوراثة المتعددة]
%%%
tag := "multiple-structure-inheritance"
file := "multiple-structure-inheritance"
%%%

المساعد مخلوق أسطوري يستطيع تقديم العون إذا أُعطي الأجر المناسب:

```anchor Helper
structure Helper extends MythicalCreature where
  assistance : String
  payment : String
deriving Repr
```
فمثلًا، _النيسه_ (nisse) نوع من الجنّ الصغار يُعرف بأنه يساعد في أعمال المنزل إذا قُدّمت له عصيدة لذيذة:

```anchor elf
def nisse : Helper where
  large := false
  assistance := "household tasks"
  payment := "porridge"
```

وإذا دُجّنت الترولات، فإنها مساعدون ممتازون.
فهي من القوة بحيث تحرث حقلًا كاملًا في ليلة واحدة، وإن كانت تحتاج إلى دمى ماعز كي تبقى راضية بنصيبها من الحياة.
المساعد الوحشي وحش هو أيضًا مساعد:

```anchor MonstrousAssistant
structure MonstrousAssistant extends Monster, Helper where
deriving Repr
```
يجب أن تملأ قيمة نوع البنية هذا كل الحقول من كلتا البنيتين الأب:

```anchor domesticatedTroll
def domesticatedTroll : MonstrousAssistant where
  large := true
  assistance := "heavy labor"
  payment := "toy goats"
  vulnerability := "sunlight"
```

كلا نوعَي البنية الأب يوسّع {anchorName MythicalCreature}`MythicalCreature`.
ولو نُفّذت الوراثة المتعددة تنفيذًا ساذجًا، لأمكن أن يؤدّي ذلك إلى «{term "diamond problem"}[مشكلة الماسة]»، حيث لا يكون واضحًا أي مسار إلى {anchorName MythicalCreature}`large` ينبغي سلوكه انطلاقًا من {anchorName MonstrousAssistant}`MonstrousAssistant` معيّن.
أينبغي أن يأخذ {lit}`large` من {anchorName Monster}`Monster` المحتوى فيه أم من {anchorName Helper}`Helper` المحتوى فيه؟
في Lean، الجواب أن المسار المحدَّد أولًا إلى البنية الجدّ هو الذي يُسلك، وأن حقول البنى الأب الإضافية تُنسخ بدلًا من أن تتضمّن البنية الجديدة كلا الأبوين مباشرةً.

ويمكن رؤية ذلك بفحص {term "signature"}[توقيع] مُنشئ {anchorName MonstrousAssistant}`MonstrousAssistant`:
```anchor checkMonstrousAssistantMk
#check MonstrousAssistant.mk
```
```anchorInfo checkMonstrousAssistantMk
MonstrousAssistant.mk (toMonster : Monster) (assistance payment : String) : MonstrousAssistant
```
فهو يأخذ {anchorName Monster}`Monster` وسيطًا، مع الحقلين اللذين يضيفهما {anchorName Helper}`Helper` فوق {anchorName MythicalCreature}`MythicalCreature`.
وبالمثل، بينما لا تفعل {anchorName MonstrousAssistantMore}`MonstrousAssistant.toMonster` سوى استخراج {anchorName Monster}`Monster` من المُنشئ، ليس لدى {anchorName printMonstrousAssistantToHelper}`MonstrousAssistant.toHelper` أي {anchorName Helper}`Helper` تستخرجه.
يكشف الأمر {kw}`#print` {term "implementation"}[تنفيذها]:
```anchor printMonstrousAssistantToHelper
#print MonstrousAssistant.toHelper
```
```anchorInfo printMonstrousAssistantToHelper
@[reducible] def MonstrousAssistant.toHelper : MonstrousAssistant → Helper :=
fun self => { toMythicalCreature := self.toMythicalCreature, assistance := self.assistance, payment := self.payment }
```
تبني هذه الدالة {anchorName Helper}`Helper` من حقول {anchorName MonstrousAssistant}`MonstrousAssistant`.
و{term "attribute"}[للسِّمة] {lit}`@[reducible]` أثر كتابة {kw}`abbrev` نفسه.

## التصريحات الافتراضية
%%%
tag := "inheritance-defaults"
file := "inheritance-defaults"
%%%

حين ترث بنية من بنية أخرى، يمكن استعمال تعريفات الحقول الافتراضية لإعطاء حقول البنية الأب قيمًا بناءً على حقول البنية الابن.
فإذا لزم تحديد للحجم أدقّ من كون المخلوق كبيرًا أم لا، يمكن استعمال {term "datatype"}[نوع بيانات] مخصَّص يصف الأحجام مع الوراثة، فتنتج بنية يُحسب فيها الحقل {anchorName MythicalCreature}`large` من محتوى الحقل {anchorName SizedCreature}`size`:

```anchor SizedCreature
inductive Size where
  | small
  | medium
  | large
deriving BEq

structure SizedCreature extends MythicalCreature where
  size : Size
  large := size == Size.large
```
لكن هذا التعريف الافتراضي ليس إلا تعريفًا افتراضيًا.
فخلافًا لوراثة الخصائص في لغة مثل C#‎ أو Scala، لا تُستعمل التعريفات التي في البنية الابن إلا حين لا تُوفَّر قيمة محدّدة لـ {anchorName MythicalCreature}`large`، وقد تقع نتائج لا معنى لها:

```anchor nonsenseCreature
def nonsenseCreature : SizedCreature where
  large := false
  size := .large
```
وإذا كان ينبغي ألا تحيد البنية الابن عن البنية الأب، فهناك بضعة خيارات:

 1. توثيق العلاقة، كما هو الحال مع {anchorName SizedCreature}`BEq` و{anchorName MonstrousAssistantMore}`Hashable`
 2. تعريف {term "proposition"}[قضية] تنصّ على أن الحقول مترابطة على النحو المناسب، وتصميم {term "API"}[واجهة البرمجة] بحيث تتطلّب {term "evidence"}[دليلًا] على صدق القضية حيث يهمّ ذلك
 3. عدم استعمال الوراثة على الإطلاق

قد يبدو الخيار الثاني هكذا:

```anchor sizesMatch
abbrev SizesMatch (sc : SizedCreature) : Prop :=
  sc.large = (sc.size == Size.large)
```
لاحظ أن علامة مساواة واحدة تُستعمل للدلالة على _قضية_ المساواة، بينما تُستعمل علامتا مساواة للدلالة على دالة تفحص المساواة وتُرجع {anchorName MythicalCreature}`Bool`.
عُرِّفت {anchorName sizesMatch}`SizesMatch` بوصفها {kw}`abbrev` لأنه ينبغي {term "unfolding"}[بسطها] تلقائيًا في البراهين، بحيث يستطيع {tactic}`decide` رؤية المساواة المطلوب برهانها.

_الهولدره_ (huldre) مخلوق أسطوري متوسط الحجم، بل إنها في الواقع بحجم البشر.
والحقلان المتعلّقان بالحجم في {anchorName huldresize}`huldre` متوافقان:

```anchor huldresize
def huldre : SizedCreature where
  size := .medium

example : SizesMatch huldre := by
  decide
```


## {term "type class inheritance"}[وراثة فئات الأنواع]
%%%
tag := "type-class-inheritance"
file := "type-class-inheritance"
%%%

خلف الكواليس، {term "type class"}[فئات الأنواع] بنى.
فتعريف فئة أنواع جديدة يعرّف بنية جديدة، وتعريف {term "instance"}[مثيل] يُنشئ قيمة من نوع تلك البنية.
ثم تُضاف إلى جداول داخلية في Lean تتيح له العثور على المثيلات عند الطلب.
ومن نتائج ذلك أن فئات الأنواع يمكن أن ترث من فئات أنواع أخرى.

ولأنها تستعمل ميزات اللغة نفسها تمامًا، تدعم وراثة فئات الأنواع كل ميزات وراثة البنى، ومنها الوراثة المتعددة، والتنفيذات الافتراضية {term "method"}[لطرائق] الأنواع الأب، والدمج التلقائي للماسات.
وهذا مفيد في كثير من المواقف نفسها التي تفيد فيها وراثة الواجهات المتعددة في لغات مثل Java وC#‎ وKotlin.
وبتصميم هرميات وراثة فئات الأنواع بعناية، يستطيع المبرمجون الجمع بين مزيّتين: مجموعة دقيقة التقسيم من {term "abstraction"}[التجريدات] التي يمكن تنفيذ كلٍّ منها مستقلًا، وبناء تلقائي لهذه التجريدات المحدّدة من تجريدات أكبر وأعمّ.
