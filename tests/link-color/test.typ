#import "../../src/lib.typ": *

// link-color overrides accent-color for links only; headings keep the accent color.
#show: resume.with(
  author: "Link Color Example",
  email: "someone@example.org",
  github: "github.com/example",
  accent-color: "#26428b",
  link-color: "#b03a2e",
)

== Projects

#project(name: "Example Project", url: "example.org")
