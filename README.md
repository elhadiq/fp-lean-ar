# Functional Programming in Lean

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

This repository contains the source code of the book Functional Programming in Lean by David Thrane Christiansen.

The original version of the book was released by Microsoft Corporation in 2023 under a Creative Commons Attribution 4.0 International License. The current version has been modified by the author from the original version to account for changes in newer versions of Lean and to use Verso; these changes are copyright 2023-2025 Lean FRO, LLC. A detailed account of the changes can be found in the book's [source code repository](https://github.com/leanprover/fp-lean/).

Generally speaking, the code in this repository is not intended to work on all computers. The purpose of the repository is to produce the book's HTML for readers. In particular, it probably only works on Unix-like systems, due to the way that the built-in tests exercise the programs built in the book. Building the book requires at least a C compiler available as `cc`, with the POSIX headers, and a Unix-like shell.

To build the book, change to the [`book`](book/) directory and run `lake exe fp-lean`. After this, `book/_out/html-multi` contains a multi-page Web version of the book.

To read the book locally, serve that directory over HTTP and open the address that the server prints:

```
lake exe verso-serve
```

## Publishing

The book is published by pushing a tag whose name starts with `release-`. CI builds the tagged commit and deploys it to the production site. Publication happens on `release-` tags alone.

Every other build gets a preview deploy instead: pushes to `master`, pull requests (including those from forks), and manual runs. The preview URL appears as a `netlify/deploy` status on the commit that was built.

The build runs in [`ci.yml`](.github/workflows/ci.yml) and hands the HTML to [`deploy.yml`](.github/workflows/deploy.yml) as an artifact. The credentials live in the deploy workflow, which is what lets a pull request from a fork build and preview.

