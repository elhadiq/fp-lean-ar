module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean


set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "ملخّص" =>
%%%
tag := "getting-to-know-summary"
file := "getting-to-know-summary"
%%%

# {term "evaluation"}[تقييم] {term "expression"}[التعابير]
%%%
tag := none
%%%

في Lean، يحدث {term "computation"}[الحساب] حين تُقيَّم {term "expression"}[التعابير].
ويتبع هذا القواعد المعتادة للتعابير الرياضية: تُوضَع {term "value"}[قيم] {term "subexpression"}[التعابير الجزئية] مكانها وفق الترتيب المعتاد للعمليات، حتى يصبح التعبير كله قيمة.
وعند {term "evaluation"}[تقييم] {kw}`if` أو {kw}`match`، لا تُقيَّم التعابير في {term "branch"}[الفروع] حتى تُوجد قيمة الشرط أو القيمة موضع المطابقة.

وحين تُعطى {term "variable"}[المتغيّرات] قيمة، فإنها لا تتغيّر أبدًا.
وعلى نحو مشابه للرياضيات وعلى خلاف معظم لغات البرمجة، فإن المتغيّرات في Lean مجرّد مواضع للقيم، لا عناوين يمكن كتابة قيم جديدة فيها.
وقد تأتي قيم المتغيّرات من {term "definition"}[تعريفات] عامة بـ {kw}`def`، أو من {term "local definition"}[تعريفات محلية] بـ {kw}`let`، أو من {term "argument"}[وسائط] مسمّاة للدوال، أو من {term "pattern matching"}[مطابقة الأنماط].

# {term "function"}[الدوال]
%%%
tag := none
%%%

{term "function"}[الدوال] في Lean {term "value"}[قيم] {term "first-class"}[من الدرجة الأولى]، أي إنه يمكن تمريرها {term "argument"}[وسائطَ] إلى دوال أخرى، وحفظها في {term "variable"}[متغيّرات]، واستعمالها مثل أي قيمة أخرى.
وكل دالة في Lean تأخذ {term "argument"}[وسيطًا] واحدًا بالضبط.
ولترميز دالة تأخذ أكثر من وسيط، يستعمل Lean تقنية تُسمّى {term "currying"}[التكرية] (currying)، حيث يؤدّي إعطاء الوسيط الأول إلى إرجاع دالة تنتظر الوسائط الباقية.
ولترميز دالة لا تأخذ أي وسيط، يستعمل Lean {term "type"}[النوع] {moduleName}`Unit`، وهو أقلّ الوسائط الممكنة معلوماتٍ.

هناك ثلاث طرق رئيسية لإنشاء الدوال:
1. تُكتب {term "anonymous function"}[الدوال المجهولة] باستعمال {kw}`fun`.
   فمثلًا، يمكن كتابة دالة تبادل بين {term "field"}[حقلي] {anchorName fragments}`Point` على الشكل {anchorTerm swapLambda}`fun (point : Point) => { x := point.y, y := point.x : Point }`
2. تُكتب الدوال المجهولة البسيطة جدًا بوضع نقطة وسطى {anchorTerm subOneDots}`·` أو أكثر داخل {term "parentheses"}[أقواس هلالية].
   فتصبح كل نقطة وسطى وسيطًا للدالة، وتحدّد الأقواس متنها.
   فمثلًا، يمكن كتابة دالة تطرح واحدًا من وسيطها على الشكل {anchorTerm subOneDots}`(· - 1)` بدلًا من {anchorTerm subOneDots}`fun x => x - 1`.
3. يمكن تعريف الدوال باستعمال {kw}`def` أو {kw}`let` بإضافة قائمة وسائط أو باستعمال {term "notation"}[ترميز] {term "pattern matching"}[مطابقة الأنماط].

# {term "type"}[الأنواع]
%%%
tag := none
%%%

