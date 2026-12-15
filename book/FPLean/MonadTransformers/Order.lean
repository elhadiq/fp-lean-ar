module
public import VersoManual
import FPLean.Examples

open Verso.Genre Manual
open Verso.Code.External

open FPLean

set_option verso.exampleProject "../examples"
set_option verso.exampleModule "Examples.MonadTransformers.Defs"

#doc (Manual) "ترتيب {term \"monad transformer\"}[محوِّلات المونادات]" =>
%%%
tag := "monad-transformer-order"
file := "monad-transformer-order"
%%%

عند تركيب موناد من {term "stack"}[مكدّس] من {term "monad transformer"}[محوِّلات المونادات]، من المهم الانتباه إلى أن الترتيب الذي تُرصّ به المحوِّلات طبقاتٍ له أهميته.
فالترتيبات المختلفة لمجموعة المحوِّلات نفسها تنتج مونادات مختلفة.

هذه النسخة من {anchorName countLettersClassy}`countLetters` مثل النسخة السابقة تمامًا، إلا أنها تستعمل {term "type class"}[فئات الأنواع] لوصف مجموعة {term "effect"}[الآثار] المتاحة بدلًا من توفير موناد معيّن:

```anchor countLettersClassy
def countLetters [Monad m] [MonadState LetterCounts m] [MonadExcept Err m]
    (str : String) : m Unit :=
  let rec loop (chars : List Char) := do
    match chars with
    | [] => pure ()
    | c :: cs =>
      if c.isAlpha then
        if vowels.contains c then
          modify fun st => {st with vowels := st.vowels + 1}
        else if consonants.contains c then
          modify fun st => {st with consonants := st.consonants + 1}
        else -- modified or non-English letter
          pure ()
      else throw (.notALetter c)
      loop cs
  loop str.toList
```
يمكن تركيب محوِّلَي مونادات {term "state"}[الحالة] و{term "exception"}[الاستثناءات] بترتيبين مختلفين، ينتج عن كلٍّ منهما موناد له مثيلات لكلتا فئتَي الأنواع:

```anchor SomeMonads
abbrev M1 := StateT LetterCounts (ExceptT Err Id)
abbrev M2 := ExceptT Err (StateT LetterCounts Id)
```

عند التشغيل على مُدخَل لا يرمي البرنامج من أجله استثناءً، ينتج كلا المونادين نتائج متشابهة:
```anchor countLettersM1Ok
#eval countLetters (m := M1) "hello" ⟨0, 0⟩
```
```anchorInfo countLettersM1Ok
Except.ok ((), { vowels := 2, consonants := 3 })
```
```anchor countLettersM2Ok
#eval countLetters (m := M2) "hello" ⟨0, 0⟩
```
```anchorInfo countLettersM2Ok
(Except.ok (), { vowels := 2, consonants := 3 })
```
لكن هناك فرقًا دقيقًا بين {term "return value"}[قيمتَي الإرجاع] هاتين.
ففي حالة {anchorName M1eval}`M1`، {term "constructor"}[المُنشئ] الخارجي هو {anchorName MonadExceptT}`Except.ok`، ويحتوي على {term "pair"}[زوج] من مُنشئ الوحدة (unit) والحالة النهائية.
وفي حالة {anchorName M2eval}`M2`، المُنشئ الخارجي هو الزوج، الذي يحتوي على {anchorName MonadExceptT}`Except.ok` مطبَّقًا على مُنشئ الوحدة وحده.
فالحالة النهائية خارج {anchorName MonadExceptT}`Except.ok`.
وفي كلتا الحالتين، يُرجع البرنامج عدد الحروف الصائتة والصامتة.

ومن جهة أخرى، لا ينتج إلا موناد واحد عدد الحروف الصائتة والصامتة حين تسبّب السلسلة النصية {term "throw"}[رمي] استثناء.
فباستعمال {anchorName M1eval}`M1`، لا تُرجَع إلا قيمة استثناء:
```anchor countLettersM1Error
#eval countLetters (m := M1) "hello!" ⟨0, 0⟩
```
```anchorInfo countLettersM1Error
Except.error (StEx.Err.notALetter '!')
```
وباستعمال {anchorName SomeMonads}`M2`، تُقرن قيمة الاستثناء بالحالة كما كانت وقت رمي الاستثناء:
```anchor countLettersM2Error
#eval countLetters (m := M2) "hello!" ⟨0, 0⟩
```
```anchorInfo countLettersM2Error
(Except.error (StEx.Err.notALetter '!'), { vowels := 2, consonants := 3 })
```

