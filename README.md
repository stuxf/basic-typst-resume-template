# Basic Resume with photo

<div align="center">Version 0.2.10</div>

This is a template for a simple resume with an optional photo. The original template is taken from [stuxf](https://github.com/stuxf/basic-typst-resume-template) which in turn has taken inspiration from [Jake's Resume](https://github.com/jakegut/resume) and [guided-resume-starter-cgc](https://typst.app/universe/package/guided-resume-starter-cgc/). I hope this template can be useful to others as well.

This fork adds the option for a photo. Additionally, it contains [PR#40](https://github.com/stuxf/basic-typst-resume-template/pull/40) fixing the em dashes in the dates.

Install this fork locally by running `just install`, then import it as `@local/basic-resume:0.2.10` instead of `@preview/basic-resume:0.2.10`. The official package from Typst Universe stays untouched.

## Sample Resume

![Example resume rendered from the starter template](./example-resume.svg)

Also available as [PDF](./example-resume.pdf).

## Quick Start

A barebones resume looks like this, which you can use to get started.

```typst
#import "@preview/basic-resume:0.2.10": *

// Put your personal information here, replacing mine
#let name = "Stephen Xu"
#let location = "San Diego, CA"
#let email = "stxu@hmc.edu"
#let github = "github.com/stuxf"
#let linkedin = "linkedin.com/in/stuxf"
#let phone = "+1 (xxx) xxx-xxxx"
#let personal-site = "stuxf.dev"

#show: resume.with(
  author: name,
  // All the lines below are optional.
  // For example, if you want to to hide your phone number:
  // feel free to comment those lines out and they will not show.
  location: location,
  email: email,
  github: github,
  linkedin: linkedin,
  phone: phone,
  personal-site: personal-site,
  accent-color: "#26428b",
  link-color: "#26428b",
  font: "New Computer Modern",
  paper: "us-letter",
  author-position: left,
  personal-info-position: left,
  // Uncomment the lines below for a European-style CV header: your name,
  // job title and contact info on the left, with a circular profile photo
  // on the right.
  // jobtitle: "Software Engineer",
  // header: "vertical",
  // profile-image: read("profile.jpg", encoding: none),
)

/*
* Lines that start with == are formatted into section headings
* You can use the specific formatting functions if needed
* The following formatting functions are listed below
* #edu(dates: "", degree: "", gpa: "", institution: "", location: "")
* #degree(dates: "", degree: "", gpa: "") for a further degree, directly below an edu
* #work(company: "", dates: "", location: "", title: "", company-first: false)
* #role(dates: "", title: "") for a further role, below a company-first work
* #project(dates: "", name: "", role: "", url: "")
* #extracurriculars(activity: "", dates: "")
* There are also the following generic functions that don't apply any formatting
* #generic-two-by-two(top-left: "", top-right: "", bottom-left: "", bottom-right: "")
* #generic-one-by-two(left: "", right: "")
*/
== Education

#edu(
  institution: "Harvey Mudd College",
  location: "Claremont, CA",
  dates: dates-helper(start-date: "Aug 2023", end-date: "May 2027"),
  degree: "Bachelor's of Science, Computer Science and Mathematics",
)
- Cumulative GPA: 4.0\/4.0 | Dean's List, Harvey S. Mudd Merit Scholarship, National Merit Scholarship
- Relevant Coursework: Data Structures, Program Development, Microprocessors, Abstract Algebra I: Groups and Rings, Linear Algebra, Discrete Mathematics, Multivariable & Single Variable Calculus, Principles and Practice of Comp Sci

== Work Experience

#work(
  title: "Subatomic Shepherd and Caffeine Connoisseur",
  location: "Atomville, CA",
  company: "Microscopic Circus, Schrodinger's University",
  dates: dates-helper(start-date: "May 2024", end-date: "Present"),
)
- more bullet points go here

// ... more headers and stuff below
```

## Several Degrees or Roles at One Place

Further degrees at the same institution go on extra lines below `edu`. Write each
`degree` directly below the `edu` or the previous `degree`, with no blank line in
between; bullets for the institution follow the last one.

```typst
#edu(
  institution: "Example University",
  location: "Example City",
  degree: "Master of Science, Computer Science",
  dates: dates-helper(start-date: "2020", end-date: "2022"),
)
#degree(degree: "Bachelor of Science, Computer Science", dates: dates-helper(start-date: "2017", end-date: "2020"))
- Dean's List
```

For several roles at one employer, `company-first: true` puts the company on top,
and each further `role` gets its own title, dates and bullets.

```typst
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
```

## Profile Photo Header

Setting `header: "vertical"` switches to a two-column header — name, job
title and contact info on the left, with a circular profile photo on the
right.

```typst
#show: resume.with(
  author: name,
  jobtitle: "Software Engineer",
  header: "vertical",
  profile-image: read("profile.jpg", encoding: none),
  // ... the rest of your options
)
```

`profile-image` defaults to `none` (no photo), and is only valid together
with `header: "vertical"`.

![Example resume with the vertical header and a profile photo](./example-resume-photo.svg)
