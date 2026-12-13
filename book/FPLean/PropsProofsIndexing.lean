module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso Code External

open FPLean

set_option verso.exampleProject "../examples"

set_option verso.exampleModule "Examples.Props"

set_option pp.rawOnError true

#doc (Manual) "فاصل: {term \"proposition\"}[القضايا] و{term \"proof\"}[البراهين] و{term \"indexing\"}[الفهرسة]" =>
%%%
tag := "props-proofs-indexing"
file := "props-proofs-indexing"
number := false
htmlSplit := .never
%%%

كغيرها من لغات كثيرة، تستعمل Lean {term "square brackets"}[الأقواس المربّعة] {term "indexing"}[للفهرسة] في {term "array"}[المصفوفات] و{term "list"}[القوائم].
فمثلًا، إذا عُرِّفت {moduleTerm}`woodlandCritters` هكذا:

```anchor woodlandCritters
def woodlandCritters : List String :=
  ["hedgehog", "deer", "snail"]
```

فيمكن استخراج مكوّناتها كلٍّ على حدة:

```anchor animals
def hedgehog := woodlandCritters[0]
def deer := woodlandCritters[1]
def snail := woodlandCritters[2]
```

غير أن محاولة استخراج {term "element"}[العنصر] الرابع تؤدّي إلى {term "error"}[خطأ] في {term "compile time"}[وقت الترجمة]، لا إلى {term "error"}[خطأ] في {term "runtime"}[وقت التنفيذ]:

```anchor outOfBounds
def oops := woodlandCritters[3]
```

```anchorError outOfBounds
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
⊢ 3 < woodlandCritters.length
```

تقول {term "error message"}[رسالة الخطأ] هذه إن Lean حاول أن {term "proof"}[يبرهن] رياضيًا وتلقائيًا أن {moduleTerm}`3 < woodlandCritters.length` (أي {moduleTerm}`3 < List.length woodlandCritters`)، وهو ما يعني أن {term "lookup"}[البحث] آمن، لكنه لم يستطع ذلك.
{term "error"}[وأخطاء] {term "out of bounds"}[الخروج عن الحدود] صنف شائع من {term "bug"}[الأخطاء البرمجية]، ويستعمل Lean طبيعته المزدوجة {term "programming language"}[لغةَ برمجة] و{term "theorem prover"}[مُثبِتًا للمبرهنات] ليستبعد منها أكبر قدر ممكن.

وفهم كيفية عمل ذلك يتطلّب فهم ثلاث أفكار أساسية: {term "proposition"}[القضايا]، و{term "proof"}[البراهين]، و{term "tactic"}[التكتيكات].

# {term "proposition"}[القضايا] و{term "proof"}[البراهين]
%%%
tag := "propositions-and-proofs"
file := "propositions-and-proofs"
%%%

_{term "proposition"}[القضية]_ (proposition) عبارة يمكن أن تكون صحيحة أو خاطئة.
وكل الجمل الآتية {term "proposition"}[قضايا]:

 * $`1 + 1 = 2`
 * {term "addition"}[الجمع] {term "commutativity"}[تبديلي].
 * توجد {term "prime number"}[أعداد أولية] لا نهاية لها.
 * $`1 + 1 = 15`
 * باريس عاصمة فرنسا.
 * بوينس آيرس عاصمة كوريا الجنوبية.
 * كل الطيور تستطيع الطيران.

في المقابل، العبارات التي لا معنى لها ليست {term "proposition"}[قضايا].
فمع أنها سليمة نحويًا، ليست أيٌّ من العبارات الآتية {term "proposition"}[قضية]:

 * 1 + أخضر = مثلّجات
 * كل العواصم {term "prime number"}[أعداد أولية].
 * غورغ واحد على الأقل هو فليب.

{term "proposition"}[والقضايا] نوعان: قضايا رياضية بحتة، لا تعتمد إلا على {term "definition"}[تعريفاتنا] للمفاهيم، وقضايا هي حقائق عن العالم.
{term "theorem prover"}[ومُثبِتات المبرهنات] مثل Lean معنيّة بالصنف الأول، وليس لديها ما تقوله عن قدرة البطاريق على الطيران أو عن الوضع القانوني للمدن.

