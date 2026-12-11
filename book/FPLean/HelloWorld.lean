module
public import VersoManual
import FPLean.Examples

import FPLean.HelloWorld.RunningAProgram
import FPLean.HelloWorld.StepByStep
import FPLean.HelloWorld.StartingAProject
import FPLean.HelloWorld.Cat
import FPLean.HelloWorld.Conveniences
import FPLean.HelloWorld.Summary


open Verso.Genre Manual
open Verso Code External

open FPLean


#doc (Manual) "Hello, World!" =>
%%%
tag := "hello-world"
file := "hello-world"
%%%

صُمِّمت Lean لتوفّر بيئة تفاعلية غنية، يحصل فيها المبرمجون على قدر كبير من {term "feedback"}[التغذية الراجعة] من اللغة دون أن يغادروا {term "text editor"}[محرِّر النصوص] المفضّل لديهم، لكنها مع ذلك لغة يمكن أن تُكتَب بها {term "program"}[برامج] حقيقية.
وهذا يعني أن لها أيضًا {term "compiler"}[مترجمًا] يعمل في {term "batch mode"}[وضع الدُّفعات]، و{term "build system"}[نظام بناء]، و{term "package manager"}[مدير حزم]، وسائر الأدوات اللازمة لكتابة {term "program"}[البرامج].

وإذا كان {ref "getting-to-know"}[الفصل السابق] قد قدّم أساسيات {term "functional programming"}[البرمجة الدالية] في Lean، فإن هذا الفصل يشرح كيف تبدأ مشروعًا برمجيًا، و{term "compilation"}[تترجمه]، و{term "run"}[تشغّل] الناتج.
{term "program"}[البرامج] التي {term "run"}[تعمل] وتتفاعل مع بيئتها (كأن تقرأ {term "input"}[المُدخَلات] من {term "standard input"}[الدخل القياسي] أو تنشئ {term "file"}[ملفات]) يصعب التوفيق بينها وبين فهم {term "computation"}[الحساب] على أنه {term "evaluation"}[تقييم] {term "mathematical expression"}[للتعابير الرياضية].
وإضافةً إلى وصف أدوات البناء في Lean، يقدّم هذا الفصل أيضًا طريقة للتفكير في {term "functional program"}[البرامج الدالية] التي تتفاعل مع العالم.

{include 1 FPLean.HelloWorld.RunningAProgram}

{include 1 FPLean.HelloWorld.StepByStep}

{include 1 FPLean.HelloWorld.StartingAProject}

{include 1 FPLean.HelloWorld.Cat}

{include 1 FPLean.HelloWorld.Conveniences}

{include 1 FPLean.HelloWorld.Summary}
