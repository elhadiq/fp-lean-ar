module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad.ActualDefs"

#doc (Manual) "ملخّص" =>
%%%
tag := "structure-applicative-monad-summary"
file := "structure-applicative-monad-summary"
%%%

# {term "type class"}[فئات الأنواع] و{term "structure"}[البنى]
%%%
tag := none
%%%

خلف الكواليس، تُمثَّل {term "type class"}[فئات الأنواع] {term "structure"}[ببنى].
فتعريف فئة يعرّف بنية، ويُنشئ إضافةً إلى ذلك جدولًا فارغًا من {term "instance"}[المثيلات].
وتعريف مثيل يُنشئ قيمة نوعها البنية أو دالةً يمكنها إرجاع البنية، ويضيف إضافةً إلى ذلك مُدخَلًا إلى الجدول.
ويتمثّل {term "instance search"}[البحث عن المثيلات] في بناء مثيل بالرجوع إلى جداول المثيلات.
ويمكن للبنى والفئات على السواء توفير {term "default value"}[قيم افتراضية] {term "field"}[للحقول] (وهي التنفيذات الافتراضية {term "method"}[للطرائق]).

# {term "structure"}[البنى] و{term "inheritance"}[الوراثة]
%%%
tag := none
%%%

يمكن للبنى أن ترث من بنى أخرى.
وخلف الكواليس، البنية التي ترث من بنية أخرى تحتوي على مثيل من البنية الأصلية حقلًا فيها.
وبعبارة أخرى، تُنفَّذ {term "inheritance"}[الوراثة] بالتركيب.
وعند استعمال {term "multiple inheritance"}[الوراثة المتعددة]، لا تُستعمل إلا الحقول الفريدة من البنى الأب الإضافية لتجنّب {term "diamond problem"}[مشكلة الماسة]، أما الدوال التي كانت ستستخرج قيمة الأب عادةً فتُنظَّم بحيث تبني هذه القيمة.
ويأخذ {term "dot notation"}[ترميز النقطة] للسجلات وراثة البنى في الحسبان.

ولأن فئات الأنواع ليست إلا بنى طُبِّق عليها بعض {term "automation"}[الأتمتة] الإضافية، فإن كل هذه الميزات متاحة في فئات الأنواع.
ويمكن استعمال ذلك، مع الطرائق الافتراضية، لإنشاء {term "hierarchy"}[هرمية] دقيقة التقسيم من {term "interface"}[الواجهات] لا تفرض مع ذلك عبئًا كبيرًا على مستعمليها، لأن الفئات الصغيرة التي ترث منها الفئات الكبيرة يمكن تنفيذها تلقائيًا.

# {term "applicative functor"}[الداليات التطبيقية]
%%%
tag := none
%%%

{term "applicative functor"}[الدالي التطبيقي] {term "functor"}[دالي] له عمليتان إضافيتان:
 * {anchorName Applicative}`pure`، وهو المؤثِّر نفسه الخاص بـ {anchorName Monad}`Monad`
 * {anchorName Seq}`seq`، التي تسمح بتطبيق دالة في سياق الدالي.

بينما تستطيع {term "monad"}[المونادات] تمثيل برامج اعتباطية لها {term "control flow"}[مجرى تحكّم]، لا تستطيع الداليات التطبيقية إلا تشغيل وسائط الدوال من اليسار إلى اليمين.
ولأنها أقل قوة، فإنها توفّر تحكّمًا أقل للبرامج المكتوبة اعتمادًا على الواجهة، بينما يتمتّع منفّذ الطريقة بقدر أكبر من الحرية.
وبعض الأنواع المفيدة يمكنها تنفيذ {anchorName Applicative}`Applicative` دون {anchorName Monad}`Monad`.

