module
public import VersoManual
import FPLean.Examples


open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "HelloName"

example_module Hello

#doc (Manual) "تشغيل برنامج" =>
%%%
tag := "running-a-program"
file := "running-a-program"
%%%

:::paragraph
أبسط طريقة {term "run"}[لتشغيل] {term "program"}[برنامج] Lean استعمال الخيار {lit}`--run` مع {term "executable"}[الملف التنفيذي] لـ Lean.
أنشئ {term "file"}[ملفًا] اسمه {lit}`Hello.lean` واكتب فيه المحتوى الآتي:

```module (module:=Hello)
def main : IO Unit := IO.println "Hello, world!"
```
:::

:::paragraph
ثم شغّل من {term "command line"}[سطر الأوامر]:

{command hello "simple-hello" "lean --run Hello.lean"}

يعرض البرنامج {commandOut hello}`lean --run Hello.lean` ثم ينتهي.
:::



# تشريح تحيّة
%%%
tag := "hello-world-parts"
file := "hello-world-parts"
%%%

حين يُستدعى Lean مع الخيار {lit}`--run`، فإنه يستدعي {term "definition"}[تعريف] {lit}`main` في البرنامج.
وفي البرامج التي لا تأخذ {term "command-line argument"}[وسائط من سطر الأوامر]، ينبغي أن يكون {term "type"}[نوع] {moduleName (module := Hello)}`main` هو {moduleTerm}`IO Unit`.
وهذا يعني أن {moduleName (module := Hello)}`main` ليس {term "function"}[دالة]، لأنه لا توجد أسهم ({lit}`→`) في نوعه.
فبدلًا من أن يكون دالةً لها {term "side effect"}[آثار جانبية]، يتألّف {moduleTerm}`main` من وصف {term "effect"}[لآثار] يجب تنفيذها.

وكما نوقش في {ref "polymorphism"}[الفصل السابق]، فإن {moduleTerm}`Unit` أبسط {term "inductive type"}[نوع استقرائي].
فله {term "constructor"}[مُنشئ] واحد يُسمّى {moduleTerm}`unit` لا يأخذ أي {term "argument"}[وسائط].
وللغات المنتمية إلى تقليد C مفهوم دالة {CSharp}`void` لا تُرجع أي {term "value"}[قيمة] على الإطلاق.
أما في Lean، فكل الدوال تأخذ وسيطًا وتُرجع قيمة، ويمكن الإشارة إلى غياب الوسائط أو قيم الإرجاع ذات الشأن باستعمال النوع {moduleTerm}`Unit` بدلًا من ذلك.
فإذا كان {moduleTerm}`Bool` يمثّل بِتًّا واحدًا من المعلومات، فإن {moduleTerm}`Unit` يمثّل صفر بِت من المعلومات.

و{moduleTerm}`IO α` هو نوع برنامج، إذا {term "execution"}[نُفِّذ]، إما أن {term "throw"}[يرمي] {term "exception"}[استثناءً] وإما أن يُرجع قيمة من النوع {moduleTerm}`α`.
وفي أثناء التنفيذ، قد تكون لهذا البرنامج {term "side effect"}[آثار جانبية].
وتُسمّى هذه البرامج _{term "IO action"}[إجراءات]_ {moduleTerm}`IO` (actions).
ويميّز Lean بين _{term "evaluation"}[تقييم]_ {term "expression"}[التعابير]، الذي يلتزم بدقة بالنموذج الرياضي {term "substitution"}[لتعويض] القيم مكان {term "variable"}[المتغيّرات] و{term "reduction"}[اختزال] {term "subexpression"}[التعابير الجزئية] دون آثار جانبية، و_{term "execution"}[تنفيذ]_ إجراءات {anchorTerm sig}`IO`، الذي يعتمد على نظام خارجي للتفاعل مع العالم.
و{moduleTerm}`IO.println` دالة من {term "string"}[السلاسل النصية] إلى إجراءات {moduleTerm}`IO`، إذا نُفِّذت تكتب السلسلة النصية المعطاة إلى {term "standard output"}[الخرج القياسي].
ولأن هذا الإجراء لا يقرأ أي معلومات ذات شأن من {term "environment"}[البيئة] في أثناء إخراج السلسلة النصية، فإن نوع {moduleTerm}`IO.println` هو {moduleTerm}`String → IO Unit`.
ولو كان يُرجع شيئًا ذا شأن، لدلّ على ذلك أن يكون لإجراء {moduleTerm}`IO` نوع غير {moduleTerm}`Unit`.



