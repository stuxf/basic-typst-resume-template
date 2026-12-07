#import "../../src/lib.typ": *

// A publication list from a BibTeX file with Typst's own bibliography, as the README shows.
#show: resume.with(author: "Stephen Xu")

== Publications

#show "S. Xu": strong
#bibliography("pubs.bib", full: true, title: none, style: "ieee")
