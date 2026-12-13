module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External


open FPLean


set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.HelloWorld"

#doc (Manual) "ملخّص" =>
%%%
tag := "hello-world-summary"
file := "hello-world-summary"
%%%

# {term "evaluation"}[التقييم] مقابل {term "execution"}[التنفيذ]
%%%
tag := none
%%%

{term "side effect"}[الآثار الجانبية] جوانب من {term "execution"}[تنفيذ] البرنامج تتجاوز {term "evaluation"}[تقييم] التعابير الرياضية، مثل قراءة الملفات، أو {term "throw"}[رمي] {term "exception"}[الاستثناءات]، أو تشغيل الآلات الصناعية.
ومع أن معظم اللغات تسمح بوقوع الآثار الجانبية في أثناء التقييم، فإن Lean لا يسمح بذلك.
بل لدى Lean نوع يُسمّى {moduleName}`IO` يمثّل _أوصاف_ برامج تستعمل آثارًا جانبية.
ثم ينفّذ هذه الأوصافَ {term "run-time system"}[نظامُ وقت التنفيذ] الخاص باللغة، الذي يستدعي مقيّم تعابير Lean للقيام بحسابات معيّنة.
وتُسمّى قيم النوع {moduleTerm}`IO α` _{term "IO action"}[إجراءات] {moduleName}`IO`_.
وأبسطها {moduleName}`pure`، الذي يُرجع وسيطه وليس له أي آثار جانبية فعلية.

ويمكن أيضًا فهم إجراءات {moduleName}`IO` على أنها {term "function"}[دوال] تأخذ العالم كله {term "argument"}[وسيطًا] وتُرجع عالمًا جديدًا وقع فيه الأثر الجانبي.
وخلف الكواليس، تضمن {term "library"}[مكتبة] {moduleName}`IO` ألّا يُنسخ العالم أو يُنشأ أو يُدمَّر أبدًا.
ومع أن نموذج الآثار الجانبية هذا لا يمكن تنفيذه فعليًا، لأن الكون كله أكبر من أن يتّسع في {term "memory"}[الذاكرة]، فإنه يمكن تمثيل العالم الحقيقي {term "token"}[برمز] يُمرَّر عبر البرنامج.

يُنفَّذ إجراء {moduleName}`IO` {anchorName MainTypes}`main` حين يبدأ البرنامج.
ويمكن أن يكون لـ {anchorName MainTypes}`main` أحد ثلاثة أنواع:
 * {anchorTerm MainTypes}`main : IO Unit` يُستعمل للبرامج البسيطة التي لا تستطيع قراءة {term "command-line argument"}[وسائط سطر الأوامر] وتُرجع دائمًا {term "exit code"}[رمز الخروج] {anchorTerm MainTypes}`0`،
 * {anchorTerm MainTypes}`main : IO UInt32` يُستعمل للبرامج التي لا وسائط لها وقد تدلّ على النجاح أو الفشل، و
 * {anchorTerm MainTypes}`main : List String → IO UInt32` يُستعمل للبرامج التي تأخذ وسائط سطر الأوامر وتدلّ على النجاح أو الفشل.


# {term "do notation"}[ترميز] {lit}`do`
%%%
tag := none
%%%

توفّر {term "standard library"}[المكتبة المعيارية] في Lean عددًا من إجراءات {moduleName}`IO` الأساسية التي تمثّل {term "effect"}[آثارًا] مثل القراءة من الملفات والكتابة إليها والتفاعل مع {term "standard input"}[الدخل القياسي] و{term "standard output"}[الخرج القياسي].
وتُركَّب إجراءات {moduleName}`IO` الأساسية هذه في إجراءات {moduleName}`IO` أكبر باستعمال ترميز {kw}`do`، وهو {term "domain-specific language"}[لغة خاصة بمجال] مضمَّنة لكتابة أوصاف برامج ذات آثار جانبية.
ويحتوي تعبير {kw}`do` على سلسلة من _{term "statement (programming)"}[التعليمات]_، التي قد تكون:
 * تعابير تمثّل إجراءات {moduleName}`IO`،
 * {term "local definition"}[تعريفات محلية] عادية بـ {kw}`let` و {lit}`:=`، حيث يشير الاسم المعرَّف إلى قيمة التعبير المعطى، أو
 * تعريفات محلية بـ {kw}`let` و {lit}`←`، حيث يشير الاسم المعرَّف إلى نتيجة تنفيذ قيمة التعبير المعطى.

