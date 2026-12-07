#let web-url(url) = {
  let folded = lower(url)
  if folded.starts-with("http://") or folded.starts-with("https://") {
    url
  } else {
    "https://" + url
  }
}

// Contact helpers. Each takes the value of one contact field and returns the
// linked text shown in the header, or none for an empty value.

// Removes a leading http:// or https:// (any case).
#let strip-scheme(url) = {
  let folded = lower(url)
  if folded.starts-with("https://") { url.slice(8) } else if folded.starts-with("http://") { url.slice(7) } else { url }
}

// A profile on a site with a fixed address, e.g. base "github.com/". Takes a
// bare username or ID ("stuxf"), or any address on the site ("github.com/stuxf",
// with or without https:// or www.), and shows the address without the scheme.
#let profile-item(value, base, prefix: none) = {
  if value == "" { return none }
  let address = strip-scheme(value)
  let domain = lower(base.split("/").first())
  let folded = lower(address).trim("www.", at: start, repeat: false)
  let on-site = folded == domain or folded.starts-with(domain + "/")
  if not on-site { address = base + address.trim("@", at: start, repeat: false) }
  link(
    if on-site { web-url(value) } else { "https://" + address },
    if prefix == none { address } else [#prefix#address],
  )
}

// A web address, e.g. a personal website or a profile on a self-hosted site
// (Forgejo, Gitea). Shown without https:// and a trailing "/", while the link
// carries the full address.
#let web-link(value) = {
  if value == "" { return none }
  link(web-url(value), strip-scheme(value).trim("/", at: end))
}

// A Mastodon account: @user@server, user@server or server/@user.
#let mastodon-item(value) = {
  if value == "" { return none }
  let address = strip-scheme(value)
  let parts = if address.contains("/@") {
    address.split("/@").rev()
  } else {
    address.trim("@", at: start, repeat: false).split("@")
  }
  assert(parts.len() == 2, message: "mastodon must look like @user@server or server/@user, got: " + repr(value))
  let (user, server) = parts
  link("https://" + server + "/@" + user, "@" + user + "@" + server)
}

// A Bluesky handle: stuxf.bsky.social, @stuxf.bsky.social or bsky.app/profile/stuxf.bsky.social.
#let bluesky-item(value) = {
  if value == "" { return none }
  let handle = strip-scheme(value)
  if lower(handle).starts-with("bsky.app/profile/") { handle = handle.slice("bsky.app/profile/".len()) }
  handle = handle.trim("@", at: start, repeat: false)
  link("https://bsky.app/profile/" + handle, "@" + handle)
}

// A Matrix ID: @user:server, user:server or matrix.to/#/@user:server.
#let matrix-item(value) = {
  if value == "" { return none }
  let id = strip-scheme(value)
  if lower(id).starts-with("matrix.to/#/") { id = id.slice("matrix.to/#/".len()) }
  id = "@" + id.trim("@", at: start, repeat: false)
  assert(id.contains(":"), message: "matrix must look like @user:server, got: " + repr(value))
  link("https://matrix.to/#/" + id, id)
}

// A service whose profile address isn't readable, shown as "Label: ID", or
// as the ID alone when labeled is false (an icon then names the service).
#let label-text(label, id, labeled) = if labeled { label + ": " + id } else { id }
#let labeled-item(label, id, url, labeled: true) = link(url, label-text(label, id, labeled))

// A Google Scholar profile: the user ID, or the profile address containing user=ID.
#let google-scholar-item(value, labeled: true) = {
  if value == "" { return none }
  let id = if value.contains("user=") { value.split("user=").at(1).split("&").first() } else { value }
  labeled-item("Google Scholar", id, "https://scholar.google.com/citations?user=" + id, labeled: labeled)
}

// A Threema ID, or its threema.id address.
#let threema-item(value, labeled: true) = {
  if value == "" { return none }
  let id = strip-scheme(value)
  if lower(id).starts-with("threema.id/") { id = id.slice("threema.id/".len()) }
  labeled-item("Threema", id, "https://threema.id/" + id, labeled: labeled)
}

// A Signal or Discord username, shown as plain text. Neither link can be built
// from the username, so a link can be passed along: ("name", "https://..."),
// and the username shows with the link behind it.
#let messenger-item(label, value, labeled: true) = {
  if value == "" { return none }
  if type(value) == array {
    assert(
      value.len() == 2 and value.all(part => type(part) == str),
      message: lower(label) + " must be a username or (username, link), got: " + repr(value),
    )
    labeled-item(label, value.at(0), value.at(1), labeled: labeled)
  } else {
    label-text(label, value, labeled)
  }
}

// The icon of a contact field, followed by a small gap.
// The icons in assets/icons/ (Font Awesome Free, CC BY 4.0, and dblp from
// Simple Icons, CC0) are drawn in the given color.
#let contact-icon(name, color) = {
  let svg = read("assets/icons/" + name + ".svg").replace("currentColor", color.to-hex())
  [#box(baseline: 0.1em, image(bytes(svg), format: "svg", height: 0.8em, alt: name))#h(0.35em)]
}

