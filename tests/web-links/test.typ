#import "../../src/lib.typ": certificates, project, resume

// Attach destinations to queryable metadata so the test also runs on Typst 0.13.
#show link: it => [#metadata(it.dest)<link-destination>#it]
#show: resume.with(
  author: "Web Links Example",
  github: "github.com/example",
  linkedin: "https://linkedin.com/in/example",
  personal-site: "https://example.org/Portfolio?ref=CV#Work",
)

#project(name: "Website", url: "https://example.org/Website")
#project(name: "Archive", url: "http://example.org/Archive", dates: "2025")
#project(role: "Contributor", name: "Library", url: "example.org:8080/Library", dates: "2026")
#certificates(name: "Certificate", issuer: "Example Institute", url: "HTTPS://example.org/Certificate")

#context assert.eq(query(<link-destination>).map(it => it.value), (
  "https://github.com/example",
  "https://linkedin.com/in/example",
  "https://example.org/Portfolio?ref=CV#Work",
  "https://example.org/Website",
  "http://example.org/Archive",
  "https://example.org:8080/Library",
  "HTTPS://example.org/Certificate",
))
