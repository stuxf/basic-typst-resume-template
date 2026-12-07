#import "../../src/lib.typ": *

// The GPA is shown after the degree in both edu layouts, and alone if the degree is omitted.
#show: resume.with(author: "GPA Example")

== Education

#edu(
  institution: "Example University",
  location: "Example City",
  dates: dates-helper(start-date: "Aug 2023", end-date: "May 2027"),
  degree: "Bachelor of Science, Computer Science",
  gpa: "3.9/4.0",
)

#edu(
  institution: "Example University",
  location: "Example City",
  dates: dates-helper(start-date: "Aug 2023", end-date: "May 2027"),
  degree: "Bachelor of Science, Computer Science",
  gpa: "3.9/4.0",
  consistent: true,
)

#edu(institution: "Example College", dates: "2023", gpa: "4.0/4.0")

#edu(institution: "Example College", dates: "2023", degree: "No GPA given")
