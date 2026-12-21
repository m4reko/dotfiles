---
name: gleam-conventions
description: This skill should be used for essentially any Gleam work: writing, reviewing, or refactoring `.gleam` code, and any design, structure, or naming decision in a Gleam project. Load it before laying out `src/`, splitting or merging a module, naming a module, function, or type, shaping an error type or a record, choosing `Result` over `Option`, deciding whether a field should be a `Bool` or a named type, designing a library's public API or an API client, writing FFI bindings, or using `panic` / `let assert`. Treat a plain review request ("does this look right?", "is this idiomatic?", "anything you'd change before I merge?") on Gleam code as a trigger — the user does not need to say "convention", "style", or "idiomatic". Not for compiler errors, build and dependency tooling, `gleam format` configuration, stdlib API lookups, or other languages. Supplies the official Gleam conventions, patterns, and anti-patterns.
allowed-tools: Read, Glob, Grep, Edit, Write, Bash(grep:*), Bash(rg:*), Bash(gleam:*)
---

The official Gleam guide's rules, from <https://gleam.run/documentation/conventions-patterns-and-anti-patterns/>. **Conventions and anti-patterns hold always. Patterns are judgement calls** — apply them where they help. Section headings below match the guide's, so a finding can cite the rule by name.

Most of this you will follow by instinct. Four rules do not come naturally and account for most real violations — they are marked **▸ trap** below:

- **Module fragmentation.** The pull toward `types.gleam` / `utils.gleam` / `controllers/` / `services/` is strong and wrong. The Gleam guide names it as the characteristic failure of AI-written Gleam.
- **Building I/O into a package.** An API client that sends its own requests is pinned to one target and one HTTP library.
- **Error variants named after the dependency that failed** rather than the thing that went wrong.
- **`Bool` fields** standing in for a state that deserves a name.

Read those four closely. Skim the rest.

## Conventions — always

The compiler already enforces `snake_case` for variables, constants, and functions and `PascalCase` for types and variants; these are the conventions it cannot enforce.

**Qualify imports.** Import the module, not its functions or constants. The qualifier tells a reader where a name comes from without scrolling, and stops two modules' `map` or `new` colliding. `import gleam/list` then `list.reverse`, never `import gleam/list.{reverse}`. Types and record constructors may be unqualified where it reads better: `import app/identifier.{type Identifier}`.

**Annotate every module function** — arguments and return type, private ones included.

**`Result` for anything fallible — never `Option`, never a panic.** Gleam uses `Result` for all fallibility; `Option` is for a value legitimately absent by design. Mixing them forces conversion boilerplate at every boundary. When the failure has nothing to say, the error type is `Nil`.

```gleam
// Good
pub fn first(list: List(a)) -> Result(a, Nil) {
  case list {
    [item, ..] -> Ok(item)
    _ -> Error(Nil)
  }
}
```

**Singular module names.** `app/user`, not `app/users` — every segment, so `app/payment/invoice`.

**Acronyms are one word.** `json`/`Json`. A type named `JSON` generates BEAM code called `j_s_o_n`.

**Name conversions `x_to_y`** — `json_to_string`, not `json_into_string`, `json_as_string`, or `string_of_json`. Drop the prefix when the module already says it, since callers write the qualifier anyway:

```gleam
// In src/my_app/identifier.gleam — callers write identifier.to_string(id)
pub fn to_string(id: Identifier) -> String     // Good
pub fn identifier_to_string(id: Identifier)    // Bad
```

Name the format or the operation where there is one: `date_to_rfc3339` over `date_to_string`, `round` over `float_to_int`.

**Name fallible functions for the domain** — `parse_json`, `enqueue`. `try_` is for a result-returning, early-returning variant of an existing function when no better domain name exists: `try_map`, never `monadic_bind`.

**Use the core libraries** and do not reimplement them: `gleam_stdlib`, `gleam_time`, `gleam_json`, `gleam_http`, `gleam_erlang`, `gleam_otp`, `gleam_javascript`. No hand-rolled timestamp type when `gleam_time` has `Timestamp`.

**Tool config goes in `gleam.toml`** under `tools.$TOOL_NAME` — never `my-tool.toml` or `config/my-tool.yaml`. Dynamic config comes from environment variables or CLI arguments.

**Source directories.** `src` is the package itself and may import only `dependencies` and `src/`. `test` and `dev` may import anything; `dev` is for generators and helper scripts.

## Patterns — when they help

### Design descriptive errors ▸ trap

Each variant names a *business-domain* failure and carries what a debugger or an error message needs. A lower-level error becomes a field, never the variant itself — a caller wants to know the note could not be read, not that `simplifile` was involved.

