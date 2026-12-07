#import "../../src/lib.typ": *

// Every contact field set, in the default order, without icons.
#show: resume.with(
  author: "Contact Services Example",
  contact-icons: false,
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
  discord: ("example", "https://discord.com/users/123456789012345678"),
  personal-site: "example.org",
  google-scholar: "AbC123xyz",
  researchgate: "Example-Person",
  dblp: "e/Example",
  orcid: "0000-0002-1825-0097",
)

== Experience

#work(title: "Engineer", company: "Example Corp", location: "Berlin", dates: "2024")