_{term "proof"}[البرهان]_ (proof) حجّة مقنعة على أن {term "proposition"}[قضية] ما صحيحة.
وفي {term "proposition"}[القضايا] الرياضية، تستعين هذه الحجج {term "definition"}[بتعريفات] المفاهيم المعنيّة وبقواعد الاستدلال المنطقي.
ومعظم {term "proof"}[البراهين] تُكتب ليفهمها الناس، فتُغفل كثيرًا من التفاصيل المملّة.
{term "theorem prover"}[ومُثبِتات المبرهنات] بمساعدة الحاسوب مثل Lean مصمَّمة لتتيح لعلماء الرياضيات كتابة {term "proof"}[البراهين] مع إغفال كثير من التفاصيل، وعلى البرمجية أن تملأ الخطوات الصريحة الناقصة.
ويمكن التحقّق من هذه الخطوات آليًا.
وهذا يقلّل احتمال السهو أو الخطأ.

في Lean، يصف {term "type"}[نوع] {term "program"}[البرنامج] الطرق التي يمكن التفاعل بها معه.
فمثلًا، {term "program"}[البرنامج] ذو {term "type"}[النوع] {moduleTerm}`Nat → List String` {term "function"}[دالة] تأخذ {term "argument"}[وسيطًا] من {term "type"}[النوع] {moduleTerm}`Nat` وتُنتج {term "list"}[قائمة] من {term "string"}[السلاسل النصية].
بعبارة أخرى، يحدّد كل {term "type"}[نوع] ما يُعَدّ {term "program"}[برنامجًا] من ذلك {term "type"}[النوع].

وفي Lean، {term "proposition"}[القضايا] هي في الحقيقة {term "type"}[أنواع].
فهي تحدّد ما يُعَدّ {term "evidence"}[دليلًا] على صحة العبارة.
وتُبرهَن {term "proposition"}[القضية] بتقديم هذا {term "evidence"}[الدليل]، الذي يتحقّق منه Lean.
أما إذا كانت {term "proposition"}[القضية] خاطئة، فسيستحيل بناء هذا {term "evidence"}[الدليل].

فمثلًا، يمكن كتابة {term "proposition"}[القضية] $`1 + 1 = 2` في Lean مباشرةً.
{term "evidence"}[والدليل] على هذه {term "proposition"}[القضية] هو {term "constructor"}[المُنشئ] {moduleTerm}`rfl`، وهو اختصار _{term "reflexivity"}[الانعكاسية]_ (reflexivity).
في الرياضيات، تكون {term "relation"}[العلاقة] _{term "reflexivity"}[انعكاسية]_ إذا كان كل {term "element"}[عنصر] مرتبطًا بنفسه؛ وهذا شرط أساسي ليكون لمفهوم {term "equality"}[المساواة] معنى معقول.
ولأن {moduleTerm}`1 + 1` يُحسب إلى {moduleTerm}`2`، فهما في الحقيقة الشيء نفسه:

```anchor onePlusOneIsTwo
def onePlusOneIsTwo : 1 + 1 = 2 := rfl
```

في المقابل، لا {term "proof"}[يبرهن] {moduleTerm}`rfl` {term "proposition"}[القضية] الخاطئة $`1 + 1 = 15`:

```anchor onePlusOneIsFifteen
def onePlusOneIsFifteen : 1 + 1 = 15 := rfl
```

```anchorError onePlusOneIsFifteen
Type mismatch
  rfl
has type
  ?m.16 = ?m.16
but is expected to have type
  1 + 1 = 15
```

تشير {term "error message"}[رسالة الخطأ] هذه إلى أن {moduleTerm}`rfl` يستطيع أن {term "proof"}[يبرهن] تساوي {term "expression"}[تعبيرين] حين يكون طرفا عبارة {term "equality"}[المساواة] العددَ نفسه أصلًا.
ولأن {moduleTerm}`1 + 1` يُقيَّم مباشرةً إلى {moduleTerm}`2`، فإنهما يُعَدّان الشيء نفسه، وهذا ما يتيح قبول {moduleTerm}`onePlusOneIsTwo`.
وكما يصف {moduleTerm}`Type` {term "type"}[أنواعًا] مثل {moduleTerm}`Nat` و {moduleTerm}`String` و {moduleTerm}`List (Nat × String × (Int → Float))` تمثّل {term "data structure"}[بنى بيانات] و{term "function"}[دوال]، يصف {moduleTerm}`Prop` {term "proposition"}[القضايا].