قد يكون من المغري الظنّ أن {anchorName SomeMonads}`M2` أفضل من {anchorName SomeMonads}`M1` لأنه يوفّر معلومات أكثر قد تفيد عند {term "debugging"}[التنقيح].
لكن البرنامج نفسه قد يحسب في {anchorName SomeMonads}`M1` إجابات _مختلفة_ عما يحسبه في {anchorName SomeMonads}`M2`، ولا يوجد سبب مبدئي للقول إن إحدى هذه الإجابات أفضل بالضرورة من الأخرى.
ويمكن رؤية ذلك بإضافة خطوة إلى البرنامج تعالج الاستثناءات:

```anchor countWithFallback
def countWithFallback
    [Monad m] [MonadState LetterCounts m] [MonadExcept Err m]
    (str : String) : m Unit :=
  try
    countLetters str
  catch _ =>
    countLetters "Fallback"
```
ينجح هذا البرنامج دائمًا، لكنه قد ينجح بنتائج مختلفة.
فإذا لم يُرمَ أي استثناء، فالنتائج هي نفسها نتائج {anchorName countWithFallback}`countLetters`:
```anchor countWithFallbackM1Ok
#eval countWithFallback (m := M1) "hello" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM1Ok
Except.ok ((), { vowels := 2, consonants := 3 })
```
```anchor countWithFallbackM2Ok
#eval countWithFallback (m := M2) "hello" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM2Ok
(Except.ok (), { vowels := 2, consonants := 3 })
```
لكن إذا رُمي الاستثناء والتُقط، فالحالتان النهائيتان مختلفتان جدًا.
فمع {anchorName countWithFallbackM1Error}`M1`، لا تحتوي الحالة النهائية إلا على أعداد حروف {anchorTerm countWithFallback}`"Fallback"`:
```anchor countWithFallbackM1Error
#eval countWithFallback (m := M1) "hello!" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM1Error
Except.ok ((), { vowels := 2, consonants := 6 })
```
ومع {anchorName countWithFallbackM2Error}`M2`، تحتوي الحالة النهائية على أعداد حروف {anchorTerm countWithFallbackM2Error}`"hello!"` و{anchorTerm countWithFallback}`"Fallback"` معًا، كما يُتوقَّع في {term "imperative language"}[لغة أمرية]:
```anchor countWithFallbackM2Error
#eval countWithFallback (m := M2) "hello!" ⟨0, 0⟩
```
```anchorInfo countWithFallbackM2Error
(Except.ok (), { vowels := 4, consonants := 9 })
```

في {anchorName countWithFallbackM1Error}`M1`، «يتراجع» رمي الاستثناء بالحالة إلى ما كانت عليه حيث التُقط الاستثناء.
وفي {anchorName countLettersM2Error}`M2`، تبقى التعديلات على الحالة رغم رمي الاستثناءات والتقاطها.
ويمكن رؤية هذا الفرق {term "unfolding"}[ببسط] تعريفَي {anchorName SomeMonads}`M1` و{anchorName SomeMonads}`M2`.
فـ {anchorTerm M1eval}`M1 α` يُبسط إلى {anchorTerm M1eval}`LetterCounts → Except Err (α × LetterCounts)`، و{anchorTerm M2eval}`M2 α` يُبسط إلى {anchorTerm M2eval}`LetterCounts → Except Err α × LetterCounts`.
أي إن {anchorTerm M1eval}`M1 α` يصف دوال تأخذ عددًا ابتدائيًا للحروف، وتُرجع إما خطأً وإما {anchorName M1eval}`α` مقرونًا بالأعداد المحدَّثة.
وحين يُرمى استثناء في {anchorName M1eval}`M1`، لا تكون هناك حالة نهائية.
أما {anchorTerm M2eval}`M2 α` فيصف دوال تأخذ عددًا ابتدائيًا للحروف وتُرجع عددًا جديدًا للحروف مقرونًا إما بخطأ وإما بـ {anchorName M2eval}`α`.
وحين يُرمى استثناء في {anchorName M2eval}`M2`، ترافقه حالة.

