# Program runs: `executed_lines`

When `bin/run-program.sh` runs a program built by `bin/build-program.sh`, the caller is told each line of `Main.groovy` as it runs.
A caller can use the lines to play the run back one line at a time.

## The events

An event is one line on the calls pipe, made of fields separated by tabs.
The first field is `@` and the event's name.
An event gets no reply.
Calls and events share one pipe, so the caller reads them in the order they happened.

| Event | Fields | When |
|---|---|---|
| `@line_started` | The line | Before each line of `Main.groovy` runs |
| `@variable_changed` | The line that made the change, the variable's name, its value | Once for each local variable or parameter that a line changed |
| `@lines_stopped` | The line | After 10,000 `@line_started` events |

- Inside a field, a tab is written `\t`, a new line `\n`, a carriage return `\r` and a backslash `\\`.
- The changes a line made are sent before the next `@line_started` of the same function call, or before the function returns.
  So a change made by a function's last line arrives before the function returns.
- If a line calls a function and then sets a variable from the result, the change arrives after the called function's lines, and it names the calling line.
- A function's parameters are sent as changes on the function's first line, straight after its `@line_started`.
  The parameter of a closure, such as `it`, is sent on the closure's first line each time it runs.
- No event carries a depth.
- Each value is text, cut at 100 characters.
  A string shows as `"maze"`, a list as `[1, 2]`, a map as `{a=1}` (Java's form, where `println` would show `[a:1]`), and a closure as `<lambda>`.
  An object of the student's own class with no `toString` shows its fields, as `Robot { position = 3 }`.
- After `@lines_stopped` the program carries on with no more line or variable events, and its calls still reach the caller.

For example, `program-tests/lines/Main.groovy` sends the lines in `program-tests/lines/expected_calls.txt`.
In this part of it, line 17 is `def total = walk(2)`, and lines 4 to 9 are `walk`:

```
@line_started	17
@line_started	4
@variable_changed	4	count	2
@variable_changed	4	moved	0
@line_started	5
@variable_changed	5	i	0
@line_started	6
program_started	0
move	6
@line_started	7
@variable_changed	7	moved	1
...
@line_started	9
@variable_changed	17	total	2
```

## How it works

`bin/build-program.sh` compiles the program, then runs the rewriter in `line-trace.jar` on the classes from `Main.groovy`, which inserts the calls that report each line.
`bin/run-program.sh` puts the jar on the classpath, because the rewritten classes call it.
[line-trace/README.md](../../line-trace/README.md) says how the rewriter works.
The Dockerfile builds the jar from `line-trace/` in a stage of its own.

## What it leaves out

- Only `Main.groovy` is traced.
  Other files run untraced.
- A field or a property is not a local variable, so a method that changes one shows no change on that line.
  The change shows on the caller's line if the caller holds the object in a variable.
- A variable in the script with no `def` or type, such as `total = 0`, is kept in the script's binding and never shows.
- A closure changes a variable it shares with the code around it without the change showing on the closure's line.
  The change shows on the line that called the closure, such as the line of `2.times { ... }`.
- A variable that goes out of scope on the line that sets it, such as one declared on the last line of a block, isn't sent.
- The closing `}` of a method can run as a line of its own.
- Several statements on one line make one `@line_started`.
- A variable with a name that starts with `_` is left out, and so are the compiler's own variables, which have a `$` in their names.
- Events from two threads would mix.
  This has not been tried.

## What it costs

These were measured in the image on a Mac, so they vary from run to run.

- The rewriter adds about 0.09 seconds to the build, on top of about 0.8 seconds for the compiler.
- A short program runs about 0.02 seconds slower.
- A full trace of 10,000 lines adds about 0.05 seconds.