```gleam
// Good
pub type NoteBookError {
  NoteAlreadyExists(path: String)
  NoteCouldNotBeCreated(path: String, reason: simplifile.FileError)
  NoteInvalidFrontmatter(path: String, reason: tom.ParseError)
}

// Bad: no detail — tells whoever reads the log nothing
pub type NotesError {
  NoteAlreadyExists
  NoteCouldNotBeCreated
}

// Bad: designed around dependencies, not the domain
pub type NotesError {
  FileError(path: String, reason: simplifile.FileError)
  TomlError(path: String, reason: tom.ParseError)
}
```

The dependency-shaped version also leaks your library choices into your public API, so swapping `simplifile` becomes a breaking change.

### Replace bools with custom types ▸ trap

`Bool` carries no meaning without context, is interchangeable with every unrelated bool in scope, and cannot grow a third state without a refactor — and two bools give four states, three give eight.

```gleam
// Bad
pub type SchoolPerson { SchoolPerson(name: String, is_student: Bool) }

// Good
pub type SchoolPerson { SchoolPerson(name: String, role: Role) }

pub type Role {
  Student
  Teacher
}
```

### Make invalid states impossible

Encode the business rules in the type so illegal data cannot be constructed. Watch for two `Option` fields that are always set together, or a field that restates what another field already determines.

```gleam
// Bad — permits Visitor(id: Some(123), email: None)
pub type Visitor {
  Visitor(id: Option(Int), email: Option(String))
}

// Good
pub type Visitor {
  LoggedInUser(id: Int, email: String)
  Guest
}
```

### The sans-io pattern ▸ trap

Give each API action two functions: one building a `Request`, one parsing a `Response`. The caller owns sending.

```gleam
pub fn create_user_request(name: String) -> Request(String)

pub fn create_user_response(response: Response(String)) -> Result(User, ApiError) {
  case response.status {
    201 -> Ok(User(name: response.body))
    409 -> Error(UserNameAlreadyInUse)
    429 -> Error(RateLimitWasHit)
    code -> Error(GotUnexpectedResponse(code, response.body))
  }
}
```

The temptation is to add "one convenience function" that sends the request itself. Doing so imports an HTTP client into the package, and that single import decides three things for every user: which client they use, that they cannot add their own retries or rate limiting, and — because one target's client returns a promise and the other does not — that the package now works on Erlang or JavaScript but not both. The client's error type leaking into your public error type makes it permanent.

Taking an HTTP-sending function as an argument is *not* this pattern; it has the same target problem.

### The builder pattern

For records with several optional fields. Required fields are arguments to `new`; each builder takes the record and returns an updated one. Make the type opaque when validation demands the builders be used.

```gleam
button.new(text: "Continue") |> button.colour("green") |> button.large |> button.to_html
```

```gleam
pub fn new(text text: String) -> Button {
  Button(text:, colour: "pink", classes: set.new())
}

pub fn colour(button: Button, value: String) -> Button {
  Button(..button, colour: value)
}

pub fn large(button: Button) -> Button {
  let classes = button.classes |> set.delete("small") |> set.insert("large")
  Button(..button, classes:)
}
```

A builder need not just set a field from its argument: it can run any logic, as `large` does. Convenience builders for common uses are welcome, and when the type is not opaque, users who need full control can construct the record directly.

### Comment liberally

The Gleam guide asks for comments explaining both *what* and *why* — valuable for unfamiliar readers, and when a bug means the code and the author's intent have diverged. Comments do not excuse unclear code, and clear code does not make comments worthless.

> A project's own CLAUDE.md may restrict comments to *why*-only. Project instructions win.

## Anti-patterns — never

### Fragmented modules ▸ trap

**Do not split a module until it hurts, and a large module is not what hurts.** A few hundred lines in one domain module is the intended shape, not a problem to fix.

Splitting early costs more than it saves: the API spreads across modules that each need boilerplate to use, internals must be made public for the neighbouring module to reach them, and the same concept grows a near-duplicate type or function in two places. Design boundaries around the business domain and the API its users want.

```gleam
// Bad
import my_library/client
import my_library/config
import my_library/decode
import my_library/error
import my_library/parser
import my_library/types

// Good
import my_library
```

The diagnostic: import cycles, or needing several imports to do one simple thing, mean code that should be one module was split. The guide points to Evan Czaplicki's talk *The life of a file* for the reasoning.

This applies with full force when *proposing* a structure, not only when writing one — a recommendation of `router` + `web/thing` + `thing` + `thing/store` per domain is this anti-pattern, however tidy the diagram looks.

### Grouping by design pattern ▸ trap

