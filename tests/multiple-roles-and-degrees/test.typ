#import "../../src/lib.typ": *

// Several degrees at one institution and several roles at one employer.
#show: resume.with(author: "Grouped Entries Example", accent-color: "#26428b")

== Education

#edu(
  institution: "Example University",
  location: "Example City",
  degree: "Master of Science, Computer Science",
  dates: dates-helper(start-date: "2020", end-date: "2022"),
  gpa: "3.9/4.0",
)
#degree(degree: "Bachelor of Science, Computer Science", dates: dates-helper(start-date: "2017", end-date: "2020"))
#degree(degree: "Exchange semester", dates: "2019")
- Dean's List

#edu(
  institution: "Example College",
  location: "Other City",
  degree: "Associate Degree",
  dates: "2017",
)

== Work Experience

#work(
  company: "Acme Corp",
  location: "Berlin",
  title: "Senior Engineer",
  dates: dates-helper(start-date: "2022", end-date: "Present"),
  company-first: true,
)
- Led the platform team
#role(title: "Software Engineer", dates: dates-helper(start-date: "2019", end-date: "2022"))
- Built the billing service
#role(title: "Intern", dates: "2018")

#work(company: "No Bullets GmbH", location: "Hamburg", title: "Consultant", dates: "2016", company-first: true)
#role(title: "Working Student", dates: "2015")

#work(
  title: "Engineer",
  company: "Single Role Inc",
  location: "Munich",
  dates: dates-helper(start-date: "2016", end-date: "2018"),
)
- A single-role job keeps the default layout
