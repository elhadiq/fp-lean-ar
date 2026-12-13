module
public import VersoManual
import FPLean.Examples

import FPLean.TypeClasses.Pos
import FPLean.TypeClasses.Polymorphism
import FPLean.TypeClasses.OutParams
import FPLean.TypeClasses.Indexing
import FPLean.TypeClasses.Coercions
import FPLean.TypeClasses.Conveniences
import FPLean.TypeClasses.StandardClasses
import FPLean.TypeClasses.Summary

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Classes"

set_option pp.rawOnError true

#doc (Manual) "{term \"overloading\"}[التحميل الزائد] و{term \"type class\"}[فئات الأنواع]" =>
%%%
tag := "type-classes"
file := "type-classes"
%%%

في لغات كثيرة، تحظى {term "datatype"}[أنواع البيانات] المدمجة في اللغة بمعاملة خاصة.
فمثلًا، في C و Java يمكن استعمال {lit}`+` لجمع {c}`float`s و{c}`int`s، لكن لا يمكن استعماله لجمع أعداد ذات دقة اعتباطية من {term "library"}[مكتبة] خارجية.
وبالمثل، يمكن استعمال {term "literal"}[القيم الحرفية] العددية مباشرةً مع {term "type"}[الأنواع] المدمجة، لا مع أنواع الأعداد التي يعرّفها المستخدم.
وتوفّر لغات أخرى آلية {deftech (key := "overloading")}_للتحميل الزائد_ {term "operator"}[للمؤثِّرات]، يمكن بها إعطاء {term "operator"}[المؤثِّر] نفسه معنًى {term "type"}[لنوع] جديد.
وفي هذه اللغات، مثل C++ و C#، يمكن إجراء {term "overloading"}[التحميل الزائد] لطائفة واسعة من {term "operator"}[المؤثِّرات] المدمجة، ويستعمل {term "compiler"}[المترجم] {term "type checker"}[فاحص الأنواع] لاختيار {term "implementation"}[تنفيذ] بعينه.

وإلى جانب {term "literal"}[القيم الحرفية] العددية و{term "operator"}[المؤثِّرات]، تسمح لغات كثيرة {term "overloading"}[بالتحميل الزائد] {term "function"}[للدوال] أو {term "method"}[الطرائق].
ففي C++ و Java و C# و Kotlin، يُسمَح بعدة {term "implementation"}[تنفيذات] {term "method"}[لطريقة] واحدة، تختلف في عدد {term "argument"}[الوسائط] وأنواعها.
ويستعمل {term "compiler"}[المترجم] عدد {term "argument"}[الوسائط] وأنواعها لتحديد النسخة المقصودة من {term "overloading"}[التحميل الزائد].

{term "overloading"}[للتحميل الزائد] للدوال و{term "operator"}[المؤثِّرات] قيد أساسي: لا تستطيع الدوال {term "polymorphism"}[متعددة الأشكال] أن تقصر {term "type argument"}[وسائطها النوعية] على الأنواع التي يوجد لها تحميل زائد معيّن.
فمثلًا، قد تُعرَّف {term "method"}[طريقة] محمَّلة تحميلًا زائدًا للسلاسل النصية ومصفوفات البايتات ومؤشّرات الملفات، لكن لا سبيل إلى كتابة {term "method"}[طريقة] ثانية تعمل مع أيٍّ منها.
بل يجب أن تُحمَّل هذه {term "method"}[الطريقة] الثانية بدورها تحميلًا زائدًا لكل نوع له تحميل زائد من {term "method"}[الطريقة] الأصلية، فينتج عن ذلك كثير من {term "boilerplate"}[التعريفات المتكرّرة] بدلًا من تعريف واحد متعدد الأشكال.
ومن عواقب هذا القيد أيضًا أن بعض {term "operator"}[المؤثِّرات] (مثل المساواة في Java) ينتهي بها الأمر إلى أن تُعرَّف لـ_كل_ تركيبة من {term "argument"}[الوسائط]، حتى حين لا يكون لذلك معنى بالضرورة.
وإذا لم يكن المبرمجون حذرين جدًا، فقد يؤدّي هذا إلى {term "program"}[برامج] تنهار في {term "runtime"}[وقت التنفيذ] أو تحسب نتيجة خاطئة دون أي إنذار.

