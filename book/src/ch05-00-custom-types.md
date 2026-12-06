# Custom Types and Pattern Matching

So far you've used the built-in types: Int, Float, String, Bool, lists,
and tuples. Real programs are about books, orders, shapes, users, and
commands, and they need types that say so.

In Python you'd reach for a class, a `@dataclass`, an `Enum`, a `NamedTuple`,
a `TypedDict`, or just a dict and hope. Gleam has **one** construct that
covers all of those: the **custom type**. It comes in two flavours that
combine freely:

- a **record** groups several named fields into one value ("a book *has* a
  title *and* an author *and* a year");
- a type with several **variants** is one of a fixed set of alternatives
  ("a shape *is* a circle *or* a rectangle").

And the way you *use* custom types is **pattern matching** with `case`,
which the compiler checks for completeness. That combination is the most
important idea in this book. If you take one technique back to Python, take
this one.

- [Records](ch05-01-records.md)
- [Variants: Types with Alternatives](ch05-02-variants.md)
- [Making Illegal States Unrepresentable](ch05-03-illegal-states.md)

All of the code in this chapter lives in `listings/ch05/custom_types`.