# {term "functional programming"}[البرمجة الدالية] مقابل {term "effect"}[الآثار]
%%%
tag := "fp-effects"
file := "fp-effects"
%%%

يقوم نموذج الحساب في Lean على {term "evaluation"}[تقييم] التعابير الرياضية، حيث تُعطى {term "variable"}[المتغيّرات] قيمة واحدة بالضبط لا تتغيّر مع الزمن.
فنتيجة تقييم تعبير ما لا تتغيّر، وتقييم التعبير نفسه مرة أخرى يعطي دائمًا النتيجة نفسها.

لكن من ناحية أخرى، يجب على البرامج المفيدة أن تتفاعل مع العالم.
فالبرنامج الذي لا يقوم بأي {term "input"}[إدخال] ولا {term "output"}[إخراج] لا يستطيع أن يطلب بيانات من المستخدم، ولا أن ينشئ {term "file"}[ملفات] على القرص، ولا أن يفتح اتصالات شبكية.
وLean مكتوب بنفسه، و{term "compiler"}[مترجم] Lean يقرأ الملفات وينشئها ويتفاعل مع {term "text editor"}[محرِّرات النصوص] بلا شك.
فكيف للغة يعطي فيها التعبير نفسه دائمًا النتيجة نفسها أن تدعم برامج تقرأ ملفات من القرص، مع أن محتويات هذه الملفات قد تتغيّر مع الزمن؟

يمكن حلّ هذا التناقض الظاهري بالتفكير في {term "side effect"}[الآثار الجانبية] بطريقة مختلفة قليلًا.
تخيّل مقهى يبيع القهوة والشطائر.
لهذا المقهى موظفان: طاهٍ ينفّذ الطلبات، وعامل عند المنضدة يتعامل مع الزبائن ويسجّل قسائم الطلبات.
الطاهي شخص متجهّم، يفضّل حقًا ألّا يكون له أي اتصال بالعالم الخارجي، لكنه بارع جدًا في تقديم الطعام والمشروبات التي يشتهر بها المقهى بإتقان ثابت.
غير أنه، ليفعل ذلك، يحتاج إلى الهدوء والسكينة، ولا يمكن إزعاجه بالحديث.
وعامل المنضدة ودود، لكنه عديم الكفاءة تمامًا في المطبخ.
يتعامل الزبائن مع عامل المنضدة، الذي يوكل كل الطهي الفعلي إلى الطاهي.
وإذا كان لدى الطاهي سؤال لزبون، كاستيضاح حساسية ما، فإنه يرسل ورقة صغيرة إلى عامل المنضدة، الذي يتحدّث مع الزبون ويعيد إلى الطاهي ورقة فيها الجواب.

