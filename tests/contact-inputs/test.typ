#import "../../src/resume.typ": (
  bluesky-item, google-scholar-item, mastodon-item, matrix-item, messenger-item, profile-item, threema-item, web-link,
)

// Every accepted input form of a contact field gives the same link and shown text.
#let check(item, dest, shown) = {
  assert.eq(item.dest, dest)
  assert.eq(item.body.text, shown)
}

#for value in ("stuxf", "@stuxf", "github.com/stuxf", "https://github.com/stuxf") {
  check(profile-item(value, "github.com/"), "https://github.com/stuxf", "github.com/stuxf")
}
#check(profile-item("HTTPS://GitHub.com/stuxf", "github.com/"), "HTTPS://GitHub.com/stuxf", "GitHub.com/stuxf")
#check(profile-item("stuxf", "github.com/"), "https://github.com/stuxf", "github.com/stuxf")
#check(profile-item("www.github.com/stuxf", "github.com/"), "https://www.github.com/stuxf", "www.github.com/stuxf")
#check(profile-item("http://gitlab.com/stuxf", "gitlab.com/"), "http://gitlab.com/stuxf", "gitlab.com/stuxf")
#check(profile-item("stuxf", "linkedin.com/in/"), "https://linkedin.com/in/stuxf", "linkedin.com/in/stuxf")
#check(profile-item("l/YannLeCun", "dblp.org/pid/"), "https://dblp.org/pid/l/YannLeCun", "dblp.org/pid/l/YannLeCun")
#check(
  profile-item("dblp.org/pid/l/YannLeCun", "dblp.org/pid/"),
  "https://dblp.org/pid/l/YannLeCun",
  "dblp.org/pid/l/YannLeCun",
)
#assert.eq(profile-item("", "github.com/"), none)

#check(web-link("git.example.org/stuxf"), "https://git.example.org/stuxf", "git.example.org/stuxf")
#check(web-link("https://git.example.org/stuxf"), "https://git.example.org/stuxf", "git.example.org/stuxf")
#check(web-link("https://stuxf.dev/"), "https://stuxf.dev/", "stuxf.dev")

#for value in (
  "@stuxf@mastodon.social",
  "stuxf@mastodon.social",
  "mastodon.social/@stuxf",
  "https://mastodon.social/@stuxf",
) {
  check(mastodon-item(value), "https://mastodon.social/@stuxf", "@stuxf@mastodon.social")
}
#for value in ("stuxf.bsky.social", "@stuxf.bsky.social", "https://bsky.app/profile/stuxf.bsky.social") {
  check(bluesky-item(value), "https://bsky.app/profile/stuxf.bsky.social", "@stuxf.bsky.social")
}
#for value in ("@stuxf:matrix.org", "stuxf:matrix.org", "https://matrix.to/#/@stuxf:matrix.org") {
  check(matrix-item(value), "https://matrix.to/#/@stuxf:matrix.org", "@stuxf:matrix.org")
}
#for value in ("AbC123xyz", "https://scholar.google.com/citations?user=AbC123xyz&hl=en") {
  check(google-scholar-item(value), "https://scholar.google.com/citations?user=AbC123xyz", "Google Scholar: AbC123xyz")
}
#for value in ("ABCD1234", "https://threema.id/ABCD1234") {
  check(threema-item(value), "https://threema.id/ABCD1234", "Threema: ABCD1234")
}

#assert.eq(messenger-item("Signal", "stuxf.01"), "Signal: stuxf.01")
#check(
  messenger-item("Discord", ("stuxf", "https://discord.com/users/123456789012345678")),
  "https://discord.com/users/123456789012345678",
  "Discord: stuxf",
)
#assert.eq(messenger-item("Discord", ""), none)