في الواقع، تشكّل فئات الأنواع {anchorName HonestFunctor}`Functor` و{anchorName Applicative}`Applicative` و{anchorName Monad}`Monad` هرمية من القوة.
فالصعود في الهرمية، من {anchorName HonestFunctor}`Functor` نحو {anchorName Monad}`Monad`، يسمح بكتابة برامج أقوى، لكن عدد الأنواع التي تنفّذ الفئات الأقوى أقل.
وينبغي كتابة البرامج متعددة الأشكال بحيث تستعمل أضعف {term "abstraction"}[تجريد] ممكن، بينما ينبغي إعطاء {term "datatype"}[أنواع البيانات] أقوى مثيلات ممكنة.
وهذا يزيد إعادة استعمال الشفرة إلى أقصى حدّ.
وتوسّع فئات الأنواع الأقوى الفئات الأقل قوة، مما يعني أن تنفيذ {anchorName Monad}`Monad` يوفّر تنفيذَي {anchorName HonestFunctor}`Functor` و{anchorName Applicative}`Applicative` مجانًا.

لكل فئة مجموعة من الطرائق المطلوب تنفيذها، وعقد مقابل يحدّد قواعد إضافية لهذه الطرائق.
والبرامج المكتوبة اعتمادًا على هذه الواجهات تتوقّع اتّباع القواعد الإضافية، وقد تقع فيها {term "bug"}[أخطاء برمجية] إن لم تُتَّبع.
والتنفيذات الافتراضية لطرائق {anchorName HonestFunctor}`Functor` بدلالة طرائق {anchorName Applicative}`Applicative`، ولطرائق {anchorName Applicative}`Applicative` بدلالة طرائق {anchorName Monad}`Monad`، تلتزم بهذه القواعد.

# {term "universe"}[الأكوان]
%%%
tag := none
%%%

كي يمكن استعمال Lean {term "programming language"}[لغةَ برمجة] و{term "theorem prover"}[مُثبِتًا للمبرهنات] معًا، تلزم بعض القيود على اللغة.
ويشمل ذلك قيودًا على {term "recursive function"}[الدوال العودية] تضمن أنها كلها إما تنتهي، وإما موسومة بـ {kw}`partial` ومكتوبة بحيث تُرجع أنواعًا غير خالية من القيم.
وإضافة إلى ذلك، يجب أن يستحيل تمثيل أنواع معيّنة من {term "paradox"}[المفارقات] المنطقية على صورة أنواع.

ومن القيود التي تستبعد مفارقات معيّنة أن كل نوع يُسنَد إلى _{term "universe"}[كون]_.
والأكوان أنواع مثل {anchorTerm extras}`Prop` و{anchorTerm extras}`Type` و{anchorTerm extras}`Type 1` و{anchorTerm extras}`Type 2` وهكذا.
وهذه الأنواع تصف أنواعًا أخرى؛ فكما أن {anchorTerm extras}`0` و{anchorTerm extras}`17` يصفهما {anchorName extras}`Nat`، فإن {anchorName extras}`Nat` نفسه يصفه {anchorTerm extras}`Type`، و{anchorTerm extras}`Type` يصفه {anchorTerm extras}`Type 1`.
ونوع الدوال التي تأخذ نوعًا وسيطًا يجب أن يكون في كون أكبر من كون الوسيط.

ولأن لكل نوع بيانات مصرَّح به كونًا، فإن كتابة شفرة تستعمل الأنواع كالبيانات ستصبح مزعجة بسرعة، إذ تتطلّب نسخ كل {term "polymorphic type"}[نوع متعدد الأشكال] ولصقه ليأخذ وسائط من {anchorTerm extras}`Type 1`.
وتسمح ميزة تُسمّى _{term "universe polymorphism"}[تعددية الأكوان]_ لبرامج Lean وأنواع بياناته بأن تأخذ {term "universe level"}[مستويات الكون] وسائط، كما يسمح {term "polymorphism"}[تعدد الأشكال] العادي للبرامج بأن تأخذ الأنواع وسائط.
وعمومًا، ينبغي أن تستعمل مكتبات Lean تعددية الأكوان عند تنفيذ مكتبات من العمليات متعددة الأشكال.
