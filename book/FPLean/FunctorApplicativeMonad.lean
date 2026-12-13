module
public import VersoManual
import FPLean.Examples
import FPLean.FunctorApplicativeMonad.Inheritance
import FPLean.FunctorApplicativeMonad.Applicative
import FPLean.FunctorApplicativeMonad.ApplicativeContract
import FPLean.FunctorApplicativeMonad.Alternative
import FPLean.FunctorApplicativeMonad.Universes
import FPLean.FunctorApplicativeMonad.Complete
import FPLean.FunctorApplicativeMonad.Summary


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.FunctorApplicativeMonad"

#doc (Manual) "{term \"functor\"}[الداليات]، و{term \"applicative functor\"}[الداليات التطبيقية]، و{term \"monad\"}[المونادات]" =>
%%%
file := "Functors___-Applicative-Functors___-and-Monads"
%%%

يصف كلٌّ من {anchorTerm FunctorPair}`Functor` و{moduleName}`Monad` عملياتٍ على أنواع ما زالت تنتظر {term "type argument"}[وسيطًا نوعيًا].
ومن طرق فهمهما أن {anchorTerm FunctorPair}`Functor` يصف {term "container"}[حاويات] يمكن تحويل البيانات المحتواة فيها، وأن {moduleName}`Monad` يصف ترميزًا {term "program"}[للبرامج] ذات {term "side effect"}[الآثار الجانبية].
غير أن هذا الفهم ناقص.
فالنوع {moduleName}`Option` في نهاية المطاف له {term "instance"}[مثيلات] لكلٍّ من {moduleName}`Functor` و{moduleName}`Monad`، وهو يمثّل في آنٍ واحد {term "value"}[قيمة] اختيارية _و_{term "computation"}[حسابًا] قد يفشل في إعادة {term "value"}[قيمة].

من منظور {term "data structure"}[بنى البيانات]، يشبه {anchorName AlternativeOption}`Option` قليلًا نوعًا يقبل القيمة الفارغة، أو {term "list"}[قائمة] لا يمكن أن تحتوي على أكثر من عنصر واحد.
ومن منظور {term "control structure"}[بنى التحكم]، يمثّل {anchorName AlternativeOption}`Option` {term "computation"}[حسابًا] قد ينتهي مبكرًا دون نتيجة.
وفي العادة، أسهل طريقة للتفكير في {term "program"}[البرامج] التي تستعمل {term "instance"}[مثيل] {anchorName FunctorValidate}`Functor` أنها تستعمل {anchorName AlternativeOption}`Option` {term "data structure"}[بنيةَ بيانات]، وأسهل طريقة للتفكير في {term "program"}[البرامج] التي تستعمل {term "instance"}[مثيل] {anchorName MonadExtends}`Monad` أنها تستعمل {anchorName AlternativeOption}`Option` للسماح بالفشل المبكر، لكن تعلّم استعمال هذين المنظورين كليهما بطلاقة جزء مهم من إتقان {term "functional programming"}[البرمجة الدالية].

ثمة علاقة أعمق بين {term "functor"}[الداليات] و{term "monad"}[المونادات].
فقد تبيّن أن _كل {term "monad"}[موناد] هو {term "functor"}[دالي]_.
ويمكن قول ذلك بطريقة أخرى: {term "abstraction"}[تجريد] {term "monad"}[الموناد] أقوى من {term "abstraction"}[تجريد] {term "functor"}[الدالي]، لأنه ليس كل {term "functor"}[دالي] {term "monad"}[مونادًا].
وفضلًا عن ذلك، ثمة {term "abstraction"}[تجريد] وسيط إضافي يُسمّى _{term "applicative functor"}[الداليات التطبيقية]_، له من القوة ما يكفي لكتابة {term "program"}[برامج] مثيرة للاهتمام كثيرة، ومع ذلك يسمح {term "library"}[بمكتبات] لا يمكنها استعمال {term "interface"}[واجهة] {anchorName MonadExtends}`Monad`.
توفّر {term "type class"}[فئة الأنواع] {anchorName ApplicativeValidate}`Applicative` العمليات القابلة {term "overloading"}[للتحميل الزائد] الخاصة {term "applicative functor"}[بالداليات التطبيقية].
كل {term "monad"}[موناد] هو {term "applicative functor"}[دالي تطبيقي]، وكل {term "applicative functor"}[دالي تطبيقي] هو {term "functor"}[دالي]، لكن العكس لا يصحّ.

{include 1 FPLean.FunctorApplicativeMonad.Inheritance}

{include 1 FPLean.FunctorApplicativeMonad.Applicative}

{include 1 FPLean.FunctorApplicativeMonad.ApplicativeContract}

{include 1 FPLean.FunctorApplicativeMonad.Alternative}

{include 1 FPLean.FunctorApplicativeMonad.Universes}

{include 1 FPLean.FunctorApplicativeMonad.Complete}

{include 1 FPLean.FunctorApplicativeMonad.Summary}
