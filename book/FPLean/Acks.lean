module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.TODO"

#doc (Manual) "شكر وتقدير" =>
%%%
number := false
file := "Acknowledgments"
%%%


صدر هذا الكتاب المجاني على الإنترنت بفضل الدعم السخي من Microsoft Research، التي موّلت كتابته وإتاحته للجميع مجانًا.
وفي أثناء الكتابة، وضعت خبرة فريق تطوير Lean في متناولي، للإجابة عن أسئلتي ولجعل Lean أسهل استعمالًا.
وأخصّ بالذكر Leonardo de Moura الذي أطلق المشروع وساعدني على البدء، و Chris Lovett الذي أعدّ {term "continuous integration (CI)"}[التكامل المستمر] (CI) وأتمتة {term "deploy / deployment"}[النشر] وقدّم {term "feedback"}[تغذية راجعة] قيّمة بوصفه قارئًا تجريبيًا، و Gabriel Ebner الذي قدّم مراجعات تقنية، و Sarah Smith التي حرصت على حسن سير الجانب الإداري، و Vanessa Rodriguez التي ساعدتني على تشخيص تفاعل معقّد بين {term "library"}[مكتبة] تلوين {term "source code"}[الشفرة المصدرية] وبعض إصدارات Safari على iOS.

استغرقت كتابة هذا الكتاب ساعات كثيرة خارج أوقات العمل المعتادة.
فقد تحمّلت زوجتي Ellie Thrane Christiansen نصيبًا أكبر من المعتاد في تدبير شؤون الأسرة، ولولا ذلك لما وُجد هذا الكتاب.
ولم يكن يوم عمل إضافي كل أسبوع أمرًا يسيرًا على أسرتي، فشكرًا لكم على صبركم ودعمكم في أثناء كتابتي.

قدّم مجتمع Lean على الإنترنت دعمًا متحمّسًا للمشروع، تقنيًا ومعنويًا.
وأخصّ بالذكر Sebastian Ullrich الذي قدّم مساعدة حاسمة حين كنت أتعلّم نظام {term "metaprogramming"}[البرمجة الفوقية] في Lean، لكتابة الشفرة الداعمة التي سمحت بالتحقّق من نصوص {term "error message"}[رسائل الخطأ] في {term "continuous integration (CI)"}[التكامل المستمر] وبإدراجها بسهولة في الكتاب نفسه.
وفي غضون ساعات من نشر كل مراجعة جديدة، كان القرّاء المتحمّسون يكتشفون الأخطاء، ويقدّمون الاقتراحات، ويغمرونني بلطفهم.
وأودّ أن أشكر خاصةً Arien Malec و Asta Halkjær From و Bulhwi Cha و Craig Stuntz و Daniel Fabian و Evgenia Karunus و eyelash و Floris van Doorn و František Silváši و Henrik Böving و Ian Young و Jeremy Salwen و Jireh Loreaux و Kevin Buzzard و Lars Ericson و Liu Yuxi و Mac Malone و Malcolm Langfield و Mario Carneiro و Newell Jensen و Patrick Massot و Paul Chisholm و Pietro Monticone و Tomas Puverle و Yaël Dillies و Zhiyuan Bao و Zyad Hassan على اقتراحاتهم الكثيرة، الأسلوبية منها والتقنية.