تُنفِّذ Lean {term "overloading"}[التحميل الزائد] بآلية تُسمّى {deftech (key := "type classes")}_فئات الأنواع_، ابتكرتها Haskell أولًا، تسمح {term "overloading"}[بالتحميل الزائد] {term "operator"}[للمؤثِّرات] و{term "function"}[الدوال] و{term "literal"}[القيم الحرفية] على نحو ينسجم جيدًا مع {term "polymorphism"}[تعدد الأشكال].
تصف {term "type class"}[فئة الأنواع] مجموعة من العمليات القابلة {term "overloading"}[للتحميل الزائد].
ولتحميل هذه العمليات تحميلًا زائدًا لنوع جديد، يُنشأ _{term "instance"}[مثيل]_ يحتوي على {term "implementation"}[تنفيذ] لكل عملية للنوع الجديد.
فمثلًا، تصف {term "type class"}[فئة الأنواع] المسمّاة {anchorName chapterIntro}`Add` الأنواعَ التي تقبل الجمع، ويوفّر {term "instance"}[مثيل] {anchorTerm chapterIntro}`Add` للنوع {anchorTerm chapterIntro}`Nat` {term "implementation"}[تنفيذًا] للجمع على {anchorTerm chapterIntro}`Nat`.

قد يربك المصطلحان _{term "class (OOP)"}[صنف]_ و_{term "instance"}[مثيل]_ من اعتاد اللغات {term "object-oriented programming"}[كائنية التوجه]، لأنهما لا يرتبطان ارتباطًا وثيقًا بالأصناف والمثيلات في تلك اللغات.
لكنهما يشتركان معها في جذور واحدة: ففي اللغة اليومية، تدلّ كلمة «فئة» على جماعة تشترك في صفات مشتركة.
وصحيح أن {term "class (OOP)"}[الأصناف] في {term "object-oriented programming"}[البرمجة كائنية التوجه] تصف جماعات من {term "object (OOP)"}[الكائنات] ذات صفات مشتركة، لكن المصطلح يدلّ إضافةً إلى ذلك على آلية محدّدة في {term "programming language"}[لغة البرمجة] لوصف مثل هذه الجماعة.
و{term "type class"}[فئات الأنواع] أيضًا وسيلة لوصف أنواع تشترك في صفات مشتركة (هي {term "implementation"}[تنفيذات] عمليات معيّنة)، لكنها لا تشترك في الحقيقة في شيء آخر مع {term "class (OOP)"}[الأصناف] كما في {term "object-oriented programming"}[البرمجة كائنية التوجه].

{term "type class"}[فئة الأنواع] في Lean أقرب بكثير إلى _{term "interface"}[الواجهة]_ (interface) في Java أو C#.
فكلٌّ من {term "type class"}[فئات الأنواع] و{term "interface"}[الواجهات] يصف مجموعة من العمليات المترابطة مفهوميًا، تُنفَّذ لنوع أو لمجموعة من الأنواع.
وبالمثل، فإن {term "instance"}[مثيل] {term "type class"}[فئة الأنواع] أشبه بالشفرة التي تفرضها {term "interface"}[الواجهات] المنفَّذة في {term "class (OOP)"}[صنف] من أصناف Java أو C#، لا بمثيل من {term "class (OOP)"}[صنف] في Java أو C#.
وخلافًا {term "interface"}[للواجهات] في Java أو C#، يمكن إعطاء الأنواع {term "instance"}[مثيلات] {term "type class"}[لفئات أنواع] لا يملك مؤلف النوع الوصول إليها.
وهي بهذا شديدة الشبه بـ {term "trait"}[السمات] (traits) في Rust.

{include 1 FPLean.TypeClasses.Pos}

{include 1 FPLean.TypeClasses.Polymorphism}

{include 1 FPLean.TypeClasses.OutParams}

{include 1 FPLean.TypeClasses.Indexing}

{include 1 FPLean.TypeClasses.StandardClasses}

{include 1 FPLean.TypeClasses.Coercions}

{include 1 FPLean.TypeClasses.Conveniences}

{include 1 FPLean.TypeClasses.Summary}