وحين تُبرهَن {term "proposition"}[قضية]، تُسمّى _{term "theorem"}[مبرهنة]_ (theorem).
وجرى العرف في Lean على {term "declaration"}[التصريح] {term "theorem"}[بالمبرهنات] باستعمال {term "keyword"}[الكلمة المفتاحية] {kw}`theorem` بدلًا من {kw}`def`.
وهذا يساعد القرّاء على تمييز {term "declaration"}[التصريحات] المقصود قراءتها {term "proof"}[براهينَ] رياضية من تلك التي هي {term "definition"}[تعريفات].
وعمومًا، المهم في {term "proof"}[البرهان] أن يوجد {term "evidence"}[دليل] على صحة {term "proposition"}[القضية]، وليس مهمًا على وجه الخصوص _أيّ_ {term "evidence"}[دليل] قُدِّم.
أما في {term "definition"}[التعريفات]، فمن المهم جدًا أيّ {term "value"}[قيمة] بعينها تُختار؛ فتعريفٌ {term "addition"}[للجمع] يُرجع {anchorTerm SomeNats}`0` دائمًا خاطئ بوضوح.
ولأن تفاصيل {term "proof"}[البرهان] لا تهمّ {term "proof"}[البراهين] اللاحقة، فإن استعمال {term "keyword"}[الكلمة المفتاحية] {kw}`theorem` يتيح قدرًا أكبر من {term "parallelism"}[التوازي] في {term "compiler"}[مترجم] Lean.

ويمكن إعادة كتابة المثال السابق هكذا:

```anchor onePlusOneIsTwoProp
def OnePlusOneIsTwo : Prop := 1 + 1 = 2

theorem onePlusOneIsTwo : OnePlusOneIsTwo := rfl
```


# {term "tactic"}[التكتيكات]
%%%
tag := "tactics"
file := "tactics"
%%%

تُكتب {term "proof"}[البراهين] عادةً باستعمال _{term "tactic"}[التكتيكات]_ (tactics)، لا بتقديم {term "evidence"}[الدليل] مباشرةً.
{term "tactic"}[والتكتيكات] {term "program"}[برامج] صغيرة تبني {term "evidence"}[دليلًا] على {term "proposition"}[قضية].
وتعمل هذه {term "program"}[البرامج] في _{term "proof state"}[حالة برهان]_ تتتبّع العبارة المطلوب {term "proof"}[برهانها] (وتُسمّى _{term "goal"}[الهدف]_) مع {term "hypothesis"}[الفرضيات] المتاحة {term "proof"}[لبرهانها].
وتنفيذ {term "tactic"}[تكتيك] على {term "goal"}[هدف] يؤدّي إلى {term "proof state"}[حالة برهان] جديدة تحتوي على {term "goal"}[أهداف] جديدة.
ويكتمل {term "proof"}[البرهان] حين تُبرهَن كل {term "goal"}[الأهداف].

لكتابة {term "proof"}[برهان] {term "tactic"}[بالتكتيكات]، ابدأ {term "definition"}[التعريف] بـ {kw}`by`.
فكتابة {kw}`by` تضع Lean في {term "tactic mode"}[نمط التكتيكات] حتى نهاية الكتلة {term "indentation"}[المُزاحة] التالية.
وفي {term "tactic mode"}[نمط التكتيكات]، يقدّم Lean {term "feedback"}[تغذية راجعة] مستمرة عن {term "proof state"}[حالة البرهان] الحالية.
وإذا كُتبت {anchorTerm onePlusOneIsTwoTactics}`onePlusOneIsTwo` {term "tactic"}[بالتكتيكات]، فإنها تبقى قصيرة جدًا:

```anchor onePlusOneIsTwoTactics
theorem onePlusOneIsTwo : 1 + 1 = 2 := by
  decide
```

{term "tactic"}[فالتكتيك] {tactic}`decide` يستدعي _{term "decision procedure"}[إجراء بتّ]_ (decision procedure)، وهو {term "program"}[برنامج] يستطيع التحقّق من صحة عبارة أو خطئها، ويُرجع {term "proof"}[برهانًا] مناسبًا في الحالتين.
ويُستعمل أساسًا عند العمل مع {term "value"}[قيم] محدّدة مثل {anchorTerm SomeNats}`1` و {anchorTerm SomeNats}`2`.
{term "tactic"}[والتكتيكان] المهمّان الآخران في هذا الكتاب هما {tactic}`simp`، اختصار «{term "simplification"}[بسّط]» (simplify)، و {tactic}`grind`، وهما يستطيعان {term "proof"}[برهنة] كثير من {term "theorem"}[المبرهنات] تلقائيًا.

