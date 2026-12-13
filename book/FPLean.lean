import VersoManual
import FPLean.ArabicTerm

import FPLean.Intro
import FPLean.Acks
import FPLean.GettingToKnow
import FPLean.HelloWorld
import FPLean.PropsProofsIndexing
import FPLean.TypeClasses
import FPLean.Monads
import FPLean.FunctorApplicativeMonad
import FPLean.MonadTransformers
import FPLean.DependentTypes
import FPLean.TacticsInductionProofs
import FPLean.ProgramsProofs
import FPLean.NextSteps

open Verso.Genre Manual
open Verso Code External
open FPLean (term)

open Verso Doc Elab in
open Lean (quote) in
@[role_expander versionString]
def versionString : RoleExpander
  | #[], #[] => do
    let version ← IO.FS.readFile "../examples/lean-toolchain"
    let version := version.trimAscii.dropPrefix "leanprover/lean4:" |>.copy
    pure #[← ``(Verso.Doc.Inline.code $(quote version))]
  | _, _ => throwError "Unexpected arguments"


#doc (Manual) "{term \"functional programming\"}[البرمجة الدالية] في Lean" =>

%%%
authors := ["David Thrane Christiansen"]
%%%


_حقوق النشر محفوظة © Microsoft Corporation 2023 و Lean FRO, LLC 2023–2026_

_الترجمة العربية: Claude — المراجعة والتدقيق: Zouhair El Hadiq_

> *حالة هذه الترجمة: الإصدار 0.x (مسودة).*
> أُنجزت هذه الترجمة العربية بواسطة Claude (نموذج ذكاء اصطناعي من Anthropic)، وما تزال قيد التدقيق من قِبل Zouhair El Hadiq.
> إصدارات 0.x مسودات، وليست جاهزة للاستعمال بعد.
> وبعد أن يُتمّ الأستاذ Zouhair El Hadiq تدقيق الترجمة، يمكن نشر إصدارات 1.x.
> ونحن منفتحون على التعاون في تدقيق الترجمة: يُرجى فتح مسألة (issue) أو طلب سحب (pull request) في [مستودع الترجمة](https://github.com/elhadiq/fp-lean-ar).
>
> _Status of this translation: version 0.x (draft). This Arabic translation was made by Claude (an AI model by Anthropic) and is still being checked by Zouhair El Hadiq. The 0.x versions are drafts and are not yet ready for use. Once Professor Zouhair El Hadiq has checked the translation, 1.x releases may be published. We are open to collaboration in checking the translation: please open an issue or a pull request in the [translation repository](https://github.com/elhadiq/fp-lean-ar)._



هذا كتاب مجاني عن استعمال Lean {term "programming language"}[لغةَ برمجة]. جميع أمثلة {term "source code"}[الشفرة] مختبَرة على الإصدار {versionString}[] من Lean.

{include 1 FPLean.Intro}

{include 1 FPLean.Acks}

{include 1 FPLean.GettingToKnow}

{include 1 FPLean.HelloWorld}

{include 1 FPLean.PropsProofsIndexing}

{include 1 FPLean.TypeClasses}

{include 1 FPLean.Monads}

{include 1 FPLean.FunctorApplicativeMonad}

{include 1 FPLean.MonadTransformers}

{include 1 FPLean.DependentTypes}

{include 1 FPLean.TacticsInductionProofs}

{include 1 FPLean.ProgramsProofs}

{include 1 FPLean.NextSteps}
