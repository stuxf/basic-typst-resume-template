#import "../../src/lib.typ": *

// A wider left and right margin than the default 0.5in; top and bottom keep it.
#show: resume.with(
  author: "Margin Example",
  email: "someone@example.org",
  margin: (x: 1in, y: 0.5in),
)

== Experience

#work(title: "Engineer", company: "Example Corp", location: "Berlin", dates: "2024")
- A bullet long enough to show where the wider margins make the text wrap earlier than with the default margin.
