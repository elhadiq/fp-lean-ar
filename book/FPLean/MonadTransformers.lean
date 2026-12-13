module
public import VersoManual

import FPLean.Examples

import FPLean.MonadTransformers.ReaderIO
import FPLean.MonadTransformers.Transformers
import FPLean.MonadTransformers.Order
import FPLean.MonadTransformers.Do
import FPLean.MonadTransformers.Conveniences
import FPLean.MonadTransformers.Summary

open Verso.Genre Manual
open Verso Code External

open FPLean


set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Monads"

#doc (Manual) "{term \"monad transformer\"}[محوِّلات المونادات]" =>
%%%
file := "Monad-Transformers"
%%%

{term "monad"}[الموناد] طريقة لترميز مجموعة من {term "side effect"}[الآثار الجانبية] في لغة نقية.
وتوفّر {term "monad"}[المونادات] المختلفة آثارًا مختلفة، مثل {term "state"}[الحالة] و{term "error handling"}[معالجة الأخطاء].
بل إن كثيرًا من {term "monad"}[المونادات] توفّر آثارًا مفيدة غير متاحة في معظم اللغات، مثل البحث {term "nondeterministic"}[غير القطعي]، والقرّاء (readers)، وحتى {term "continuation"}[الاستمراريات].

يتكوّن التطبيق النموذجي من مجموعة أساسية من {term "function"}[الدوال] سهلة {term "testing"}[الاختبار] مكتوبة دون {term "monad"}[مونادات]، يقترن بها {term "wrapper"}[غلاف] خارجي يستعمل {term "monad"}[مونادًا] لترميز منطق التطبيق اللازم.
تُبنى هذه {term "monad"}[المونادات] من مكوّنات معروفة.
فمثلًا:
 * تُرمَّز {term "mutable state"}[الحالة القابلة للتغيير] بـ{term "parameter"}[معامل] {term "function"}[دالة] و{term "return value"}[قيمة إرجاع] من النوع نفسه
 * تُرمَّز {term "error handling"}[معالجة الأخطاء] بأن يكون نوع الإرجاع مشابهًا لـ {moduleName}`Except`، مع {term "constructor"}[بانيات] للنجاح والفشل
 * يُرمَّز {term "logging"}[التسجيل] بإقران {term "return value"}[قيمة الإرجاع] بالسجلّ

لكن كتابة كل {term "monad"}[موناد] يدويًا عمل مملّ، يتضمّن {term "boilerplate"}[تعريفات متكرّرة] لمختلف {term "type class"}[فئات الأنواع].
ويمكن أيضًا استخراج كل مكوّن من هذه المكوّنات إلى تعريف يعدّل {term "monad"}[مونادًا] آخر ليضيف إليه أثرًا إضافيًا.
ويُسمّى مثل هذا التعريف _{term "monad transformer"}[محوِّل مونادات]_.
ويمكن بناء {term "monad"}[موناد] محدّد من مجموعة من {term "monad transformer"}[محوِّلات المونادات]، وهذا يتيح إعادة استعمال الشفرة على نطاق أوسع بكثير.

{include 1 FPLean.MonadTransformers.ReaderIO}

{include 1 FPLean.MonadTransformers.Transformers}

{include 1 FPLean.MonadTransformers.Order}

{include 1 FPLean.MonadTransformers.Do}

{include 1 FPLean.MonadTransformers.Conveniences}

{include 1 FPLean.MonadTransformers.Summary}