{term "tactic"}[والتكتيكات] مفيدة لأسباب عدّة:
 1. كثير من {term "proof"}[البراهين] معقّد وممل حين يُكتب بأدقّ تفاصيله، ويمكن {term "tactic"}[للتكتيكات] أتمتة هذه الأجزاء غير الممتعة.
 2. {term "proof"}[والبراهين] المكتوبة {term "tactic"}[بالتكتيكات] أسهل صيانةً مع مرور الوقت، لأن {term "automation"}[الأتمتة] المرنة تستطيع استيعاب التغييرات الصغيرة في {term "definition"}[التعريفات].
 3. ولأن {term "tactic"}[تكتيكًا] واحدًا يستطيع {term "proof"}[برهنة] {term "theorem"}[مبرهنات] كثيرة مختلفة، يستطيع Lean استعمال {term "tactic"}[التكتيكات] خلف الكواليس ليعفي المستخدمين من كتابة {term "proof"}[البراهين] يدويًا. فمثلًا، {term "lookup"}[البحث] في {term "array"}[مصفوفة] يتطلّب {term "proof"}[برهانًا] على أن {term "index"}[الفهرس] ضمن الحدود، ويستطيع {term "tactic"}[تكتيك] عادةً بناء هذا {term "proof"}[البرهان] دون أن يقلق المستخدم بشأنه.

فخلف الكواليس، يستعمل {term "notation"}[ترميز] {term "indexing"}[الفهرسة] {term "tactic"}[تكتيكًا] {term "proof"}[ليبرهن] أن عملية {term "lookup"}[البحث] التي يجريها المستخدم آمنة.
ويأخذ هذا {term "tactic"}[التكتيك] في الحسبان حقائق كثيرة عن {term "arithmetic"}[الحساب]، ويجمعها مع أي حقائق معروفة محليًا محاولًا أن {term "proof"}[يبرهن] أن {term "index"}[الفهرس] ضمن الحدود.

{term "tactic"}[والتكتيك] {tactic}`simp` حصان العمل في {term "proof"}[براهين] Lean.
فهو يعيد كتابة {term "goal"}[الهدف] في أبسط صورة ممكنة.
وفي حالات كثيرة، {term "rewriting"}[فإعادة الكتابة] هذه تبسّط العبارة إلى حدّ يمكن معه {term "proof"}[برهانها] تلقائيًا.
وخلف الكواليس، يُبنى {term "formal proof"}[برهان صوري] مفصّل، لكن استعمال {tactic}`simp` يخفي هذا التعقيد.

وكما {tactic}`decide`، يُستعمل {term "tactic"}[التكتيك] {tactic}`grind` لإتمام {term "proof"}[البراهين].
وهو يستعمل مجموعة من التقنيات المأخوذة من {term "SMT solver"}[حالّات SMT] تستطيع {term "proof"}[برهنة] طيف واسع من {term "theorem"}[المبرهنات].
وعلى خلاف {tactic}`simp`، لا يستطيع {tactic}`grind` أبدًا أن يتقدّم نحو {term "proof"}[برهان] دون أن يُتمّه كله؛ فإما أن ينجح تمامًا وإما أن يفشل.
{term "tactic"}[والتكتيك] {tactic}`grind` قوي جدًا، وقابل للتخصيص {term "extensible"}[وللتوسيع]؛ وبسبب هذه القوة والمرونة، فإن ما يُخرجه حين يفشل في {term "proof"}[برهنة] {term "theorem"}[مبرهنة] يحتوي على معلومات كثيرة تساعد مستخدمي Lean المتمرّسين على {term "diagnostics"}[تشخيص] سبب الفشل.
وقد يكون هذا مربكًا في البداية، ولذلك لا يستعمل هذا الفصل إلا {tactic}`decide` و {tactic}`simp`.

# {term "logical connective"}[الروابط]
%%%
tag := "connectives"
file := "connectives"
%%%

تُسمّى اللبنات الأساسية في {term "logic"}[المنطق]، مثل «و» و«أو» و«صحيح» و«خطأ» و«ليس»، {deftech}_الروابط المنطقية_.
ويحدّد كل {term "logical connective"}[رابط] ما يُعَدّ {term "evidence"}[دليلًا] على صحته.
فمثلًا، {term "proof"}[لبرهنة] عبارة «_A_ و _B_»، يجب {term "proof"}[برهنة] _A_ و _B_ كليهما.
وهذا يعني أن {term "evidence"}[الدليل] على «_A_ و _B_» {term "pair"}[زوج] يحتوي على {term "evidence"}[دليل] على _A_ و{term "evidence"}[دليل] على _B_ معًا.
وبالمثل، يتكوّن {term "evidence"}[الدليل] على «_A_ أو _B_» من {term "evidence"}[دليل] على _A_ أو {term "evidence"}[دليل] على _B_.

