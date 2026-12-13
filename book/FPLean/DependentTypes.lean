module
public import VersoManual
import FPLean.Examples

import FPLean.DependentTypes.IndexedFamilies
import FPLean.DependentTypes.UniversePattern
import FPLean.DependentTypes.TypedQueries
import FPLean.DependentTypes.IndicesParametersUniverses
import FPLean.DependentTypes.Pitfalls
import FPLean.DependentTypes.Summary

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.DependentTypes"

#doc (Manual) "البرمجة {term \"dependent type\"}[بالأنواع المعتمدة]" =>
%%%
tag := "dependent-types"
file := "dependent-types"
%%%

في معظم {term "programming language"}[لغات البرمجة] ذات الأنواع الساكنة، ثمة حاجز محكم بين عالَم {term "type"}[الأنواع] وعالَم {term "program"}[البرامج].
فللأنواع وللبرامج {term "grammar"}[قواعد] نحوية مختلفة، وتُستعمَل في أوقات مختلفة.
تُستعمَل {term "type"}[الأنواع] عادةً في {term "compile time"}[وقت الترجمة]، للتحقّق من أن {term "program"}[البرنامج] يحترم {term "invariant"}[لامتغيّرات] معيّنة.
وتُستعمَل {term "program"}[البرامج] في {term "runtime"}[وقت التنفيذ]، لإجراء {term "computation"}[الحسابات] فعلًا.
وحين يتفاعل العالَمان، يكون ذلك عادةً في صورة {term "operator"}[مؤثِّر] يميّز الحالات بحسب النوع، مثل فحص «instance-of»، أو {term "operator"}[مؤثِّر] {term "cast"}[تحويل نوع] يزوّد {term "type checker"}[فاحص الأنواع] بمعلومات لم تكن متاحة له، على أن يُتحقَّق منها في {term "runtime"}[وقت التنفيذ].
بعبارة أخرى، يتمثّل التفاعل في إدخال {term "type"}[الأنواع] إلى عالَم {term "program"}[البرامج]، حيث تكتسب معنًى محدودًا في {term "runtime"}[وقت التنفيذ].

لا تفرض Lean هذا الفصل الصارم.
ففي Lean، يمكن {term "program"}[للبرامج] أن تحسب {term "type"}[أنواعًا]، ويمكن {term "type"}[للأنواع] أن تحتوي على {term "program"}[برامج].
ووضع {term "program"}[البرامج] في {term "type"}[الأنواع] يتيح استعمال قدرتها الحسابية كاملة في {term "compile time"}[وقت الترجمة]، والقدرة على إعادة {term "type"}[الأنواع] من {term "function"}[الدوال] تجعل {term "type"}[الأنواع] مشاركًا من الدرجة الأولى في عملية البرمجة.

{term "dependent type"}[_الأنواع المعتمدة_] أنواع تحتوي على {term "expression"}[تعابير] ليست أنواعًا.
ومن المصادر الشائعة {term "dependent type"}[للأنواع المعتمدة] {term "named argument"}[الوسيط المسمّى] {term "function"}[لدالة] ما.
فمثلًا، تعيد {term "function"}[الدالة] {anchorName natOrStringThree}`natOrStringThree` إمّا عددًا طبيعيًا وإمّا سلسلة نصية، بحسب قيمة {anchorName natOrStringThree}`Bool` التي تُمرَّر إليها:

```anchor natOrStringThree
def natOrStringThree (b : Bool) : if b then Nat else String :=
  match b with
  | true => (3 : Nat)
  | false => "three"
```

ومن الأمثلة الأخرى على {term "dependent type"}[الأنواع المعتمدة]:
 * يحتوي {ref "polymorphism"}[القسم التمهيدي عن تعدد الأشكال] على {anchorName posOrNegThree (module:= Examples.Intro)}`posOrNegThree`، حيث يعتمد نوع الإرجاع {term "function"}[للدالة] على {term "value"}[قيمة] {term "argument"}[الوسيط].
 * تعتمد {ref "literal-numbers"}[{term "type class"}[فئة الأنواع] {anchorName OfNat (module := Examples.Classes)}`OfNat`] على {term "literal"}[القيمة الحرفية] للعدد الطبيعي المستعمَلة بعينها.
 * تعتمد {ref "validated-input"}[{term "structure"}[البنية] {anchorName CheckedInput (module := Examples.FunctorApplicativeMonad)}`CheckedInput`]، المستعمَلة في مثال أدوات التحقّق، على السنة التي جرى فيها التحقّق.
 * تحتوي {ref "subtypes"}[{term "subtype"}[الأنواع الفرعية]] على {term "proposition"}[قضايا] تشير إلى {term "value"}[قيم] معيّنة.
 * كل {term "proposition"}[القضايا] المثيرة للاهتمام تقريبًا، ومنها تلك التي تحدّد صحة {ref "props-proofs-indexing"}[ترميز فهرسة المصفوفات]، {term "type"}[أنواع] تحتوي على {term "value"}[قيم]، فهي إذن {term "dependent type"}[أنواع معتمدة].

تزيد {term "dependent type"}[الأنواع المعتمدة] قوة {term "type system"}[نظام الأنواع] زيادة هائلة.
فمرونة أنواع الإرجاع التي تتفرّع بحسب {term "value"}[قيم] {term "argument"}[الوسائط] تتيح كتابة {term "program"}[برامج] لا يسهل إعطاؤها أنواعًا في أنظمة أنواع أخرى.
وفي الوقت نفسه، تسمح {term "dependent type"}[الأنواع المعتمدة] {term "type signature"}[لتوقيع النوع] بأن يقيّد {term "value"}[القيم] التي يمكن أن تعيدها {term "function"}[الدالة]، فيُمكن فرض {term "invariant"}[لامتغيّرات] قوية في {term "compile time"}[وقت الترجمة].

لكن البرمجة {term "dependent type"}[بالأنواع المعتمدة] قد تكون معقّدة جدًا، وهي تتطلّب مجموعة كاملة من المهارات تتجاوز {term "functional programming"}[البرمجة الدالية].
فقد يصعب الوفاء {term "specification"}[بمواصفات] ذات قدرة تعبيرية عالية، وثمة خطر حقيقي في أن يوقع المرء نفسه في تعقيدات تحول دون إكمال {term "program"}[البرنامج].
ومن جهة أخرى، قد تقود هذه العملية إلى فهم جديد، يمكن التعبير عنه في نوع أدقّ يمكن الوفاء به.
ومع أن هذا الفصل لا يلامس إلا سطح البرمجة {term "dependent type"}[بالأنواع المعتمدة]، فهي موضوع عميق يستحق كتابًا كاملًا خاصًا به.

{include 1 FPLean.DependentTypes.IndexedFamilies}

{include 1 FPLean.DependentTypes.UniversePattern}

{include 1 FPLean.DependentTypes.TypedQueries}

{include 1 FPLean.DependentTypes.IndicesParametersUniverses}

{include 1 FPLean.DependentTypes.Pitfalls}

{include 1 FPLean.DependentTypes.Summary}