في هذا التشبيه، الطاهي هو لغة Lean.
فحين يُعطى طلبًا، يقدّم ما طُلب بأمانة وإتقان ثابت.
وعامل المنضدة هو {term "run-time system"}[نظام وقت التنفيذ] المحيط، الذي يتفاعل مع العالم ويستطيع قبول المدفوعات وتقديم الطعام والتحدّث مع الزبائن.
وبالعمل معًا، يؤدّي الموظفان كل وظائف المطعم، لكن مسؤولياتهما مقسّمة، فيؤدّي كلٌّ منهما المهام التي يُجيدها أكثر.
وكما يتيح إبعاد الزبائن للطاهي أن يركّز على صنع قهوة وشطائر ممتازة حقًا، فإن خلوّ Lean من {term "side effect"}[الآثار الجانبية] يتيح استعمال البرامج جزءًا من {term "formal proof"}[البراهين الصورية] الرياضية.
ويساعد ذلك أيضًا المبرمجين على فهم أجزاء البرنامج كلٍّ بمعزل عن الآخر، لأنه لا توجد تغييرات خفية في {term "state"}[الحالة] تُحدث اقترانًا دقيقًا بين المكوّنات.
وأوراق الطاهي تمثّل {term "IO action"}[إجراءات] {moduleTerm}`IO` التي تُنتَج بتقييم تعابير Lean، وردود عامل المنضدة هي القيم المعادة من {term "effect"}[الآثار].

ونموذج الآثار الجانبية هذا يشبه كثيرًا طريقة عمل مجموع لغة Lean ومترجمها و{term "run-time system"}[نظام وقت التنفيذ] (RTS) الخاص بها.
فالعناصر {term "primitive"}[الأصلية] في نظام وقت التنفيذ، المكتوبة بلغة C، تنفّذ كل الآثار الأساسية.
وعند تشغيل برنامج، يستدعي RTS الإجراء {moduleTerm}`main`، الذي يُرجع إلى RTS إجراءات {moduleTerm}`IO` جديدة لتنفيذها.
فينفّذ RTS هذه الإجراءات، ويوكل إلى شفرة Lean التي كتبها المستخدم القيام بالحسابات.
ومن المنظور الداخلي لـ Lean، البرامج خالية من الآثار الجانبية، وإجراءات {moduleTerm}`IO` مجرّد أوصاف لمهام يجب القيام بها.
ومن المنظور الخارجي لمستخدم البرنامج، توجد طبقة من الآثار الجانبية تُنشئ {term "interface"}[واجهة] إلى المنطق الجوهري للبرنامج.


# {term "functional programming"}[البرمجة الدالية] في العالم الحقيقي
%%%
tag := "fp-world-passing"
file := "fp-world-passing"
%%%


والطريقة المفيدة الأخرى للتفكير في {term "side effect"}[الآثار الجانبية] في Lean هي اعتبار {term "IO action"}[إجراءات] {moduleTerm}`IO` دوالًّا تأخذ العالم كله {term "argument"}[وسيطًا] وتُرجع قيمة مقرونة بعالم جديد.
وفي هذه الحالة، تكون قراءة سطر نصّ من {term "standard input"}[الدخل القياسي] _هي_ {term "pure function"}[دالة نقية]، لأن عالمًا مختلفًا يُعطى وسيطًا في كل مرة.
وكتابة سطر نصّ إلى {term "standard output"}[الخرج القياسي] دالة نقية، لأن العالم الذي تُرجعه الدالة مختلف عن العالم الذي بدأت به.
وعلى البرامج أن تحرص ألّا تعيد استعمال العالم أبدًا، ولا أن تُخفق في إرجاع عالم جديد، فهذا سيعادل في النهاية السفر عبر الزمن أو نهاية العالم.
ويمكن لحدود {term "abstraction"}[تجريد] مدروسة بعناية أن تجعل هذا الأسلوب في البرمجة آمنًا.
فإذا كان كل إجراء {moduleTerm}`IO` {term "primitive"}[أصلي] يقبل عالمًا واحدًا ويُرجع عالمًا جديدًا، ولا يمكن دمج هذه الإجراءات إلا بأدوات تحافظ على هذا {term "invariant"}[الثابت]، فلا يمكن أن تقع المشكلة.