وعلى وجه الخصوص، تُعرَّف معظم هذه {term "logical connective"}[الروابط] كما تُعرَّف {term "datatype"}[أنواع البيانات]، ولها {term "constructor"}[مُنشئات].
فإذا كانت {anchorTerm AndProp}`A` و {anchorTerm AndProp}`B` {term "proposition"}[قضيتين]، فإن «{anchorTerm AndProp}`A` و {anchorTerm AndProp}`B`» (وتُكتب {anchorTerm AndProp}`A ∧ B`) {term "proposition"}[قضية].
ويتكوّن {term "evidence"}[الدليل] على {anchorTerm AndProp}`A ∧ B` من {term "constructor"}[المُنشئ] {anchorTerm AndIntro}`And.intro`، الذي {term "type"}[نوعه] {anchorTerm AndIntro}`A → B → A ∧ B`.
وباستبدال {term "proposition"}[قضايا] محدّدة بـ {anchorTerm AndIntro}`A` و {anchorTerm AndIntro}`B`، يمكن {term "proof"}[برهنة] {anchorTerm AndIntroEx}`1 + 1 = 2 ∧ "Str".append "ing" = "String"` بـ {anchorTerm AndIntroEx}`And.intro rfl rfl`.
وبالطبع، {tactic}`decide` قوي بما يكفي ليجد هذا {term "proof"}[البرهان] أيضًا:

```anchor AndIntroExTac
theorem addAndAppend : 1 + 1 = 2 ∧ "Str".append "ing" = "String" := by
  decide
```


وبالمثل، لـ «{anchorTerm OrProp}`A` أو {anchorTerm OrProp}`B`» (وتُكتب {anchorTerm OrProp}`A ∨ B`) {term "constructor"}[مُنشئان]، لأن {term "proof"}[برهان] «{anchorTerm OrProp}`A` أو {anchorTerm OrProp}`B`» لا يتطلّب إلا صحة إحدى {term "proposition"}[القضيتين] المكوِّنتين.
وهما {term "constructor"}[مُنشئان]: {anchorTerm OrIntro1}`Or.inl` ذو {term "type"}[النوع] {anchorTerm OrIntro1}`A → A ∨ B`، و {anchorTerm OrIntro2}`Or.inr` ذو {term "type"}[النوع] {anchorTerm OrIntro2}`B → A ∨ B`.

ويُمثَّل {term "implication"}[الاستلزام] (إذا كانت {anchorTerm impliesDef}`A` فإن {anchorTerm impliesDef}`B`) باستعمال {term "function"}[الدوال].
وعلى وجه الخصوص، {term "function"}[فالدالة] التي تحوّل {term "evidence"}[دليلًا] على {anchorTerm impliesDef}`A` إلى {term "evidence"}[دليل] على {anchorTerm impliesDef}`B` هي نفسها {term "evidence"}[دليل] على أن {anchorTerm impliesDef}`A` تستلزم {anchorTerm impliesDef}`B`.
وهذا يختلف عن الوصف المعتاد {term "implication"}[للاستلزام]، الذي تكون فيه {anchorTerm impliesDef}`A → B` اختصارًا لـ {anchorTerm impliesDef}`¬A ∨ B`، لكن الصيغتين متكافئتان.

ولأن {term "evidence"}[الدليل] على «و» {term "constructor"}[مُنشئ]، يمكن استعماله مع {term "pattern matching"}[مطابقة الأنماط].
فمثلًا، {term "proof"}[برهان] أن {anchorTerm andImpliesOr}`A` و {anchorTerm andImpliesOr}`B` تستلزم {anchorTerm andImpliesOr}`A` أو {anchorTerm andImpliesOr}`B` هو {term "function"}[دالة] تستخرج {term "evidence"}[الدليل] على {anchorTerm andImpliesOr}`A` (أو على {anchorTerm andImpliesOr}`B`) من {term "evidence"}[الدليل] على {anchorTerm andImpliesOr}`A` و {anchorTerm andImpliesOr}`B`، ثم تستعمل هذا {term "evidence"}[الدليل] لإنتاج {term "evidence"}[دليل] على {anchorTerm andImpliesOr}`A` أو {anchorTerm andImpliesOr}`B`:

```anchor andImpliesOr
theorem andImpliesOr : A ∧ B → A ∨ B :=
  fun andEvidence =>
    match andEvidence with
    | And.intro a b => Or.inl a
```


