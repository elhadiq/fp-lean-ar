module
public import VersoManual
import FPLean.Examples
import FPLean.GettingToKnow.Evaluating
import FPLean.GettingToKnow.Types
import FPLean.GettingToKnow.FunctionsDefinitions
import FPLean.GettingToKnow.Structures
import FPLean.GettingToKnow.Strings
import FPLean.GettingToKnow.DatatypesPatterns
import FPLean.GettingToKnow.Polymorphism
import FPLean.GettingToKnow.Conveniences
import FPLean.GettingToKnow.Summary

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Hello"


#doc (Manual) "التعرّف على Lean" =>
%%%
tag := "getting-to-know"
file := "getting-to-know"
%%%

جرت العادة أن تُقدَّم {term "programming language"}[لغة البرمجة] {term "compilation"}[بترجمة] {term "program"}[برنامج] يعرض {moduleTerm}`"Hello, world!"` على {term "console"}[طرفية التحكم] ثم {term "run"}[تشغيله].
يتحقّق هذا {term "program"}[البرنامج] البسيط من أن {term "tooling"}[أدوات اللغة] مثبّتة تثبيتًا صحيحًا، ومن أن المبرمج قادر على {term "run"}[تشغيل] الشفرة المترجَمة.

غير أن البرمجة تغيّرت منذ سبعينيات القرن الماضي.
فاليوم تُدمَج {term "compiler"}[المترجمات] عادةً في {term "text editor"}[محرِّرات النصوص]، وتقدّم {term "programming environment"}[بيئة البرمجة] {term "feedback"}[تغذية راجعة] في أثناء كتابة {term "program"}[البرنامج].
ولا تشذّ Lean عن ذلك: فهي تطبّق نسخة موسَّعة من {term "Language Server Protocol"}[بروتوكول خادم اللغة] (Language Server Protocol) تتيح لها التواصل مع {term "text editor"}[محرِّر النصوص] وتقديم {term "feedback"}[التغذية الراجعة] في أثناء كتابة المستخدم.

تقدّم لغات متنوّعة مثل Python و Haskell و JavaScript {term "read-eval-print loop"}[حلقة «اقرأ-قيِّم-اطبع»] (read-eval-print-loop، أو REPL)، المعروفة أيضًا {term "interactive toplevel"}[بالمستوى الأعلى التفاعلي] أو {term "browser console"}[بطرفية المتصفّح]، والتي يمكن فيها إدخال {term "expression"}[التعابير] أو {term "statement (programming)"}[التعليمات].
ثم تحسب اللغة نتيجة {term "input"}[ما أدخله المستخدم] وتعرضها.
أما Lean فتدمج هذه الميزات في التفاعل مع {term "text editor"}[المحرِّر]، إذ توفّر {term "command"}[أوامر] تجعل {term "text editor"}[محرِّر النصوص] يعرض {term "feedback"}[التغذية الراجعة] مدمجةً في نص {term "program"}[البرنامج] نفسه.
يقدّم هذا الفصل مقدّمة قصيرة إلى التفاعل مع Lean في {term "text editor"}[المحرِّر]، بينما يشرح الفصل {ref "hello-world"}[Hello, World!] كيفية استعمال Lean بالطريقة التقليدية من {term "command line"}[سطر الأوامر] في {term "batch mode"}[وضع الدُّفعات].

من الأفضل أن تقرأ هذا الكتاب و Lean مفتوحة في محرِّرك، فتتابع الشرح وتكتب كل مثال بنفسك. جرّب
الأمثلة كما تشاء، وانظر ماذا يحدث!

{include 1 FPLean.GettingToKnow.Evaluating}

{include 1 FPLean.GettingToKnow.Types}

{include 1 FPLean.GettingToKnow.FunctionsDefinitions}

{include 1 FPLean.GettingToKnow.Structures}

{include 1 FPLean.GettingToKnow.DatatypesPatterns}

{include 1 FPLean.GettingToKnow.Polymorphism}

{include 1 FPLean.GettingToKnow.Strings}

{include 1 FPLean.GettingToKnow.Conveniences}

{include 1 FPLean.GettingToKnow.Summary}