لا يمكن تنفيذ هذا النموذج.
فلا يمكن في النهاية تحويل الكون كله إلى قيمة في Lean ووضعها في {term "memory"}[الذاكرة].
لكن من الممكن تنفيذ صيغة معدَّلة من هذا النموذج {term "token"}[برمز] مجرّد يمثّل العالم.
فحين يبدأ البرنامج، يُعطى رمز العالم.
ثم يُمرَّر هذا الرمز إلى إجراءات IO الأصلية، وتُمرَّر الرموز التي تُرجعها بالمثل إلى الخطوة التالية.
وفي نهاية البرنامج، يُعاد الرمز إلى {term "operating system"}[نظام التشغيل].

ونموذج الآثار الجانبية هذا وصف جيد لكيفية تمثيل {term "IO action"}[إجراءات] {moduleTerm}`IO`، بوصفها أوصافًا لمهام ينفّذها RTS، داخليًا في Lean.
فالدوال الفعلية التي تحوّل العالم الحقيقي تقع خلف حاجز من {term "abstraction"}[التجريد].
لكن البرامج الحقيقية تتألّف عادةً من سلسلة من الآثار، لا من أثر واحد فقط.
ولتمكين البرامج من استعمال آثار متعدّدة، توجد لغة فرعية في Lean تُسمّى {term "do notation"}[ترميز] {kw}`do`، تتيح تركيب إجراءات {moduleTerm}`IO` الأصلية هذه بأمان في برنامج أكبر ومفيد.

# دمج إجراءات {anchorName all}`IO`
%%%
tag := "combining-io-actions"
file := "combining-io-actions"
%%%

تقبل معظم البرامج المفيدة {term "input"}[مُدخَلات] إضافةً إلى إنتاج {term "output"}[مُخرَجات].
بل قد تتّخذ قرارات بناءً على المُدخَلات، مستعملةً بيانات المُدخَل جزءًا من حساب.
البرنامج الآتي، المسمّى {lit}`HelloName.lean`، يسأل المستخدم عن اسمه ثم يحيّيه:

```module (anchor:=all)
def main : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout

  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace

  stdout.putStrLn s!"Hello, {name}!"
```

في هذا البرنامج، يتألّف الإجراء {anchorName all}`main` من {term "do block"}[كتلة] {kw}`do`.
وتحتوي هذه الكتلة على سلسلة من _{term "statement (programming)"}[التعليمات]_ (statements)، التي قد تكون {term "local variable"}[متغيّرات محلية] (تُدخَل باستعمال {kw}`let`) أو إجراءات يجب تنفيذها.
وكما يمكن اعتبار SQL لغة خاصة الغرض للتفاعل مع {term "database"}[قواعد البيانات]، يمكن اعتبار صياغة {kw}`do` لغة فرعية خاصة الغرض داخل Lean مكرَّسة لنمذجة البرامج {term "imperative"}[الأمرية].
وتُنفَّذ إجراءات {anchorName all}`IO` المبنية بكتلة {kw}`do` بتنفيذ تعليماتها بالترتيب.

ويمكن تشغيل هذا البرنامج بالطريقة نفسها التي شُغِّل بها البرنامج السابق:

{commandLine}`lean --run HelloName.lean`

فإذا أجاب المستخدم بـ {lit}`David`، تبدو جلسة التفاعل مع البرنامج هكذا:

```interaction helloName "hello-name" -showCommand
{ command := "lean", args := #["--run", "HelloName.lean"],
  script := #[
    .expect "How would you like to be addressed?",
    .send "David",
    .expect "Hello, David!",
    .exitCode 0] }
---
< How would you like to be addressed?
> David
< Hello, David!
```

وسطر {term "type signature"}[بصمة النوع] مثل سطر {lit}`Hello.lean` تمامًا:
```module (anchor:=sig)
def main : IO Unit := do
```
والفرق الوحيد أنه ينتهي {term "keyword"}[بالكلمة المفتاحية] {moduleTerm}`do`، التي تبدأ سلسلة من {term "command"}[الأوامر].
وكل سطر {term "indentation"}[مُزاح] يلي الكلمة المفتاحية {kw}`do` جزء من سلسلة الأوامر نفسها.

والسطران الأولان، وهما:
```module (anchor:=setup)
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
```