:::table +header
*
  - الرابط
  - الصياغة في Lean
  - الدليل
*
 -  صحيح
 -  {anchorName connectiveTable}`True`
 -  {anchorTerm connectiveTable}`True.intro : True`

*
 -  خطأ
 -  {anchorName connectiveTable}`False`
 -  لا دليل

*
 -  {anchorName connectiveTable}`A` و {anchorName connectiveTable}`B`
 -  {anchorTerm connectiveTable}`A ∧ B`
 -  {anchorTerm connectiveTable}`And.intro : A → B → A ∧ B`

*
 -  {anchorName connectiveTable}`A` أو {anchorName connectiveTable}`B`
 -  {anchorTerm connectiveTable}`A ∨ B`
 -  إما {anchorTerm connectiveTable}`Or.inl : A → A ∨ B` وإما {anchorTerm connectiveTable}`Or.inr : B → A ∨ B`

*
 -  {anchorName connectiveTable}`A` تستلزم {anchorName connectiveTable}`B`
 -  {anchorTerm connectiveTable}`A → B`
 -  دالة تحوّل دليلًا على {anchorName connectiveTable}`A` إلى دليل على {anchorName connectiveTable}`B`

*
 -  ليس {anchorName connectiveTable}`A`
 -  {anchorTerm connectiveTable}`¬A`
 -  دالة من شأنها أن تحوّل دليلًا على {anchorName connectiveTable}`A` إلى دليل على {anchorName connectiveTable}`False`


:::

ويستطيع {term "tactic"}[التكتيك] {tactic}`decide` {term "proof"}[برهنة] {term "theorem"}[مبرهنات] تستعمل هذه {term "logical connective"}[الروابط].
فمثلًا:

```anchor connectivesD
theorem onePlusOneOrLessThan : 1 + 1 = 2 ∨ 3 < 5 := by decide
theorem notTwoEqualFive : ¬(1 + 1 = 5) := by decide
theorem trueIsTrue : True := by decide
theorem trueOrFalse : True ∨ False := by decide
theorem falseImpliesTrue : False → True := by decide
```


# الأدلّة وسائطَ
%%%
tag := "evidence-passing"
file := "evidence-passing"
%%%

في بعض الحالات، تتطلّب {term "indexing"}[الفهرسة] الآمنة في {term "list"}[قائمة] أن يكون للقائمة حجم أدنى ما، لكن {term "list"}[القائمة] نفسها {term "variable"}[متغيّر] لا {term "value"}[قيمة] محدّدة.
ولكي يكون هذا {term "lookup"}[البحث] آمنًا، يجب أن يوجد {term "evidence"}[دليل] ما على أن {term "list"}[القائمة] طويلة بما يكفي.
ومن أسهل طرق جعل {term "indexing"}[الفهرسة] آمنة أن تأخذ {term "function"}[الدالة] التي تجري {term "lookup"}[البحث] في {term "data structure"}[بنية البيانات] {term "evidence"}[الدليل] المطلوب على الأمان {term "argument"}[وسيطًا].
فمثلًا، {term "function"}[الدالة] التي تُرجع المُدخلة الثالثة في {term "list"}[قائمة] ليست آمنة عمومًا، لأن {term "list"}[القوائم] قد تحتوي على صفر أو واحدة أو اثنتين من المُدخلات:

```anchor thirdErr
def third (xs : List α) : α := xs[2]
```

```anchorError thirdErr
failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
α : Type ?u.5379
xs : List α
⊢ 2 < xs.length
```

غير أنه يمكن إلزام {term "caller"}[المستدعي] بإثبات أن {term "list"}[للقائمة] ثلاث مُدخلات على الأقل، وذلك بإضافة {term "argument"}[وسيط] يتكوّن من {term "evidence"}[دليل] على أن عملية {term "indexing"}[الفهرسة] آمنة:

```anchor third
def third (xs : List α) (ok : xs.length > 2) : α := xs[2]
```

في هذا المثال، ليس {anchorTerm third}`xs.length > 2` {term "program"}[برنامجًا] يتحقّق _مما إذا كان_ لـ {anchorTerm third}`xs` أكثر من مُدخلتين.
بل هو {term "proposition"}[قضية] قد تكون صحيحة أو خاطئة، ويجب أن يكون {term "argument"}[الوسيط] {anchorTerm third}`ok` {term "evidence"}[دليلًا] على صحتها.

