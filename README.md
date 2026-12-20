# Dynamic dispatcher for Isabelle/ML

An Isabelle feature can publish a compiled ML value under a qualified name.
A client declares the name and the type it expects, without importing the
implementation. The declarations may occur in either order or on separate
theory branches. The dispatcher is loaded in Pure, after `ML/ml_antiquotations.ML`.

## Example

A client in a global `ML` block:

```sml
structure Client =
struct
  val get_inc = @{dynamic_feature Example.inc :: \<open>int -> int\<close>};

  fun run thy n =
    (case get_inc thy of
      NONE => n
    | SOME inc => inc n);
end;
```

A provider, possibly in another theory:

```sml
structure Example = struct fun inc (n: int) = n + 1 end;
val _ = Theory.setup @{provide_feature Example.inc};
```

In a theory importing both, `Client.run thy 41` returns `42`. With just
that client it returns `41`. The fallback is the client's choice. To publish
an implementation under a different name, use this **instead** of the
registration above:

```sml
val _ = Theory.setup @{provide_feature Example.inc = My_Adapter.increment};
```

The right-hand side names an ordinary value in a completed structure, not an
expression or a constructor. Quote a symbolic path, for example
`@{provide_feature Example.add = "Int.+"}`. Later shadowing does not redirect a registration.
Distinct registrations of the same public name conflict even if their types
agree. Use a different name for an incompatible interface.

## When work happens

- Put the request in a `val` initializer evaluated once in global theory ML,
  not in a function, a functor body, a proof, or a local theory. Its result is
  a function of type `theory -> (int -> int) option` in this example.
- Specify a closed ML type already visible **before** the ML block. It can
  include records, tables, functions and shared abstract types. A polymorphic
  implementation can be specialized by different requests. A lookup does not
  return a polymorphic type scheme. Standard ML's value restriction applies:
  use `fun enable thy = ... thy` instead of a partial application when building
  a record that also has a polymorphic field.
- When both declarations first meet, the ML compiler checks a fixed application
  of the client's injector to the captured provider. A mismatch is a load error,
  not absence. The provider function is not called by registration.
- Descendants inherit the binding. Separate branches may each connect the same
  pair before merging. Use ordinary theory imports, not `Context.join_thys` to
  bring new declarations together in unfinished forks.
- A lookup uses the supplied theory's table and the client's private tag. It
  does not compile ML, convert arguments or cache function results. Resolve
  once outside a loop and call the returned function normally.

The lookup theory must contain **both** declarations. If the library is
inspecting an older theory, resolve a distribution-wide feature in the library
and pass the actual subject context to the function. In the registration block,
`\<^theory>` denotes the earlier snapshot; use `Context.the_global_context ()`
after registration or resolve in the next block.

## Compatibility

The syntax above requires the patch. A common library that also runs on
stock Isabelle can check for `Dynamic_Dispatcher` once and install the same
request syntax using `Dynamic_Dispatcher.setup_client (Binding.name
"optional_feature")` via `Theory.setup`. Without the dispatcher, the library
must supply its own typed `NONE` expansion. Do not probe individual provider
structures or treat type errors as absence.

## Tests and source

`tests/ROOT` defines two Pure sessions. The second loads the first session's
heap, checks late binding and merging in both import orders, and checks that
the temporary proof context can be collected. `tools/release_build.sh` also builds HOL.

On Poly/ML upgrades, run both sessions against two separately built Pure images:
compile `ML/dynamic_dispatcher.ML` with debugging off in one and on in the other.
The lifetime test varies client debugging only; it cannot change how the injector
factory in Pure was compiled.

The Isabelle sources a version of this package was made from, with this feature
and the ones it is built on, are a tag of isabelle-patched named
`<Isabelle release>/dynamic_dispatcher/<m>`, where `<m>` is the last number of
the package's version. For example, the tag for version `2026.0.1` would be
`Isabelle2026/dynamic_dispatcher/1`.
