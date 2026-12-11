module
public import VersoManual
public meta import Verso.Doc.Elab.Inline
meta import Verso.Doc.Elab.Monad
import Verso.Doc.ArgParse

/-!
Glossary terms in the Arabic text.

Write `{term "evaluation"}[التقييم]`: the English key as in the glossary app, then the Arabic
words as they appear in the sentence. The page shows the Arabic in red while the term is not
chosen in the app (red list), and in green once it is chosen (green list). The colours come from
`static/term-status.js`, written by `scripts/export_term_status.py` before each build.
-/

open Verso Genre Manual
open Verso.Doc.Elab
open Verso.ArgParse
open Lean (Json quote)
open Verso.Output (Html)

public section

namespace FPLean

inline_extension Inline.arTerm (english : String) where
  data := Json.str english
  traverse _ _ _ := pure none
  toTeX := some <| fun go _ _ content => content.mapM go
  toHtml :=
    open Verso.Output.Html in
    some <| fun go _ data content => do
      let en := match data with
        | .str s => s
        | _ => ""
      let inner : Html := .seq (← content.mapM go)
      pure html%{<span class="ar-term" data-term={en}>{inner}</span>}

/-- A glossary term: `{term "english key"}[Arabic words]`. -/
@[role_expander term]
meta def term : RoleExpander
  | args, inls => do
    let en ← ArgParse.run (.positional `english .string) args
    let content ← inls.mapM elabInline
    return #[← ``(Verso.Doc.Inline.other (Inline.arTerm $(quote en)) #[$content,*])]

end FPLean
