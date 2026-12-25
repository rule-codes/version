# version

Use this package to compare, constrain, bump, parse or print version numbers.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/version", branch: "main")`
- `.product(name: "Version", package: "version")`
- `.product(name: "Version Calendar", package: "version")`, which needs `traits: ["Calendar"]` on the `.package` line
- `.product(name: "Version Carrier", package: "version")`, which needs `traits: ["Carrier"]` on the `.package` line

SwiftPM knows a package by the last part of its address, so an app that takes this package, directly or through another, and also wants mxcl/version must take mxcl/version as a copy or fork under another name and give its `Version` module an alias with `moduleAliases`.

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Version` (library)
- `Version Calendar` (library)
- `Version Carrier` (library)

## Traits

- `Carrier`
- `Calendar`
- `Parser`
- `Serializer`
- `Bytes`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Version

- `Version` (enum)
- `Version.Opaque` (struct)
- `Version.Range` (struct)
- `Version.Range.Bound` (enum)
- `Version.Semantic` (struct)
- `Version.Semantic.Bumped` (struct)
- `Version.Semantic.Identifier` (enum)
- `Version.Semantic.Identifier.Number` (struct)
- `Version.Semantic.Major` (enum)
- `Version.Semantic.Major.Value` (typealias)
- `Version.Semantic.Minor` (enum)
- `Version.Semantic.Minor.Value` (typealias)
- `Version.Semantic.Parser` (struct)
- `Version.Semantic.Parser.Error` (enum)
- `Version.Semantic.Parser.Failure` (typealias)
- `Version.Semantic.Parser.Output` (typealias)
- `Version.Semantic.Patch` (enum)
- `Version.Semantic.Patch.Value` (typealias)
- `Version.Semantic.Phase` (enum)
- `Version.Semantic.Serializer` (struct)
- `Version.Semantic.Serializer.Failure` (typealias)
- `Version.Semantic.Serializer.Output` (typealias)
- `Version.Set` (enum)
- `Version.Tools` (struct)
- `Version.Tools.Major` (enum)
- `Version.Tools.Major.Value` (typealias)
- `Version.Tools.Minor` (enum)
- `Version.Tools.Minor.Value` (typealias)
- `Version.Tools.Parser` (struct)
- `Version.Tools.Parser.Error` (enum)
- `Version.Tools.Parser.Failure` (typealias)
- `Version.Tools.Parser.Output` (typealias)
- `Version.Tools.Patch` (enum)
- `Version.Tools.Patch.Value` (typealias)
- `Version.Tools.Serializer` (struct)
- `Version.Tools.Serializer.Failure` (typealias)
- `Version.Tools.Serializer.Output` (typealias)

### Version_Calendar

- `Version.Calendar` (enum)
- `Version.Calendar.Error` (enum)
- `Version.Calendar.Micro` (enum)
- `Version.Calendar.Micro.Value` (typealias)
- `Version.Calendar.Parser` (struct)
- `Version.Calendar.Parser.Body` (typealias)
- `Version.Calendar.Parser.Failure` (typealias)
- `Version.Calendar.Parser.Output` (typealias)
- `Version.Calendar.Serializer` (struct)
- `Version.Calendar.Serializer.Failure` (typealias)
- `Version.Calendar.Serializer.Output` (typealias)

### Version_Carrier

- `Version.Calendar.Underlying` (typealias)
- `Version.Semantic.Underlying` (typealias)
- `Version.Tools.Underlying` (typealias)
