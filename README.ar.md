# البرمجة الدالية في Lean

> **Status of this translation: version 0.x (draft)**
>
> The Arabic translation in this repository was made by Claude (an AI model by Anthropic) and is still being checked by Zouhair El Hadiq.
> The 0.x versions are drafts and are not yet ready for use.
> Once Professor Zouhair El Hadiq has checked the translation, 1.x releases may be published.
> We are open to collaboration in checking the translation: please open an issue or a pull request at <https://github.com/elhadiq/fp-lean-ar>.

<div dir="rtl">

> **حالة هذه الترجمة: الإصدار 0.x (مسودة)**
>
> أُنجزت الترجمة العربية في هذا المستودع بواسطة Claude (نموذج ذكاء اصطناعي من Anthropic)، وما تزال قيد التدقيق من قِبل Zouhair El Hadiq.
> إصدارات 0.x مسودات، وليست جاهزة للاستعمال بعد.
> وبعد أن يُتمّ الأستاذ Zouhair El Hadiq تدقيق الترجمة، يمكن نشر إصدارات 1.x.
> ونحن منفتحون على التعاون في تدقيق الترجمة: يُرجى فتح مسألة (issue) أو طلب سحب (pull request) في <https://github.com/elhadiq/fp-lean-ar>.

</div>

يحتوي هذا المستودع على شفرة المصدر لكتاب «البرمجة الدالية في Lean» (Functional Programming in Lean) لمؤلفه ديفيد ثرين كريستيانسن (David Thrane Christiansen).

صدرت النسخة الأصلية من الكتاب عن شركة مايكروسوفت (Microsoft Corporation) عام 2023 بموجب رخصة المشاع الإبداعي: نسب المصنَّف 4.0 الدولية (Creative Commons Attribution 4.0 International). وقد عدّل المؤلف النسخة الحالية عن النسخة الأصلية لمواكبة التغييرات في الإصدارات الأحدث من Lean ولاستعمال Verso؛ وحقوق هذه التعديلات محفوظة 2023-2025 لـ Lean FRO, LLC. ويمكن الاطلاع على بيان مفصّل بالتغييرات في [مستودع شفرة المصدر](https://github.com/leanprover/fp-lean/) الخاص بالكتاب.

بوجه عام، ليست الشفرة في هذا المستودع مُعدّة للعمل على جميع الحواسيب. فالغرض من المستودع هو إنتاج صفحات HTML للكتاب من أجل القرّاء. وعلى وجه الخصوص، يُرجَّح أنها لا تعمل إلا على الأنظمة الشبيهة بيونكس (Unix)، بسبب الطريقة التي تُشغِّل بها الاختبارات المدمجة البرامجَ المبنيّة في الكتاب. ويتطلّب بناء الكتاب على الأقل مصرِّفًا للغة C متاحًا باسم `cc` مع ترويسات POSIX، وصَدَفة (shell) شبيهة بيونكس.

لبناء الكتاب، انتقل إلى الدليل [`book`](book/) وشغِّل `lake exe fp-lean`. بعد ذلك يحتوي الدليل `book/_out/html-multi` على نسخة ويب متعددة الصفحات من الكتاب.

لقراءة الكتاب محليًا، قدِّم ذلك الدليل عبر HTTP وافتح العنوان الذي يطبعه الخادم:

```
lake exe verso-serve
```

## النشر

يُنشَر الكتاب بدفع (push) وسم يبدأ اسمه بـ `release-`. فيبني نظام التكامل المستمر (CI) الإيداع (commit) الموسوم وينشره على موقع الإنتاج. ولا يحدث النشر إلا عند وسوم `release-` وحدها.

أما كل بناء آخر فيحصل بدلًا من ذلك على نشر تجريبي للمعاينة: الدفع إلى `master`، وطلبات السحب (pull requests) بما فيها الواردة من التفرّعات (forks)، والتشغيل اليدوي. ويظهر رابط المعاينة بوصفه حالة `netlify/deploy` على الإيداع الذي بُني.

يجري البناء في [`ci.yml`](.github/workflows/ci.yml) الذي يُسلِّم صفحات HTML إلى [`deploy.yml`](.github/workflows/deploy.yml) بوصفها مُخرَجًا (artifact). وتوجد بيانات الاعتماد (credentials) في سير عمل النشر، وهذا ما يتيح لطلب سحب وارد من تفرّع أن يُبنى ويُعايَن.

