# laurenzmeier.info

Quelle der Webseite [laurenzmeier.info](https://laurenzmeier.info), gebaut mit [Quarto](https://quarto.org).
Jede Änderung auf dem Branch `main` wird automatisch neu gebaut und veröffentlicht (GitHub Actions, Dauer etwa 1 bis 2 Minuten; Status unter dem Reiter **Actions**).

## Wo was steht

| Datei | Inhalt |
|---|---|
| `index.qmd` | Startseite (Claim, Kurztext, Listen) |
| `research.qmd` | Research-Seite (Intro und Reihenfolge der Themen) |
| `_research/*.md` | Text und Selected publications je Thema; erscheint auf der Research-Seite **und** aufklappbar auf der Startseite |
| `projects.qmd` | Projects-Seite (Titel der Projekte, Kooperationen) |
| `_projects/*.md` | Beschreibung und Fakten je Projekt; erscheint auf der Projects-Seite **und** aufklappbar auf der Startseite |
| `publications.qmd` | Publikationsliste (wird aus `publications.bib` erzeugt) |
| `team.qmd` | Team mit Fotos (`images/team/`) |
| `about.qmd` | About und Kontakt |
| `publications.bib` | Alle Publikationen als BibTeX |
| `_partials/` | Menü links (`before.html`) und Fusszeile (`after.html`) |
| `assets/site.css`, `assets/site.js` | Design, Füllfeder-Unterstrich, Suche |

## Texte ändern

Am einfachsten direkt auf GitHub: Datei öffnen, Stift-Symbol (Edit), Text ändern, unten **Commit changes**. Die Seite ist nach 1 bis 2 Minuten aktualisiert.

Die Seiten sind Markdown. Die Blöcke mit `:::` steuern nur das Layout, z.B. `::: {.topic #stress}` für einen Research-Abschnitt (Titel links, Text rechts). Den Text dazwischen kannst Du frei ändern.

## Publikationen pflegen

Alle Publikationen stehen in `publications.bib`. Eine neue Publikation einfach als BibTeX-Eintrag ergänzen (z.B. aus Zotero mit Rechtsklick, Export, BibTeX, oder von doi.org):

```bibtex
@article{meier2027beispiel,
  author  = {Meier, L. L. and Muster, A.},
  title   = {Titel des Artikels},
  journal = {Journal of Occupational Health Psychology},
  year    = {2027},
  doi     = {10.1037/ocp0000000}
}
```

- Sortiert wird automatisch nach Jahr (neueste zuerst), innerhalb eines Jahres in der Reihenfolge der Datei.
- Mit `doi` wird der Journalname zum Link.
- Buchkapitel als `@incollection` mit `booktitle` (angezeigt wird nur der Buchtitel).
- Koautoren werden automatisch als "with A. Muster and ..." gesetzt; "L. L. Meier" wird dabei weggelassen. Deshalb Deinen Namen immer als `Meier, L. L.` schreiben.
- Die Startseite zeigt automatisch alle Publikationen des neuesten Jahres.

**Selected publications** (in `_research/*.md`) werden über den Schlüssel (die erste Zeile im BibTeX-Eintrag, z.B. `cho2026effort`) ausgewählt:

```
{{< selected cho2026effort keller2024newday sonnentag2024gain >}}
```

Eine andere Überschrift als "Selected publications" geht mit `title="..."` am Ende, z.B. `{{< selected kellenter2026fair title="First publication" >}}`.

## Team ändern

Foto (Hochformat 4:5, etwa 480 × 600 px) nach `images/team/` hochladen und in `team.qmd` einen Block nach dem Muster der bestehenden ergänzen. Für Personen ohne Foto gibt es den grauen Platzhalter `[[]{.ph}](link)`.

## Lokal ansehen (optional)

Mit installiertem Quarto (oder in RStudio): `quarto preview` im Projektordner.

## Domain

Die Datei `CNAME` enthält `laurenzmeier.info`. Die DNS-Einträge beim Hoster zeigen auf GitHub Pages (siehe Anleitung im Projekt).
