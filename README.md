# pURI

a toy URI parser written using megaparsec, using this
[tutorial](https://markkarpov.com/tutorial/megaparsec.html).


The goal is to parse URIs of the form
`scheme:[//[user:password@]host[:port]][/]path[?query][#fragment]`.

## theory

A monadic parser combinator is a theoretical framework for writing _parsers_,
which operate on input streams of _tokens_ and parse them for certain semantic
meaning. In their simplest incarnation, parser combinators are a composable
replacement for regular expressions that are far easier to reason about. At the
extreme end, they can be used to implement full parsers for [non-Regular
grammars](https://en.wikipedia.org/wiki/Chomsky_hierarchy) like programming
languages and lambda calculi.