Boundaries follow the business domain, never a technical kind or an abstract construct. `types.gleam`, `constants.gleam`, `utils.gleam` and `errors.gleam` are kind grouping: each type belongs in the module that owns its behaviour, each constant next to its only user.

```gleam
// Bad: kind grouping          // Bad: design pattern grouping
import app/constants           import app/controllers/user_controller
import app/types               import app/services/user_service
import app/utilities           import app/views/user_view

// Bad: category theory grouping    // Good: business domain grouping
import app/functors                 import app/stock
import app/monads                   import app/billing
```

### Panicking in libraries

No `panic`, no `let assert`. A library cannot know its calling context, so it can never know that panicking is acceptable; panicking takes error handling away from the user. The guide does not mention doc comments, but the rule applies to them too — a `let assert Ok(x) = library.thing()` in a usage example teaches every reader to panic on your result. Show `use x <- result.try(...)` instead.

The sole exception is a library *about* OTP, where a well-designed supervision tree provides non-local handling. Application code may panic at the top level, handling a result.

### Match all variants

A final `_ ->` disables exhaustiveness checking for variants added later, so the compiler stops telling you where to update and a new variant silently takes the fallback branch. Match every variant you own.

```gleam
// Bad: assumes every future variant is a teacher
case role {
  Student -> handle_student()
  _ -> handle_teacher()
}
```

### Check-then-assert

Never check a value's state and then assert it — pattern match or use `result` combinators, so the type system guarantees the check and the use cannot drift apart.

```gleam
// Bad
case result.is_ok(data) { True -> { let assert Ok(value) = data ... } }

// Bad, same mistake with `use`
use <- bool.guard(when: result.is_error(data), return: data)
let assert Ok(value) = data

// Good
case data {
  Ok(value) -> process(value)
  Error(e) -> Error(e)
}

// Good
data |> result.try(process)

// Good
use value <- result.try(data)
```

### Global namespace pollution

BEAM's module namespace is flat, so two packages defining the same module name will not compile together. Put every module inside a directory named for the package: `src/my_package.gleam` plus `src/my_package/`, never modules sitting at the top level beside it.

### Namespace trespassing

Never place your modules under another package's directory — not even a package built for it. `src/lustre/` belongs to `lustre`, whose maintainers may reuse it.

### Abbreviations

Write names in full: `capacity` not `cap`, `offset` not `off`, `process_data(session)` not `proc_dat(ss)`.

### Using dynamic with FFI

Never use `Dynamic` for an FFI argument or return value that Gleam cannot type: it accepts *any* value, which is wrong and produces runtime errors. Declare an external type naming exactly what is expected: `pub type Buffer` then `pub fn byte_size(data: Buffer) -> Int`.

### Category theory overuse

Gleam has neither the ergonomics nor the optimisations to make category-theory abstractions cheap, and they add cognitive load against Gleam's concrete style. Solve specific problems with specific solutions — `int.sum(costs)`, not a `Monoid` and a `Catamorphism`.

## Reviewing and fixing

### What to scan for

Ordered by how often it is actually wrong, not by severity:

1. Modules split by technical kind, or split at all without need — including in structures you *propose*
2. A package that sends its own HTTP requests, or leaks a client's error type
3. Error variants with no domain detail, or named after the dependency that failed
4. `Bool` fields that want a named type; `Option` pairs that want variants
5. `panic` / `let assert` in library code or in doc examples
6. `_ ->` catch-alls over types you own
7. `Option` returned from a fallible function
8. Unqualified function imports, missing annotations, abbreviations, plural module names

### Fix or propose?

The split follows the structure of this guide, because the two carry very different risk.

**Conventions and anti-patterns: just fix them.** Mechanical, local, no design judgement to defer to — nobody meant to write `import gleam/list.{map}`. Qualify the import, add the annotation, expand `cnt` to `count`, replace the catch-all. Make the edit and mention it.

**Patterns: propose, don't impose.** Collapsing `Option` fields into variants, merging modules, restructuring an error type, converting to sans-io — these change the design, and the author may have context you don't. Raise it with the reasoning and let them decide, unless fixing it *is* the task.

Some fixes reach past the file in front of you: renaming a public function, changing `Option` to `Result`, splitting or merging modules. Update the call sites in the same change, or say plainly that you haven't.

### Scope and reporting

Fix what you find in code you are already changing; a convention sweep across untouched files buries the real change in noise — offer it as separate work.

Afterwards run `gleam format`, then `gleam build`, and report the outcome; type changes tend to surface errors elsewhere.

Report each fix as `file:line`, the rule, and what changed. Do not record it in a code comment — the rule belongs in the review, not annotated onto the source, where it reads as noise to everyone who opens the file later.