# المونادات المتبادلة
%%%
tag := "commuting-monads"
file := "commuting-monads"
%%%

في لغة أهل {term "functional programming"}[البرمجة الدالية] الاصطلاحية، يُقال إن محوِّلَي مونادات _{term "commuting monad transformers"}[يتبادلان]_ (commute) إذا أمكن تغيير ترتيبهما دون أن يتغيّر معنى البرنامج.
وكون نتيجة البرنامج قد تختلف عند تغيير ترتيب {anchorName SomeMonads}`StateT` و{anchorName SomeMonads}`ExceptT` يعني أن الحالة والاستثناءات لا تتبادلان.
وعمومًا، لا ينبغي توقّع أن تتبادل محوِّلات المونادات.

ومع أن محوِّلات المونادات لا تتبادل كلها، فإن بعضها يتبادل.
فمثلًا، يمكن تغيير ترتيب استعمالين لـ {anchorName SomeMonads}`StateT`.
فتوسيع التعريفات في {anchorTerm StateTDoubleA}`StateT σ (StateT σ' Id) α` ينتج النوع {anchorTerm StateTDoubleA}`σ → σ' → ((α × σ) × σ')`، و{anchorTerm StateTDoubleB}`StateT σ' (StateT σ Id) α` ينتج {anchorTerm StateTDoubleB}`σ' → σ → ((α × σ') × σ)`.
وبعبارة أخرى، الفرق بينهما أنهما يضعان النوعين {anchorName StateTDoubleA}`σ` و{anchorName StateTDoubleA}`σ'` في موضعين مختلفين من التداخل داخل {term "return type"}[نوع الإرجاع]، وأنهما يقبلان {term "argument"}[وسائطهما] بترتيب مختلف.
وستظلّ أي شفرة تستعملهما بحاجة إلى توفير المُدخَلات نفسها، وستتلقّى المُخرَجات نفسها.

معظم لغات البرمجة التي فيها {term "mutable state"}[حالة قابلة للتغيير] واستثناءات معًا تعمل مثل {anchorName SomeMonads}`M2`.
وفي تلك اللغات، يصعب التعبير عن الحالة التي _ينبغي_ التراجع عنها عند رمي استثناء، وعادةً ما تلزم محاكاتها بطريقة تشبه كثيرًا تمرير قيم الحالة الصريحة في {anchorName SomeMonads}`M1`.
وتمنح محوِّلات المونادات حرية اختيار تفسير لترتيب الآثار يلائم المسألة المطروحة، وتستوي سهولة البرمجة بكلا الاختيارين.
لكنها تتطلّب أيضًا العناية باختيار ترتيب المحوِّلات.
فمع القدرة التعبيرية الكبيرة تأتي مسؤولية التحقّق من أن ما يُعبَّر عنه هو المقصود، و{term "type signature"}[بصمة نوع] {anchorName countWithFallback}`countWithFallback` ربما تكون متعددة الأشكال أكثر مما ينبغي.


# تمارين
%%%
tag := "monad-transformer-order-exercises"
file := "monad-transformer-order-exercises"
%%%

 * تحقّق من أن {anchorName m}`ReaderT` و{anchorName SomeMonads}`StateT` يتبادلان بتوسيع تعريفيهما والاستدلال على الأنواع الناتجة.
 * هل يتبادل {anchorName m}`ReaderT` و{anchorName SomeMonads}`ExceptT`؟ تحقّق من إجابتك بتوسيع تعريفيهما والاستدلال على الأنواع الناتجة.
 * ابنِ محوِّل مونادات {lit}`ManyT` اعتمادًا على تعريف {anchorName Many (module:=Examples.Monads.Many)}`Many`، مع مثيل {anchorName AlternativeOptionT}`Alternative` مناسب. وتحقّق من أنه يحقّق عقد {anchorName AlternativeOptionT}`Monad`.
 * هل يتبادل {lit}`ManyT` مع {anchorName SomeMonads}`StateT`؟ إذا كان الجواب نعم، فتحقّق من إجابتك بتوسيع التعريفات والاستدلال على الأنواع الناتجة. وإذا كان لا، فاكتب برنامجًا في {lit}`ManyT (StateT σ Id)` وبرنامجًا في {lit}`StateT σ (ManyT Id)`. وينبغي أن يكون كل برنامج منهما أكثر ملاءمة للترتيب المعطى من محوِّلات المونادات.
