module
public import VersoManual
import FPLean.Examples

import FPLean.ProgramsProofs.TailRecursion
import FPLean.ProgramsProofs.TailRecursionProofs
import FPLean.ProgramsProofs.ArraysTermination
import FPLean.ProgramsProofs.Inequalities
import FPLean.ProgramsProofs.Fin
import FPLean.ProgramsProofs.InsertionSort
import FPLean.ProgramsProofs.SpecialTypes
import FPLean.ProgramsProofs.Summary


open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.TODO"

#doc (Manual) "البرمجة والبرهان والأداء" =>
%%%
file := "Programming___-Proving___-and-Performance"
%%%

يتناول هذا الفصل البرمجة.
فعلى {term "program"}[البرامج] أن تحسب النتيجة الصحيحة، لكن عليها أيضًا أن تفعل ذلك بكفاءة.
ولكتابة {term "functional program"}[برامج دالية] فعّالة، من المهم أن تعرف كيف تستعمل {term "data structure"}[بنى البيانات] استعمالًا مناسبًا، وكيف تفكّر في الوقت والمساحة اللازمين {term "run"}[لتشغيل] {term "program"}[برنامج] ما.

ويتناول هذا الفصل أيضًا {term "proof"}[البراهين].
فمن أهم {term "data structure"}[بنى البيانات] للبرمجة الفعّالة في Lean {term "array"}[المصفوفة]، لكن الاستعمال الآمن {term "array"}[للمصفوفات] يتطلّب البرهان على أن {term "index"}[مؤشّرات] {term "array"}[المصفوفة] ضمن الحدود.
وفضلًا عن ذلك، فإن معظم {term "algorithm"}[الخوارزميات] المثيرة للاهتمام على {term "array"}[المصفوفات] لا تتبع نمط {term "structural recursion"}[العودية البنيوية]، بل تمرّ على عناصر {term "array"}[المصفوفة] {term "iteration"}[تكرارًا].
ومع أن هذه {term "algorithm"}[الخوارزميات] تنتهي، فلن تتمكّن Lean بالضرورة من التحقّق من ذلك آليًا.
ويمكن استعمال {term "proof"}[البراهين] لبيان سبب انتهاء {term "program"}[البرنامج].

كثيرًا ما تؤدّي إعادة كتابة {term "program"}[البرامج] لجعلها أسرع إلى شفرة أصعب فهمًا.
ويمكن {term "proof"}[للبراهين] أيضًا أن تُثبت أن برنامجين يحسبان دائمًا الأجوبة نفسها، حتى لو فعلا ذلك {term "algorithm"}[بخوارزميات] أو تقنيات {term "implementation"}[تنفيذ] مختلفة.
وبهذه الطريقة، يمكن أن يكون {term "program"}[البرنامج] البطيء والمباشر {term "specification"}[مواصفةً] للنسخة السريعة المعقّدة.

والجمع بين {term "proof"}[البراهين] والبرمجة يتيح {term "program"}[لبرامج] أن تكون آمنة وفعّالة معًا.
فالبراهين تسمح بحذف فحوص الحدود في {term "runtime"}[وقت التنفيذ]، وتجعل كثيرًا من {term "testing"}[الاختبارات] غير ضرورية، وتمنح ثقة عالية جدًا {term "program"}[بالبرنامج] دون أن تضيف أي كلفة على الأداء في {term "runtime"}[وقت التنفيذ].
غير أن البرهان على {term "theorem"}[مبرهنات] حول {term "program"}[البرامج] قد يستهلك وقتًا وجهدًا كبيرين، ولذلك تكون أدوات أخرى في الغالب أكثر اقتصادًا.

البرهان التفاعلي على {term "theorem"}[المبرهنات] موضوع عميق.
ولا يقدّم هذا الفصل إلا لمحة منه، موجّهة نحو {term "proof"}[البراهين] التي تظهر عمليًا في أثناء البرمجة بـ Lean.
فمعظم {term "theorem"}[المبرهنات] المثيرة للاهتمام لا ترتبط ارتباطًا وثيقًا بالبرمجة.
يُرجى الرجوع إلى {ref "next-steps"}[الخطوات التالية] للاطلاع على قائمة بالمصادر لتعلّم المزيد.
ولكن، كما هو الحال في تعلّم البرمجة، لا بديل عن التجربة العملية في تعلّم كتابة {term "proof"}[البراهين]، فقد حان وقت البدء!

{include 1 FPLean.ProgramsProofs.TailRecursion}

{include 1 FPLean.ProgramsProofs.TailRecursionProofs}

{include 1 FPLean.ProgramsProofs.ArraysTermination}

{include 1 FPLean.ProgramsProofs.Inequalities}

{include 1 FPLean.ProgramsProofs.Fin}

{include 1 FPLean.ProgramsProofs.InsertionSort}

{include 1 FPLean.ProgramsProofs.SpecialTypes}

{include 1 FPLean.ProgramsProofs.Summary}
