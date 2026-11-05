# Notes

## Level 1: Lift it up

### Constructor Propagation
3 constructors changed in 3 files:
1. `lib/cart_badge.dart`
2. `lib/books_screen.dart`
3. `lib/main.dart`

### Rebuild Count
7 lines printed in console upon tapping "Add":

```text
BooksScreen build
row Widgets All the Way Down
row Null Safety for Humans
row Constraints Go Down, Sizes Go Up
row The Navigator Is a Stack
row Forms That Validate Themselves
row Put It High, Subscribe Low
```

## Level 4: Scope — select vs watch

### Badge Rebuild Count on pressing '+' 3 times in Cart:
- With `watch`: `badge build` printed **3 times**.
- With `select`: `badge build` printed **0 times**.