وحين {term "call"}[تُستدعى] {term "function"}[الدالة] على {term "list"}[قائمة] محدّدة، يكون طولها معروفًا.
وفي هذه الحالات، يستطيع {anchorTerm thirdCritters}`by decide` بناء {term "evidence"}[الدليل] تلقائيًا:

```anchor thirdCritters
#eval third woodlandCritters (by decide)
```

```anchorInfo thirdCritters
"snail"
```


# {term "indexing"}[الفهرسة] دون دليل
%%%
tag := "indexing-without-evidence"
file := "indexing-without-evidence"
%%%

في الحالات التي لا يكون فيها عمليًا {term "proof"}[برهنة] أن عملية {term "indexing"}[الفهرسة] ضمن الحدود، توجد بدائل أخرى.
فإضافة علامة استفهام تُنتج {anchorName thirdOption}`Option`، تكون النتيجة فيه {anchorName OptionNames}`some` إذا كان {term "index"}[الفهرس] ضمن الحدود، و {anchorName OptionNames}`none` في غير ذلك.
فمثلًا:


```anchor thirdOption
def thirdOption (xs : List α) : Option α := xs[2]?
```

```anchor thirdOptionCritters
#eval thirdOption woodlandCritters
```

```anchorInfo thirdOptionCritters
some "snail"
```

```anchor thirdOptionTwo
#eval thirdOption ["only", "two"]
```

```anchorInfo thirdOptionTwo
none
```

:::paragraph
وتوجد أيضًا نسخة {term "crash"}[تُوقف] {term "program"}[البرنامج] قسرًا حين يكون {term "index"}[الفهرس] {term "out of bounds"}[خارج الحدود]، بدلًا من إرجاع {moduleTerm}`Option`:

```anchor crittersBang
#eval woodlandCritters[1]!
```

```anchorInfo crittersBang
"deer"
```
:::


# رسائل قد تصادفها
%%%
tag := "props-proofs-indexing-messages"
file := "props-proofs-indexing-messages"
%%%
إضافةً إلى {term "proof"}[برهنة] صحة عبارة ما، يستطيع {term "tactic"}[التكتيك] {anchorTerm thirdRabbitErr}`decide` أيضًا {term "proof"}[برهنة] خطئها.
فحين يُطلب منه {term "proof"}[برهنة] أن {term "list"}[لقائمة] ذات {term "element"}[عنصر] واحد أكثر من {term "element"}[عنصرين]، يُرجع {term "error"}[خطأً] يشير إلى أن العبارة خاطئة فعلًا:

```anchor thirdRabbitErr
#eval third ["rabbit"] (by decide)
```


```anchorError thirdRabbitErr
Tactic `decide` proved that the proposition
  ["rabbit"].length > 2
is false
```


لا يبسط {term "tactic"}[التكتيكان] {tactic}`simp` و {tactic}`decide` تلقائيًا {term "definition"}[التعريفات] المكتوبة بـ {kw}`def`.
فمحاولة {term "proof"}[برهنة] {anchorTerm onePlusOneIsStillTwo}`OnePlusOneIsTwo` باستعمال {anchorTerm onePlusOneIsStillTwo}`simp` تفشل:

```anchor onePlusOneIsStillTwo
theorem onePlusOneIsStillTwo : OnePlusOneIsTwo := by simp
```

وتقول {term "error message"}[رسالة الخطأ] ببساطة إنه لم يستطع فعل شيء، لأنه دون {term "unfolding"}[بسط] {anchorTerm onePlusOneIsStillTwo}`OnePlusOneIsTwo` لا يمكن إحراز أي تقدّم:

```anchorError onePlusOneIsStillTwo
`simp` made no progress
```

واستعمال {anchorTerm onePlusOneIsStillTwo2}`decide` يفشل أيضًا:

```anchor onePlusOneIsStillTwo2
theorem onePlusOneIsStillTwo : OnePlusOneIsTwo := by decide
```

وهذا أيضًا لأنه لا يبسط {anchorName onePlusOneIsStillTwo2}`OnePlusOneIsTwo`:

```anchorError onePlusOneIsStillTwo2
failed to synthesize
  Decidable OnePlusOneIsTwo

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
```

وتعريف {anchorName onePlusOneIsStillTwo}`OnePlusOneIsTwo` {ref "abbrev-vs-def"}[باستعمال {kw}`abbrev` يحلّ المشكلة]، إذ يُعلِّم {term "definition"}[التعريف] {term "unfolding"}[للبسط].