يتحقّق Lean من أن لكل {term "expression"}[تعبير] {term "type"}[نوعًا].
و{term "type"}[الأنواع]، مثل {anchorName fragments}`Int` و {anchorName fragments}`Point` و {anchorTerm fragments}`{α : Type} → Nat → α → List α` و {anchorTerm fragments}`Option (String ⊕ (Nat × String))`، تصف {term "value"}[القيم] التي قد تُوجد في النهاية لتعبير ما.
وكما في اللغات الأخرى، يمكن للأنواع في Lean أن تعبّر عن {term "specification"}[مواصفات] خفيفة للبرامج يتحقّق منها {term "compiler"}[مترجم] Lean، مما يُغني عن أصناف معيّنة من {term "unit test"}[اختبارات الوحدة].
وعلى خلاف معظم اللغات، يمكن للأنواع في Lean أيضًا أن تعبّر عن رياضيات اعتباطية، فتوحّد عالمَي البرمجة و{term "theorem proving"}[إثبات المبرهنات].
ومع أن استعمال Lean لبرهنة {term "theorem"}[المبرهنات] خارج نطاق هذا الكتاب في معظمه، فإن _[Theorem Proving in Lean 4](https://leanprover.github.io/theorem_proving_in_lean4/)_ يحتوي على مزيد من المعلومات عن هذا الموضوع.

بعض التعابير يمكن أن تُعطى عدّة {term "type"}[أنواع].
فمثلًا، يمكن أن يكون {lit}`3` من النوع {anchorName fragments}`Int` أو من النوع {anchorName fragments}`Nat`.
وفي Lean، ينبغي فهم هذا على أنه تعبيران منفصلان، أحدهما من النوع {anchorName fragments}`Nat` والآخر من النوع {anchorName fragments}`Int`، يُكتبان صدفةً بالطريقة نفسها، لا على أنه نوعان مختلفان للشيء نفسه.

يستطيع Lean أحيانًا تحديد الأنواع تلقائيًا، لكن كثيرًا ما يجب على المستخدم إعطاء الأنواع.
وذلك لأن {term "type system"}[نظام الأنواع] في Lean شديد التعبير.
وحتى حين يستطيع Lean إيجاد نوع، فقد لا يجد النوع المطلوب، فقد يكون المقصود استعمال {lit}`3` على أنه {anchorName fragments}`Int`، لكن Lean سيعطيه النوع {anchorName fragments}`Nat` إن لم تكن ثمة {term "constraint"}[قيود] أخرى.
وعمومًا، من الأفضل كتابة معظم الأنواع صراحةً، وترك Lean يملأ الأنواع الواضحة جدًا فقط.
فهذا يحسّن {term "error message"}[رسائل الخطأ] في Lean ويساعد على توضيح نيّة المبرمج.

بعض الدوال أو {term "datatype"}[أنواع البيانات] تأخذ أنواعًا {term "argument"}[وسائطَ].
وتُسمّى _{term "polymorphic type"}[متعدّدة الأشكال]_ (polymorphic).
ويتيح {term "polymorphism"}[تعدد الأشكال] كتابة برامج مثل برنامج يحسب {term "length"}[طول] {term "list"}[قائمة] دون الاكتراث بنوع {term "element"}[عناصرها].
ولأن الأنواع {term "first-class"}[من الدرجة الأولى] في Lean، فلا يتطلّب تعدد الأشكال أي {term "syntax"}[صياغة] خاصة، فتُمرَّر الأنواع تمامًا كما تُمرَّر الوسائط الأخرى.
وتسمية وسيط في {term "function type"}[نوع دالة] تتيح للأنواع اللاحقة ذكر هذا الاسم، وحين تُطبَّق الدالة على وسيط، يُوجد نوع {term "term"}[الحدّ] الناتج بوضع القيمة الفعلية التي طُبِّقت عليها الدالة مكان اسم الوسيط.

# {term "structure"}[البنى] و{term "inductive type"}[الأنواع الاستقرائية]
%%%
tag := none
%%%

يمكن إدخال {term "datatype"}[أنواع بيانات] جديدة كليًا إلى Lean باستعمال ميزتَي {kw}`structure` أو {kw}`inductive`.
ولا تُعَدّ هذه الأنواع الجديدة مكافئة لأي نوع آخر، حتى لو كانت تعريفاتها متطابقة فيما عدا ذلك.
ولأنواع البيانات _{term "constructor"}[مُنشئات]_ (constructors) تبيّن الطرق التي يمكن بها بناء قيمها، ويأخذ كل مُنشئ عددًا ما من {term "argument"}[الوسائط].
والمُنشئات في Lean ليست كالمُنشئات في اللغات {term "object-oriented programming"}[كائنية التوجه]: فمُنشئات Lean حاويات خاملة للبيانات، لا شفرة فاعلة {term "initialization"}[تمهّد] {term "object (OOP)"}[كائنًا] {term "memory allocation"}[محجوزًا].

وعادةً، يُستعمل {kw}`structure` لإدخال {term "product type"}[نوع جداء] (أي نوع له مُنشئ واحد فقط يأخذ أي عدد من الوسائط)، بينما يُستعمل {kw}`inductive` لإدخال {term "sum type"}[نوع مجموع] (أي نوع له مُنشئات متمايزة كثيرة).
وأنواع البيانات المعرَّفة بـ {kw}`structure` تُزوَّد {term "accessor function"}[بدالة وصول] واحدة لكل {term "field"}[حقل].
ويمكن استهلاك كلٍّ من {term "structure"}[البنى] و{term "inductive datatype"}[أنواع البيانات الاستقرائية] {term "pattern matching"}[بمطابقة الأنماط]، التي تكشف القيم المخزَّنة داخل المُنشئات باستعمال جزء من الصياغة المستعملة لاستدعاء تلك المُنشئات.
ومطابقة الأنماط تعني أن معرفة كيفية إنشاء قيمة تستلزم معرفة كيفية استهلاكها.

# {term "string"}[السلاسل النصية] و{term "slice"}[الشرائح]
%%%
tag := none
%%%

{term "string"}[السلاسل النصية] متتاليات من {term "character"}[المحارف]، وهي بدورها {term "code point"}[نقاط رموز] في Unicode.
ويتألّف {term "representation"}[تمثيلها] في {term "runtime"}[وقت التنفيذ] من {term "array"}[مصفوفة] من {term "byte"}[البايتات] {term "encoding"}[بترميز] UTF-8 وحقل لعدد المحارف {term "cache"}[مخزَّن مؤقتًا].
ولأن Lean {term "pure functional language"}[لغة دالية نقية]، فإن عمليات مثل حذف المسافات من أطراف السلاسل النصية تحتاج عادةً إلى نسخها.
ويُتجنَّب ذلك بجعل دوال كثيرة على السلاسل النصية تُرجع {tech (key := "string slices")}[شرائح سلاسل نصية]، تقرن {term "reference"}[مرجعًا] إلى سلسلة نصية بموضعَي بداية ونهاية.
ويمكن معالجة {term "slice"}[الشرائح] بتحديث موضعَي البداية والنهاية هذين، مما يتجنّب النسخ.

# {term "recursion"}[العودية]
%%%
tag := none
%%%

يكون {term "definition"}[التعريف] عوديًا حين يُستعمل الاسم الذي يجري تعريفه في التعريف نفسه.
ولأن Lean {term "interactive theorem prover"}[مبرهِن نظريات تفاعلي] إضافةً إلى كونه لغة برمجة، توجد {term "restriction"}[قيود] معيّنة على {term "recursive definition"}[التعريفات العودية].
ففي الجانب المنطقي من Lean، قد تؤدّي التعريفات الدائرية إلى تناقض منطقي.

ولضمان ألّا تقوّض التعريفات العودية الجانب المنطقي من Lean، يجب أن يستطيع Lean برهنة أن كل {term "recursive function"}[الدوال العودية] تنتهي، أيًّا كانت {term "argument"}[الوسائط] التي تُستدعى بها.
وعمليًا، يعني هذا إما أن كل {term "recursive call"}[الاستدعاءات العودية] تُجرى على قطعة من {term "input"}[المُدخَل] أصغر بنيويًا، مما يضمن التقدّم دائمًا نحو {term "base case"}[حالة قاعدية]، وإما أن على المستخدمين تقديم {term "evidence"}[دليل] آخر على أن الدالة تنتهي دائمًا.
وبالمثل، لا يُسمح {term "inductive type"}[للأنواع الاستقرائية] العودية بأن يكون لها {term "constructor"}[مُنشئ] يأخذ وسيطًا دالةً _من_ النوع نفسه، لأن هذا يجعل ترميز دوال لا تنتهي ممكنًا.
