module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.Intro"

#doc (Manual) "مقدّمة" =>
%%%
htmlSplit := .never
number := false
file := "Introduction"
%%%

Lean {term "interactive theorem prover"}[مبرهِنُ نظريات تفاعلي] قائم على {term "dependent type theory"}[نظرية الأنواع المعتمدة].
طُوِّرت Lean في الأصل في Microsoft Research، ويجري تطويرها اليوم في [Lean FRO](https://lean-fro.org).
تجمع {term "dependent type theory"}[نظرية الأنواع المعتمدة] بين عالَمَي {term "program"}[البرامج] و{term "proof"}[البراهين]؛ ولذلك فإن Lean {term "programming language"}[لغة برمجة] أيضًا.
تأخذ Lean طبيعتها المزدوجة هذه بجدّية، وهي مصمَّمة لتصلح {term "programming language"}[لغةَ برمجة] عامة الأغراض، بل إن Lean نفسها مكتوبة بـ Lean.
يتناول هذا الكتاب كتابة {term "program"}[البرامج] في Lean.

حين يُنظَر إلى Lean بوصفها {term "programming language"}[لغة برمجة]، فهي {term "functional language"}[لغة دالية] صارمة ونقية ذات {term "dependent type"}[أنواع معتمدة].
وجزء كبير من تعلّم البرمجة بـ Lean هو أن تتعلّم كيف تؤثّر كل صفة من هذه الصفات في طريقة كتابة {term "program"}[البرامج]، وكيف تفكّر كما يفكّر مبرمج دالي.
تعني {term "strictness"}[_الصرامة_] أن {term "function call"}[استدعاءات الدوال] في Lean تعمل كما تعمل في معظم اللغات: تُحسَب {term "argument"}[الوسائط] حسابًا تامًّا قبل أن يبدأ تنفيذ جسم {term "function"}[الدالة].
ويعني _النقاء_ أن {term "program"}[برامج] Lean لا يمكن أن تكون لها {term "side effect"}[آثار جانبية]، مثل تعديل مواقع في {term "memory"}[الذاكرة] أو إرسال رسائل البريد الإلكتروني أو حذف {term "file"}[الملفات]، ما لم يصرّح {term "type"}[نوع] {term "program"}[البرنامج] بذلك.
وLean لغة _دالية_ بمعنى أن {term "function"}[الدوال] {term "value"}[قيم] من الدرجة الأولى مثل أي {term "value"}[قيمة] أخرى، وأن نموذج {term "execution"}[التنفيذ] مستوحى من {term "evaluation"}[تقييم] {term "mathematical expression"}[التعابير الرياضية].
أما {term "dependent type"}[_الأنواع المعتمدة_]، وهي أغرب ما في Lean، فتجعل {term "type"}[الأنواع] جزءًا من الدرجة الأولى في اللغة، فيمكن أن تحتوي {term "type"}[الأنواع] على {term "program"}[برامج]، وأن تحسب {term "program"}[البرامج] {term "type"}[أنواعًا].

هذا الكتاب موجَّه إلى المبرمجين الذين يريدون تعلّم Lean، ولم يستعملوا بالضرورة {term "functional language"}[لغة برمجة دالية] من قبل.
ولا يُشترط الإلمام بلغات دالية مثل Haskell أو OCaml أو F#.
في المقابل، يفترض هذا الكتاب معرفة مفاهيم مثل {term "loop"}[الحلقات] و{term "function"}[الدوال] و{term "data structure"}[بنى البيانات]، وهي مفاهيم شائعة في معظم {term "programming language"}[لغات البرمجة].
ومع أن هذا الكتاب يُراد له أن يكون كتابًا أول جيدًا في {term "functional programming"}[البرمجة الدالية]، فإنه ليس كتابًا أول جيدًا في البرمجة عمومًا.

الرياضيون الذين يستعملون Lean {term "proof assistant"}[مساعدَ برهان] سيحتاجون على الأرجح في وقت ما إلى كتابة أدوات خاصة بهم لـ{term "proof automation"}[أتمتة البرهان].
وهذا الكتاب لهم أيضًا.
فكلما ازدادت هذه الأدوات تطوّرًا، صارت تشبه {term "program"}[البرامج] المكتوبة بـ{term "functional language"}[اللغات الدالية]، غير أن معظم الرياضيين العاملين تدرّبوا على لغات مثل Python و Mathematica.
ويمكن لهذا الكتاب أن يسدّ هذه الفجوة، فيمكّن مزيدًا من الرياضيين من كتابة أدوات لـ{term "proof automation"}[أتمتة البرهان] سهلة الصيانة والفهم.

صُمِّم هذا الكتاب ليُقرأ قراءة متتابعة، من أوله إلى آخره.
تُقدَّم المفاهيم واحدًا تلو الآخر، وتفترض الأقسام اللاحقة الإلمام بالأقسام السابقة.
وأحيانًا تتعمّق الفصول اللاحقة في موضوع لم يُتناوَل في البداية إلا بإيجاز.
تحتوي بعض أقسام الكتاب على تمارين.
وهي جديرة بأن تُحَلّ، لترسيخ فهمك للقسم.
ومن المفيد أيضًا أن تستكشف Lean في أثناء قراءة الكتاب، فتجد طرقًا جديدة ومبتكرة لاستعمال ما تعلّمته.

# الحصول على Lean
%%%
tag := "getting-lean"
file := "getting-lean"
%%%

قبل كتابة {term "program"}[البرامج] المكتوبة بـ Lean و{term "run"}[تشغيلها]، ستحتاج إلى إعداد Lean على حاسوبك.
تتكوّن أدوات Lean مما يأتي:

 * {lit}`elan` يدير {term "toolchain"}[سلاسل أدوات] {term "compiler"}[مترجم] Lean، على غرار {lit}`rustup` أو {lit}`ghcup`.
 * {lit}`lake` يبني {term "package"}[حزم] Lean و{term "dependency"}[اعتمادياتها]، على غرار {lit}`cargo` أو {lit}`make` أو Gradle.
 * {lit}`lean` يجري {term "type checking"}[فحص الأنواع] لملفات Lean المفردة ويترجمها، كما يزوّد أدوات المبرمجين بمعلومات عن الملفات التي تُكتَب حاليًا.
   في العادة، تستدعي أدواتٌ أخرى {lit}`lean`، لا المستخدمون مباشرة.
 * {term "plugin"}[إضافات] (plugins) لـ{term "text editor"}[المحرِّرات]، مثل Visual Studio Code أو Emacs، تتواصل مع {lit}`lean` وتعرض معلوماته بطريقة مريحة.

يُرجى الرجوع إلى [دليل Lean](https://lean-lang.org/lean4/doc/quickstart.html) للاطلاع على أحدث تعليمات تثبيت Lean.

# الأعراف الطباعية
%%%
tag := "typographical-conventions"
file := "typographical-conventions"
%%%

تُنسَّق أمثلة الشفرة التي تُعطى لـ Lean _مُدخَلًا_ هكذا:

```anchor add1
def add1 (n : Nat) : Nat := n + 1
```

```anchorTerm add1_7
#eval add1 7
```

السطر الأخير أعلاه (الذي يبدأ بـ {kw}`#eval`) {term "command"}[أمر] يطلب من Lean حساب جواب.
وتُنسَّق ردود Lean هكذا:

```anchorInfo add1_7
8
```

وتُنسَّق {term "error message"}[رسائل الخطأ] التي تعيدها Lean هكذا:

```anchorError add1_string
Application type mismatch: The argument
  "seven"
has type
  String
but is expected to have type
  Nat
in the application
  add1 "seven"
```

وتُنسَّق {term "warning"}[التحذيرات] هكذا:

```anchorWarning add1_warn
declaration uses `sorry`
```

# {term "unicode"}[يونيكود]
%%%
tag := "unicode"
file := "unicode"
%%%


تستعمل شفرة Lean المكتوبة على الطريقة المألوفة مجموعة متنوّعة من محارف {term "unicode"}[يونيكود] التي ليست جزءًا من {term "ascii"}[أسكي].
فمثلًا، تظهر الحروف اليونانية مثل {lit}`α` و{lit}`β` والسهم {lit}`→` كلّها في الفصل الأول من هذا الكتاب.
وهذا يتيح لشفرة Lean أن تقترب أكثر من {term "notation"}[الترميز] الرياضي المعتاد.

مع إعدادات Lean الافتراضية، يتيح كلٌّ من Visual Studio Code و Emacs كتابة هذه المحارف بشرطة مائلة عكسية ({lit}`\`) يتبعها اسم.
فمثلًا، لإدخال {lit}`α`، اكتب {lit}`\alpha`.
ولمعرفة طريقة كتابة محرف ما في Visual Studio Code، ضع مؤشّر الفأرة عليه وانظر إلى {term "tooltip"}[التلميح] الذي يظهر.
وفي Emacs، استعمل {lit}`C-c C-k` والمؤشّر على المحرف المقصود.



# سجلّ الإصدارات
%%%
tag := "release-history"
file := "release-history"
number := false
htmlSplit := .never
%%%

## ديسمبر 2026

بداية الإصدار العربي من الكتاب.

## أكتوبر 2025
%%%
tag := none
%%%

حُدِّث الكتاب ليوافق أحدث إصدار مستقر من Lean (الإصدار 4.23.0)، وصار يشرح {term "functional induction"}[الاستقراء الدالي] و{term "tactic"}[تكتيك] {tactic}`grind`.

## أغسطس 2025
%%%
tag := none
%%%

هذا إصدار صيانة لحلّ مشكلة في نسخ الشفرة من الكتاب ولصقها.

## يوليو 2025
%%%
tag := none
%%%

حُدِّث الكتاب ليوافق الإصدار 4.21 من Lean.

## يونيو 2025
%%%
tag := none
%%%

أُعيد تنسيق الكتاب باستعمال Verso.

## أبريل 2025
%%%
tag := none
%%%

حُدِّث الكتاب تحديثًا واسعًا، وصار يشرح الإصدار 4.18 من Lean.

## يناير 2024
%%%
tag := none
%%%

هذا إصدار صغير لإصلاح الأخطاء، يصلح تراجعًا في أحد {term "program"}[البرامج] المثالية.

## أكتوبر 2023
%%%
tag := none
%%%

في إصدار الصيانة الأول هذا، أُصلح عدد من المشكلات الصغيرة، وحُدِّث النص ليوافق أحدث إصدار من Lean.

## مايو 2023
%%%
tag := none
%%%

اكتمل الكتاب الآن! وبالمقارنة مع الإصدار التمهيدي لشهر أبريل، حُسِّنت تفاصيل صغيرة كثيرة وأُصلحت أخطاء طفيفة.

## أبريل 2023
%%%
tag := none
%%%

يضيف هذا الإصدار فاصلًا عن كتابة {term "proof"}[البراهين] باستعمال {term "tactic"}[التكتيكات]، وفصلًا أخيرًا يجمع بين مناقشة الأداء ونماذج الكلفة من جهة، و{term "proof"}[براهين] {term "termination"}[الإنهاء] وتكافؤ {term "program"}[البرامج] من جهة أخرى.
وهذا هو آخر إصدار قبل الإصدار النهائي.

## مارس 2023
%%%
tag := none
%%%

يضيف هذا الإصدار فصلًا عن البرمجة بـ{term "dependent type"}[الأنواع المعتمدة] و{term "indexed family"}[العائلات المفهرسة].

## يناير 2023
%%%
tag := none
%%%

يضيف هذا الإصدار فصلًا عن {term "monad transformer"}[محوِّلات المونادات] يتضمّن وصفًا للميزات {term "imperative"}[الأمرية] المتاحة في {term "do notation"}[ترميز] {kw}`do`.

## ديسمبر 2022
%%%
tag := none
%%%

يضيف هذا الإصدار فصلًا عن {term "applicative functor"}[الداليات التطبيقية] يشرح أيضًا {term "structure"}[البنى] و{term "type class"}[فئات الأنواع] بتفصيل أكبر.
ويرافق ذلك تحسينات في شرح {term "monad"}[المونادات].
تأخّر إصدار ديسمبر 2022 إلى يناير 2023 بسبب عطلة الشتاء.

## نوفمبر 2022
%%%
tag := none
%%%
يضيف هذا الإصدار فصلًا عن البرمجة بـ{term "monad"}[المونادات]. إضافةً إلى ذلك، حُدِّث مثال استعمال JSON في قسم {term "coercion"}[التحويلات الضمنية] ليتضمّن الشفرة كاملة.

## أكتوبر 2022
%%%
tag := none
%%%
يكمل هذا الإصدار الفصل الخاص بـ{term "type class"}[فئات الأنواع]. وأُضيف كذلك فاصل قصير يقدّم {term "proposition"}[القضايا] و{term "proof"}[البراهين] و{term "tactic"}[التكتيكات] قبل فصل {term "type class"}[فئات الأنواع] مباشرة، لأن قدرًا يسيرًا من الإلمام بهذه المفاهيم يساعد على فهم بعض {term "type class"}[فئات الأنواع] في {term "library"}[المكتبة] القياسية.

## سبتمبر 2022
%%%
tag := none
%%%
يضيف هذا الإصدار النصف الأول من فصل عن {term "type class"}[فئات الأنواع]، وهي آلية Lean {term "overloading"}[للتحميل الزائد] {term "operator"}[للمؤثِّرات] ووسيلة مهمة لتنظيم الشفرة وهيكلة {term "library"}[المكتبات]. إضافةً إلى ذلك، حُدِّث الفصل الثاني ليراعي التغييرات في واجهة {term "stream"}[التدفّقات] البرمجية في Lean.

## أغسطس 2022
%%%
tag := none
%%%
يضيف هذا الإصدار العام الثالث فصلًا ثانيًا، يشرح {term "compilation"}[ترجمة] {term "program"}[البرامج] و{term "run"}[تشغيلها]، ونموذج Lean في {term "side effect"}[الآثار الجانبية].

## يوليو 2022
%%%
tag := none
%%%
يكمل الإصدار العام الثاني الفصل الأول.

## يونيو 2022
%%%
tag := none
%%%
كان هذا أول إصدار عام، وتضمّن مقدّمة وجزءًا من الفصل الأول.


# عن المؤلف
%%%
tag := "about-the-author"
file := "about-the-author"
%%%

يستعمل David Thrane Christiansen {term "functional language"}[اللغات الدالية] منذ عشرين عامًا، و{term "dependent type"}[الأنواع المعتمدة] منذ عشرة أعوام.
ألّف مع Daniel P. Friedman كتاب [_The Little Typer_](https://thelittletyper.com/)، وهو مدخل إلى الأفكار الأساسية في {term "dependent type theory"}[نظرية الأنواع المعتمدة].
حصل على الدكتوراه من جامعة تكنولوجيا المعلومات في كوبنهاغن (IT University of Copenhagen).
وفي أثناء دراسته، كان من أبرز المساهمين في النسخة الأولى من لغة Idris.
ومنذ أن غادر الوسط الأكاديمي، عمل مطوّر برمجيات في Galois في بورتلاند بولاية أوريغون، وفي Deon Digital في كوبنهاغن بالدنمارك، وكان المدير التنفيذي لـ Haskell Foundation.
وفي وقت كتابة هذا الكتاب، يعمل في [Lean Focused Research Organization](https://lean-fro.org) متفرّغًا للعمل على Lean.

_حقوق النشر محفوظة © Microsoft Corporation 2023 و Lean FRO, LLC 2023–2026. الترجمة العربية: Claude — المراجعة والتدقيق: Zouhair El Hadiq._

# {term "license"}[الرخصة]
%%%
tag := "license"
file := "license"
%%%

{creativeCommons}

كتب David Thrane Christiansen النسخة الأصلية من الكتاب بموجب عقد مع Microsoft Corporation، التي تكرّمت بنشره تحت {term "license"}[رخصة] المشاع الإبداعي، نَسْب المُصنَّف 4.0 الدولية (Creative Commons Attribution 4.0 International License).
عدّل المؤلف النسخة الحالية عن النسخة الأصلية لتراعي التغييرات في الإصدارات الأحدث من Lean.
ويمكن الاطلاع على وصف مفصّل للتغييرات في [مستودع الشفرة المصدرية](https://github.com/leanprover/fp-lean/) للكتاب.

_حقوق النشر محفوظة © Microsoft Corporation 2023 و Lean FRO, LLC 2023–2026. الترجمة العربية: Claude — المراجعة والتدقيق: Zouhair El Hadiq._
هذه الترجمة العربية غير رسمية، وهي منشورة تحت الرخصة نفسها، وقد غُيِّر فيها النص الأصلي بترجمته. مستودع الترجمة: [fp-lean-ar](https://github.com/elhadiq/fp-lean-ar).
