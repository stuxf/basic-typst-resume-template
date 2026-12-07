#import "../../src/lib.typ": *

// A photo of a fixed size, larger than the header text, which is centered
// vertically beside it.
#show: resume.with(
  author: "Photo Size Example",
  email: "someone@example.org",
  location: "Berlin",
  profile-image: read("/template/profile.jpg", encoding: none),
  profile-image-size: 4cm,
)

== Experience

#work(title: "Engineer", company: "Example Corp", location: "Berlin", dates: "2024")
- A bullet below the header.