#let resume(
  author: "",
  jobtitle: "",
  author-position: left,
  personal-info-position: left,
  pronouns: "",
  location: "",
  nationality: "",
  email: "",
  github: "",
  linkedin: "",
  phone: "",
  personal-site: "",
  orcid: "",
  // Further profiles, shown in this order between the fields above
  // (see the README for what each one takes)
  gitlab: "",
  codeberg: "",
  forgejo: "",
  gitea: "",
  mastodon: "",
  bluesky: "",
  matrix: "",
  signal: "",
  threema: "",
  discord: "",
  google-scholar: "",
  researchgate: "",
  dblp: "",
  accent-color: "#000000",
  // "" keeps links in accent-color.
  link-color: "",
  // An icon before each contact item (see the README). Without icons, items
  // that don't show an address get a label instead, e.g. "Signal: stuxf".
  contact-icons: true,
  font: "New Computer Modern",
  paper: "us-letter",
  // A length for all sides, or a dictionary like (x: 0.6in, y: 0.5in)
  margin: 0.5in,
  author-font-size: 20pt,
  font-size: 10pt,
  lang: "en",
  // Pass `read("your-photo.jpg", encoding: none)` (or `none`).
  profile-image: none,
  body,
) = {
  assert(
    profile-image == none or type(profile-image) == bytes,
    message: "profile-image must be bytes, e.g. read(\"your-photo.jpg\", encoding: none)",
  )

  // Sets document metadata
  set document(author: author, title: author)

  // Document-wide formatting, including font and margins
  set text(
    // LaTeX style font
    font: font,
    size: font-size,
    lang: lang,
    // Disable ligatures so ATS systems do not get confused when parsing fonts.
    ligatures: false,
  )

  // Recommended to have 0.5in margin on all sides
  set page(
    margin: margin,
    paper: paper,
  )

  // Link styles
  show link: underline

  // Accent Color Styling
  show heading: set text(
    fill: rgb(accent-color),
  )

  show link: set text(
    fill: rgb(if link-color == "" { accent-color } else { link-color }),
  )

  // Name will be aligned left, bold and big
  show heading.where(level: 1): it => [
    #set align(author-position)
    #set text(
      weight: 700,
      size: author-font-size,
    )
    #pad(it.body)
  ]

  // Personal Info Helper
  let contact-item(value, prefix: "", link-type: "") = {
    if value != "" {
      if link-type != "" {
        link(link-type + value)[#(prefix + value)]
      } else {
        value
      }
    }
  }

  // Each contact item with the name of its icon. Without icons, labels name the
  // services whose text doesn't.
  let labeled = not contact-icons
  let items = (
    ("pronouns", contact-item(pronouns)),
    ("phone", contact-item(phone, link-type: "tel:")),
    ("location", contact-item(location)),
    ("nationality", contact-item(nationality)),
    ("email", contact-item(email, link-type: "mailto:")),
    ("github", profile-item(github, "github.com/")),
    ("gitlab", profile-item(gitlab, "gitlab.com/")),
    ("codeberg", profile-item(codeberg, "codeberg.org/")),
    ("forgejo", web-link(forgejo)),
    ("gitea", web-link(gitea)),
    ("linkedin", profile-item(linkedin, "linkedin.com/in/")),
    ("mastodon", mastodon-item(mastodon)),
    ("bluesky", bluesky-item(bluesky)),
    ("matrix", matrix-item(matrix)),
    ("signal", messenger-item("Signal", signal, labeled: labeled)),
    ("threema", threema-item(threema, labeled: labeled)),
    ("discord", messenger-item("Discord", discord, labeled: labeled)),
    ("personal-site", web-link(personal-site)),
    ("google-scholar", google-scholar-item(google-scholar, labeled: labeled)),
    ("researchgate", profile-item(researchgate, "researchgate.net/profile/")),
    ("dblp", profile-item(dblp, "dblp.org/pid/")),
    (
      "orcid",
      profile-item(
        orcid,
        "orcid.org/",
        // Without icons, the official ORCID iD icon goes before the address.
        prefix: if not contact-icons {
          box(baseline: -0.08em, image("assets/orcid.svg", height: 1em, alt: "ORCID iD"))
        },
      ),
    ),
  )
    .filter(((name, item)) => item != none)
    .map(((name, item)) => {
      if not contact-icons {
        item
      } else {
        [#contact-icon(name, rgb(if link-color == "" { accent-color } else { link-color }))#item]
      }
    })

  let author-block = {
    // Level 1 Heading
    [= #(author)]
    // Personal Info, with the job title (if any) on the line above it. No
    // extra top padding, so the gap after the name stays small.
    pad(
      align(personal-info-position)[
        #if jobtitle != "" [
          #text(weight: 700, size: 1.2em, fill: rgb(accent-color))[#jobtitle] \
        ]
        #{
          // The space before each separator doesn't break, so a wrapped
          // line ends with "|" instead of starting with it.
          items.filter(x => x != none).map(box).join("\u{a0}\u{a0}|  ")
        }
      ],
    )
  }

  // An optional profile photo to the right of the header, as high as the text
  // next to it.
  if profile-image != none {
    layout(size => {
      let gutter = 25pt
      // The text column narrows by the photo's width, which can wrap the text
      // and make it higher, so settle the size in a few passes.
      let photo-size = measure(author-block, width: size.width - gutter).height
      for _ in range(3) {
        photo-size = measure(author-block, width: size.width - gutter - photo-size).height
      }
      grid(
        columns: (1fr, photo-size),
        column-gutter: gutter,
        author-block,
        box(
          width: photo-size,
          height: photo-size,
          radius: photo-size / 2,
          clip: true,
          stroke: 1pt + rgb(accent-color),
          image(profile-image, width: photo-size, height: photo-size, fit: "cover"),
        ),
      )
    })
  } else {
    author-block
  }

  // Main body.
  set par(justify: true)

  // Small caps for section titles
  show heading.where(level: 2): it => [
    #pad(top: 0pt, bottom: -10pt, [#smallcaps(it.body)])
    #line(length: 100%, stroke: 1pt)
  ]

  body
}