وإجراءات {moduleName}`IO` المكتوبة بـ {kw}`do` تُنفَّذ تعليمةً تعليمة.

وفوق ذلك، تُعَدّ تعابير {kw}`if` و {kw}`match` الواقعة مباشرةً تحت {kw}`do` ضمنيًا ذات {kw}`do` خاصة بها في كل {term "branch"}[فرع].
وداخل تعبير {kw}`do`، _{term "nested action"}[الإجراءات المتداخلة]_ تعابير فيها سهم متّجه إلى اليسار تحت {term "parentheses"}[قوسين] مباشرةً.
ويرفعها {term "compiler"}[مترجم] Lean ضمنيًا إلى أقرب {kw}`do` محيطة، التي قد تكون ضمنيًا جزءًا من فرع لتعبير {kw}`match` أو {kw}`if`، ويعطيها اسمًا فريدًا.
ثم يحلّ هذا الاسم الفريد محلّ الموضع الأصلي للإجراء المتداخل.


# {term "compilation"}[ترجمة] {term "program"}[البرامج] وتشغيلها
%%%
tag := none
%%%

يمكن تشغيل برنامج Lean المؤلّف من ملف واحد فيه تعريف {moduleName}`main` باستعمال {lit}`lean --run FILE`.
ومع أن هذه قد تكون طريقة جيدة للبدء ببرنامج بسيط، فإن معظم البرامج ستنتقل في النهاية إلى مشروع متعدّد الملفات ينبغي {term "compilation"}[ترجمته] قبل تشغيله.

تُنظَّم مشاريع Lean في _{term "package"}[حزم]_ (packages)، وهي مجموعات من {term "library"}[المكتبات] و{term "executable"}[البرامج التنفيذية] مع معلومات عن {term "dependency"}[التبعيات] وإعدادات للبناء.
وتُوصف الحزم باستعمال Lake، وهي أداة بناء لـ Lean.
استعمل {lit}`lake new` لإنشاء حزمة Lake في {term "directory"}[دليل] جديد، أو {lit}`lake init` لإنشاء واحدة في الدليل الحالي.
وإعدادات حزمة Lake {term "domain-specific language"}[لغة خاصة بمجال] أخرى.
استعمل {lit}`lake build` لبناء مشروع.

# {term "partiality"}[الجزئية]
%%%
tag := none
%%%

من نتائج اتباع النموذج الرياضي لتقييم التعابير أن لكل {term "expression"}[تعبير] قيمةً.
وهذا يستبعد كلًّا من مطابقات الأنماط غير الكاملة التي لا تغطّي كل {term "constructor"}[مُنشئات] {term "datatype"}[نوع البيانات]، والبرامج التي قد تقع في {term "infinite loop"}[حلقة لانهائية].
ويضمن Lean أن كل تعابير {kw}`match` تغطّي كل الحالات، وأن كل {term "recursive function"}[الدوال العودية] إما {term "structural recursion"}[عودية بنيويًا] وإما لها {term "proof"}[برهان] صريح على {term "termination"}[الإنهاء].

لكن بعض البرامج الحقيقية تتطلّب إمكانية الدوران في حلقة لانهائية، لأنها تعالج بيانات قد تكون لانهائية، مثل {term "stream"}[دفوق] POSIX.
ويوفّر Lean مخرجًا: الدوال التي يُوسم تعريفها بـ {kw}`partial` لا يُشترط أن تنتهي.
ولهذا ثمن.
فلأن {term "type"}[الأنواع] جزء {term "first-class"}[من الدرجة الأولى] في لغة Lean، يمكن للدوال أن تُرجع أنواعًا.
لكن {term "partial function"}[الدوال الجزئية] لا تُقيَّم في أثناء {term "type checking"}[فحص الأنواع]، لأن حلقة لانهائية في دالة قد تجعل {term "type checker"}[فاحص الأنواع] يدخل في حلقة لانهائية.
وفوق ذلك، لا تستطيع البراهين الرياضية فحص تعريفات الدوال الجزئية، مما يعني أن البرامج التي تستعملها أقلّ طواعية بكثير {term "formal proof"}[للبرهان الصوري].
