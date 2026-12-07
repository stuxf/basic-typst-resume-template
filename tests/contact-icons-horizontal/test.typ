#import "../../src/lib.typ": *

// contact-icons with the horizontal header: each item gets its icon in the link color.
#show: resume.with(
  author: "Contact Icons Example",
  header: "horizontal",
  contact-icons: true,
  accent-color: "#26428b",
  pronouns: "they/them",
  phone: "+49 30 1234567",
  location: "Berlin, Germany",
  nationality: "German",
  email: "someone@example.org",
  github: "example",
  gitlab: "example",
  codeberg: "example",
  forgejo: "git.example.org/example",
  gitea: "gitea.example.org/example",
  linkedin: "example",
  mastodon: "@example@mastodon.social",
  bluesky: "example.bsky.social",
  matrix: "@example:matrix.org",
  signal: "example.01",
  threema: "ABCD1234",
  discord: "example",
  personal-site: "example.org",
  google-scholar: "AbC123xyz",
  researchgate: "Example-Person",
  dblp: "e/Example",
  orcid: "0000-0002-1825-0097",
)

== Experience

#work(title: "Engineer", company: "Example Corp", location: "Berlin", dates: "2024")