// Generic two by two component for resume
#let generic-two-by-two(
  top-left: "",
  top-right: "",
  bottom-left: "",
  bottom-right: "",
) = {
  [
    #top-left #h(1fr) #top-right \
    #bottom-left #h(1fr) #bottom-right
  ]
}

// Generic one by two component for resume
#let generic-one-by-two(
  left: "",
  right: "",
) = {
  [
    #left #h(1fr) #right
  ]
}

// Cannot just use normal -- ligature because ligatures are disabled for good reasons
#let dates-helper(
  start-date: "",
  end-date: "",
) = {
  if start-date == "" {
    end-date
  } else {
    // Replace em dash with en dash but keep spaces otherwise it looks pretty cramped.
    start-date + " " + $dash.en$ + " " + end-date
  }
}

// The GPA follows the degree on its line, e.g. "Bachelor of Science, GPA: 3.9/4.0".
#let degree-with-gpa(degree, gpa) = {
  if gpa == "" { degree } else if degree == "" [GPA: #gpa] else [#degree, GPA: #gpa]
}

// Section components below
#let edu(
  institution: "",
  dates: "",
  degree: "",
  gpa: "",
  location: "",
  // Makes dates on upper right like rest of components
  consistent: false,
) = {
  let degree = degree-with-gpa(degree, gpa)
  if consistent {
    // edu-constant style (dates top-right, location bottom-right)
    generic-two-by-two(
      top-left: strong(institution),
      top-right: dates,
      bottom-left: emph(degree),
      bottom-right: emph(location),
    )
  } else {
    // original edu style (location top-right, dates bottom-right)
    generic-two-by-two(
      top-left: strong(institution),
      top-right: location,
      bottom-left: emph(degree),
      bottom-right: emph(dates),
    )
  }
}

// A further degree at the institution of the edu above it. It continues that
// entry's lines, so write it on the line directly below the edu (or below
// another degree): no blank line, no bullets in between.
#let degree(
  degree: "",
  dates: "",
  gpa: "",
) = {
  [#linebreak()#emph(degree-with-gpa(degree, gpa)) #h(1fr) #emph(dates)]
}

#let work(
  title: "",
  dates: "",
  company: "",
  location: "",
  // Puts the company on top, for an employer with several roles (see role)
  company-first: false,
) = {
  if company-first {
    generic-two-by-two(
      top-left: strong(company),
      top-right: location,
      bottom-left: emph(title),
      bottom-right: emph(dates),
    )
  } else {
    generic-two-by-two(
      top-left: strong(title),
      top-right: dates,
      bottom-left: company,
      bottom-right: emph(location),
    )
  }
}

// A further role at the employer of the work above it (use company-first: true
// there). Each role can have its own bullets.
#let role(
  title: "",
  dates: "",
) = {
  // Always its own paragraph, so it may follow bullets or the work directly.
  [#parbreak()#emph(title) #h(1fr) #emph(dates)]
}

#let project(
  role: "",
  name: "",
  url: "",
  dates: "",
) = {
  generic-one-by-two(
    left: {
      if role == "" {
        [*#name* #if url != "" and dates != "" [ (#web-link(url))]]
      } else {
        [*#role*, #name #if url != "" and dates != "" [ (#web-link(url))]]
      }
    },
    right: {
      if dates == "" and url != "" {
        web-link(url)
      } else {
        dates
      }
    },
  )
}

#let certificates(
  name: "",
  issuer: "",
  url: "",
  date: "",
) = {
  [
    *#name*, #issuer
    #if url != "" {
      [ (#web-link(url))]
    }
    #h(1fr) #date
  ]
}

#let extracurriculars(
  activity: "",
  dates: "",
) = {
  generic-one-by-two(
    left: strong(activity),
    right: dates,
  )
}
