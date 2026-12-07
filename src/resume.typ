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

// A profile on a self-hosted site (Forgejo, Gitea), so the address is needed.
#let self-hosted-item(value) = {
  if value == "" { return none }
  link(web-url(value), strip-scheme(value))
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

// A service whose profile address isn't readable, shown as "Label: ID".
#let labeled-item(label, id, url) = link(url, label + ": " + id)

// A Google Scholar profile: the user ID, or the profile address containing user=ID.
#let google-scholar-item(value) = {
  if value == "" { return none }
  let id = if value.contains("user=") { value.split("user=").at(1).split("&").first() } else { value }
  labeled-item("Google Scholar", id, "https://scholar.google.com/citations?user=" + id)
}

// A Threema ID, or its threema.id address.
#let threema-item(value) = {
  if value == "" { return none }
  let id = strip-scheme(value)
  if lower(id).starts-with("threema.id/") { id = id.slice("threema.id/".len()) }
  labeled-item("Threema", id, "https://threema.id/" + id)
}

// A Signal or Discord username, shown as plain text. Neither link can be built
// from the username, so a link can be passed along: ("name", "https://...").
#let messenger-item(label, value) = {
  if value == "" { return none }
  if type(value) == array {
    assert(
      value.len() == 2 and value.all(part => type(part) == str),
      message: lower(label) + " must be a username or (username, link), got: " + repr(value),
    )
    labeled-item(label, value.at(0), value.at(1))
  } else {
    label + ": " + value
  }
}

// The icon of a contact field, in a fixed-width slot so stacked items line up.
// The icons in assets/icons/ are Font Awesome Free (CC BY 4.0), drawn in the
// given color; ORCID keeps its official icon; none leaves the slot empty.
#let contact-icon(name, color) = {
  let icon = if name == "orcid" {
    image("assets/orcid.svg", height: 0.8em, alt: "ORCID iD")
  } else if name != none {
    let svg = read("assets/icons/" + name + ".svg").replace("currentColor", color.to-hex())
    image(bytes(svg), format: "svg", height: 0.8em, alt: name)
  }
  box(width: 1.25em, align(center, box(baseline: 0.1em, icon)))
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
  // Puts an icon before each contact item (Font Awesome Free, see the README)
  contact-icons: false,
  font: "New Computer Modern",
  paper: "us-letter",
  // A length for all sides, or a dictionary like (x: 0.6in, y: 0.5in)
  margin: 0.5in,
  author-font-size: 20pt,
  font-size: 10pt,
  lang: "en",
  header: "horizontal",
  // Pass `read("your-photo.jpg", encoding: none)` (or `none`).
  profile-image: none,
  body,
) = {
  assert(
    header in ("horizontal", "vertical"),
    message: "header must be \"horizontal\" or \"vertical\", got: " + repr(header),
  )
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
        let destination = if link-type == "https://" {
          web-url(value)
        } else {
          link-type + value
        }
        link(destination)[#(prefix + value)]
      } else {
        value
      }
    }
  }

  // Each contact item with the name of its icon.
  let items = (
    ("pronouns", contact-item(pronouns)),
    ("phone", contact-item(phone, link-type: "tel:")),
    ("location", contact-item(location)),
    ("nationality", contact-item(nationality)),
    ("email", contact-item(email, link-type: "mailto:")),
    ("github", profile-item(github, "github.com/")),
    ("gitlab", profile-item(gitlab, "gitlab.com/")),
    ("codeberg", profile-item(codeberg, "codeberg.org/")),
    ("forgejo", self-hosted-item(forgejo)),
    ("gitea", self-hosted-item(gitea)),
    ("linkedin", profile-item(linkedin, "linkedin.com/in/")),
    ("mastodon", mastodon-item(mastodon)),
    ("bluesky", bluesky-item(bluesky)),
    ("matrix", matrix-item(matrix)),
    ("signal", messenger-item("Signal", signal)),
    ("threema", threema-item(threema)),
    ("discord", messenger-item("Discord", discord)),
    ("personal-site", contact-item(personal-site, link-type: "https://")),
    ("google-scholar", google-scholar-item(google-scholar)),
    ("researchgate", profile-item(researchgate, "researchgate.net/profile/")),
    (none, profile-item(dblp, "dblp.org/pid/")),
    (
      "orcid",
      profile-item(
        orcid,
        "orcid.org/",
        // With contact-icons, the ORCID icon sits in the icon slot instead.
        prefix: if not contact-icons {
          box(baseline: -0.08em, image("assets/orcid.svg", height: 1em, alt: "ORCID iD"))
        },
      ),
    ),
  )
    .filter(((name, item)) => item != none)
    .map(((name, item)) => {
      // Without an icon, the vertical header keeps an empty slot so the items
      // stay aligned; the horizontal one needs none.
      if not contact-icons or (name == none and header == "horizontal") {
        item
      } else {
        [#contact-icon(name, rgb(if link-color == "" { accent-color } else { link-color }))#item]
      }
    })

  let author-block = if header == "horizontal" {
    // Level 1 Heading
    [= #(author)]
    // Personal Info — the job title (if any) is folded into the same
    // block as the contact line, so the gap between them matches the
    // line spacing used in the vertical header. No extra top padding, so
    // the gap after the name also matches the vertical header.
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
  } else {
    // Vertical case: name, job title and contact info stacked.
    // The job title is folded into the same line-broken text flow as the
    // contact info below (rather than being a heading) so the gap after it
    // matches the gap between contact info lines instead of using heading
    // block spacing.
    let jobtitle-line = if jobtitle != "" {
      text(weight: 700, size: 1.2em, fill: rgb(accent-color))[#jobtitle]
    }
    let lines = (jobtitle-line, ..items).filter(x => x != none)
    [
      = #(author)
      #lines.join("\n")
    ]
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
        [*#name* #if url != "" and dates != "" [ (#link(web-url(url))[#url])]]
      } else {
        [*#role*, #name #if url != "" and dates != "" [ (#link(web-url(url))[#url])]]
      }
    },
    right: {
      if dates == "" and url != "" {
        link(web-url(url))[#url]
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
      [ (#link(web-url(url))[#url])]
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
