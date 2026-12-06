# Gleamings

*Functional Programming on the BEAM, One Project at a Time*

This book teaches [Gleam](https://gleam.run), a friendly, statically typed
functional language that runs on the Erlang virtual machine (the BEAM) and on
JavaScript. It is written for people who **already know how to program**,
probably in Python, maybe with some R and the Tidyverse, and who want to learn
two things at once:

1. how to *think* functionally: immutable data, functions as values,
   pattern matching, errors as values, recursion instead of loops;
2. how to build the kind of software the BEAM was made for: concurrent,
   fault-tolerant systems that keep running when parts of them fail.

You will write a guessing game in Chapter 2, a command-line data tool in
Chapter 11, and a concurrent JSON web service with crash-proof state in
Chapter 17. In between, every chapter ends with exercises you solve in your
editor and check with one command:

```console
$ ./gleamings
```

Every listing in this book was compiled and tested with **Gleam 1.19** on
**Erlang/OTP 29**, using `gleam_stdlib` 1.3, `gleam_erlang` 1.3, `gleam_otp`
1.3, `wisp` 2.2 and `mist` 6.0.

> To read this book offline at any time, run `./gleamings book` from the
> repository root.
