# Paper build

The manuscript uses the AMS article class. Build in this directory with an installed TeX toolchain.

```sh
tectonic --untrusted manuscript.tex
```

Tectonic can run with `--only-cached` when the required font, style, and bibliography resources have already been cached. A conventional TeX distribution can compile the same source with `latexmk -pdf -interaction=nonstopmode manuscript.tex`. The companion bibliography is `references.bib`.

The committed PDF was visually checked page by page. Rebuilds under other TeX versions may differ in incidental PDF metadata and fonts.