وإضافةً إلى {term "error"}[الخطأ] الذي يقع حين يعجز Lean عن إيجاد {term "evidence"}[دليل] في {term "compile time"}[وقت الترجمة] على أن عملية {term "indexing"}[فهرسة] آمنة، قد تُنتج {term "polymorphic function"}[الدوال متعدّدة الأشكال] التي تستعمل {term "indexing"}[فهرسة] غير آمنة الرسالة الآتية:

```anchor unsafeThird
def unsafeThird (xs : List α) : α := xs[2]!
```


```anchorError unsafeThird
failed to synthesize instance of type class
  Inhabited α

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

ويرجع هذا إلى قيد تقني هو جزء من الحفاظ على صلاحية Lean للاستعمال {term "logic"}[منطقًا] {term "proof"}[لبرهنة] {term "theorem"}[المبرهنات] {term "programming language"}[ولغةَ برمجة] معًا.
وعلى وجه الخصوص، لا يُسمح {term "crash"}[بالتوقّف القسري] إلا {term "program"}[للبرامج] التي تحتوي {term "type"}[أنواعها] على {term "value"}[قيمة] واحدة على الأقل.
ذلك لأن {term "proposition"}[القضية] في Lean ضرب من {term "type"}[الأنواع] يصنّف {term "evidence"}[الأدلّة] على صحتها.
{term "proposition"}[والقضايا] الخاطئة ليس لها مثل هذا {term "evidence"}[الدليل].
فلو أمكن {term "program"}[لبرنامج] ذي {term "empty type"}[نوع فارغ] أن {term "crash"}[يتوقّف قسرًا]، لأمكن استعمال ذلك {term "program"}[البرنامج] {term "evidence"}[دليلًا] زائفًا على {term "proposition"}[قضية] خاطئة.

وداخليًا، يحتوي Lean على جدول {term "type"}[بالأنواع] المعروف أن لها {term "value"}[قيمة] واحدة على الأقل.
ويقول هذا {term "error"}[الخطأ] إن {term "type"}[نوعًا] اعتباطيًا ما {anchorTerm unsafeThird}`α` ليس بالضرورة في ذلك الجدول.
ويشرح الفصل التالي كيفية الإضافة إلى هذا الجدول، وكيفية كتابة {term "function"}[دوال] مثل {anchorTerm unsafeThird}`unsafeThird` بنجاح.

وإضافة {term "whitespace"}[فاصل] بين {term "list"}[القائمة] {term "square brackets"}[والقوسين] المستعملين {term "lookup"}[للبحث] قد تسبّب رسالة أخرى:

```anchor extraSpace
#eval woodlandCritters [1]
```


```anchorError extraSpace
Function expected at
  woodlandCritters
but this term has type
  List String

Note: Expected a function because this term is being applied to the argument
  [1]
```

فإضافة مسافة تجعل Lean يعامل {term "expression"}[التعبير] {term "function application"}[تطبيقَ دالة]، و{term "index"}[الفهرس] {term "list"}[قائمةً] تحتوي على عدد واحد.
وتنتج {term "error message"}[رسالة الخطأ] هذه عن محاولة Lean معاملة {anchorTerm woodlandCritters}`woodlandCritters` {term "function"}[دالةً].

## تمارين
%%%
tag := "props-proofs-indexing-exercises"
file := "props-proofs-indexing-exercises"
%%%

* برهن {term "theorem"}[المبرهنات] الآتية باستعمال {anchorTerm exercises}`rfl`: {anchorTerm exercises}`2 + 3 = 5`، {anchorTerm exercises}`15 - 8 = 7`، {anchorTerm exercises}`"Hello, ".append "world" = "Hello, world"`. ماذا يحدث إذا استُعمل {anchorTerm exercises}`rfl` {term "proof"}[لبرهنة] {anchorTerm exercises}`5 < 18`؟ ولماذا؟
* برهن {term "theorem"}[المبرهنات] الآتية باستعمال {anchorTerm exercises}`by decide`: {anchorTerm exercises}`2 + 3 = 5`، {anchorTerm exercises}`15 - 8 = 7`، {anchorTerm exercises}`"Hello, ".append "world" = "Hello, world"`، {anchorTerm exercises}`5 < 18`.
* اكتب {term "function"}[دالة] تبحث عن المُدخلة الخامسة في {term "list"}[قائمة]. ومرّر {term "evidence"}[الدليل] على أن هذا {term "lookup"}[البحث] آمن {term "argument"}[وسيطًا] إلى {term "function"}[الدالة].