يحصلان على {term "file handle"}[المقبضين] {moduleTerm (anchor := setup)}`stdin` و {moduleTerm (anchor := setup)}`stdout` بتنفيذ إجراءَي {term "library"}[المكتبة] {moduleTerm (anchor := setup)}`IO.getStdin` و {moduleTerm (anchor := setup)}`IO.getStdout` على الترتيب.
وفي كتلة {moduleTerm}`do`، لـ {moduleTerm}`let` معنى مختلف قليلًا عن معناها في تعبير عادي.
فعادةً، لا يمكن استعمال {term "local definition"}[التعريف المحلي] في {moduleTerm}`let` إلا في {term "expression"}[تعبير] واحد، يلي التعريف المحلي مباشرةً.
أما في كتلة {moduleTerm}`do`، فإن {term "binding"}[الربوط] المحلية التي تُدخلها {moduleTerm}`let` متاحة في كل التعليمات في بقية كتلة {moduleTerm}`do`، لا في التعليمة التالية فقط.
وإضافةً إلى ذلك، تربط {moduleTerm}`let` عادةً الاسم الذي يجري تعريفه بتعريفه باستعمال {lit}`:=`، بينما تستعمل بعض ربوط {moduleTerm}`let` في {moduleTerm}`do` سهمًا متّجهًا إلى اليسار ({lit}`←` أو {lit}`<-`) بدلًا من ذلك.
واستعمال السهم يعني أن قيمة التعبير إجراء {moduleTerm}`IO` يجب تنفيذه، مع حفظ نتيجة الإجراء في {term "local variable"}[المتغيّر المحلي].
بعبارة أخرى، إذا كان نوع التعبير على يمين السهم {moduleTerm}`IO α`، فإن نوع المتغيّر هو {moduleTerm}`α` في بقية كتلة {moduleTerm}`do`.
و {moduleTerm (anchor := setup)}`IO.getStdin` و {moduleTerm (anchor := setup)}`IO.getStdout` إجراءات {moduleTerm (anchor := sig)}`IO` لكي يمكن {term "override"}[تجاوز] {moduleTerm (anchor := setup)}`stdin` و {moduleTerm (anchor := setup)}`stdout` محليًا في برنامج، وهو أمر قد يكون مريحًا.
ولو كانا {term "global variable"}[متغيّرين عامّين] كما في C، لما كانت ثمة طريقة ذات معنى لتجاوزهما، لكن إجراءات {moduleName}`IO` يمكن أن تُرجع قيمًا مختلفة في كل مرة تُنفَّذ.

والجزء التالي من كتلة {moduleTerm}`do` مسؤول عن سؤال المستخدم عن اسمه:

```module (anchor:=question)
  stdout.putStrLn "How would you like to be addressed?"
  let input ← stdin.getLine
  let name := input.dropEndWhile Char.isWhitespace
```

يكتب السطر الأول السؤال إلى {moduleTerm (anchor := setup)}`stdout`، ويطلب السطر الثاني {term "input"}[مُدخَلًا] من {moduleTerm (anchor := setup)}`stdin`، ويحذف السطر الثالث محرف السطر الجديد في آخر سطر المُدخَل (وأي {term "whitespace"}[فواصل] أخرى في آخره).
ويستعمل تعريف {moduleTerm (anchor := question)}`name` الرمز {lit}`:=`، لا {lit}`←`، لأن {moduleTerm}`String.dropEndWhile` دالة عادية على السلاسل النصية، لا إجراء {moduleTerm (anchor := sig)}`IO`.

وأخيرًا، السطر الأخير في البرنامج هو:
```module (anchor:=answer)
  stdout.putStrLn s!"Hello, {name}!"
```

وهو يستعمل {ref "string-interpolation"}[استيفاء السلاسل النصية] لإدراج الاسم المعطى في سلسلة نصية للتحيّة، ويكتب النتيجة إلى {moduleTerm (anchor := setup)}`stdout`.
