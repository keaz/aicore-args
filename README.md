# Command-line arguments for Liyana

Reads the arguments of a program as typed flags and positional arguments, and makes the help text. This is a package for the programming language [Liyana](https://github.com/keaz/aicore).

```toml
[dependencies]
args = { git = "https://github.com/keaz/aicore-args", tag = "v0.1.0" }
```

```liyana
import args;
import std.io;
import std.string;

fn options() -> ArgParser {
    let p = parser("greet", "Print a greeting.");
    let p = flag_bool(p, "loud", "l", "Print in upper case");
    let p = flag_int(p, "times", "n", "How often to greet", 1);
    positional(p, "name", "Who to greet")
}

fn greeting(a: ParsedArgs) -> Result[String, ArgsError] {
    let name = get_positional(a, "name")?;
    let text = string.repeat(f"Hello {name}. ", get_int(a, "times")?);
    Ok(if get_bool(a, "loud")? {
        string.to_upper(text)
    } else {
        text
    })
}

fn main() -> Int effects { env, io } capabilities { env, io } {
    let p = options();
    let done = match parse_env(p) {
        Ok(a) => greeting(a),
        Err(err) => Err(err),
    };
    match done {
        Ok(text) => {
            println_str(text);
            0
        },
        Err(err) => match err.kind {
            HelpRequested => {
                print_str(help_text(p));
                0
            },
            _ => {
                eprint_str(error_text(p, err));
                2
            },
        },
    }
}
```

[examples/cli_flags.liy](examples/cli_flags.liy) is a complete program: `liyana run examples/cli_flags.liy -- -u -n 3 --word ab x y` prints `ABABAB X Y`.

## Declare the arguments

Each function returns a new `ArgParser`.

| Function | What it declares |
| --- | --- |
| `parser(program, about)` | A parser without arguments. `about` is the first paragraph of the help text, or `""` |
| `flag_bool(p, name, short, help)` | A `Bool` flag: `true` when it is given, else `false` |
| `flag_int(p, name, short, help, default_value)` | An `Int` flag with a default |
| `flag_string(p, name, short, help, default_value)` | A `String` flag with a default |
| `required_int(p, name, short, help)` | An `Int` flag that must be given |
| `required_string(p, name, short, help)` | A `String` flag that must be given |
| `positional(p, name, help)` | A positional argument that must be given. The order is the one of the declarations |
| `rest(p, name, help)` | Any number of positional arguments after the declared ones |

`name` is the long name without dashes (`--name`). `short` is one character without the dash (`-s`), or `""` for none. `help` and `h` belong to `--help` and `-h`.

## Read the command line

`parse_env(p)` reads the arguments of the program, and needs the effect and the capability `env`. `parse(p, argv)` reads any list of arguments, without the name of the program. Both return `Result[ParsedArgs, ArgsError]`.

- `--name value`, `--name=value`, `-s value` and `-s=value` set a flag with a value. The next argument is the value also when it starts with `-`, as in `--offset -5`.
- `--name` and `-s` set a `Bool` flag. `--name=true` and `--name=false` do too.
- `--help` and `-h` end the reading with the error `HelpRequested`.
- After `--`, each argument is positional.
- `-` alone, and an argument with `-` and a digit such as `-3`, are positional.
- Short flags do not combine: `-ab` is an unknown flag.
- A flag that is given twice has its last value.

## Read the values

| Function | Result |
| --- | --- |
| `get_bool(a, name)`, `get_int(a, name)`, `get_string(a, name)` | The value of a flag, or its default |
| `get_positional(a, name)` | The value of a positional argument |
| `rest_values(a)` | The positional arguments after the declared ones, as `Vec[String]` |
| `is_given(a, name)` | Whether the flag was on the command line |

The first two rows return a `Result`. It is an error only when the program asks for something that it did not declare.

## Errors

`ArgsError` has the `kind`, the `name` of the flag or argument, the wrong `value` (or `""`), and a `message` in one line for the user.

| `ArgsErrorKind` | Cause |
| --- | --- |
| `HelpRequested` | `--help` or `-h` |
| `UnknownFlag` | A flag without a declaration. `name` is the argument as the user wrote it |
| `MissingValue` | A flag that needs a value is the last argument |
| `InvalidValue` | `--n=abc` for an `Int` flag, or something other than `true` and `false` for a `Bool` flag |
| `MissingRequired` | A flag or an argument that must be given is not there |
| `UnexpectedArgument` | More positional arguments than declared, and no `rest` |
| `InvalidDeclaration` | An empty name, a name or short name that is there twice, a short name with more than one character, or `help` or `h` |
| `UndeclaredName` | The program reads a name that it did not declare |
| `WrongKind` | The program reads a flag with the function of another type |

`help_text(p)` is the help text, `usage_line(p)` is its first line, and `error_text(p, err)` is the text for an error: the message, the usage line, and a line that names `--help`. For `HelpRequested` it is the help text.

```text
usage: cli_flags [options] [extra...]

Repeat a word, optionally in upper case.

arguments:
  [extra...]           More words to append

options:
  -u, --upper          Print in upper case
  -n, --times <int>    How often to repeat the word (default: 2)
  -w, --word <string>  The word to repeat (default: "hi")
  -h, --help           Print this help
```

## Limits

- A flag is a `Bool`, an `Int` or a `String`. For another type, use a `String` flag and read its text.
- A flag has one value. For a list, use `rest`.
- There are no commands inside of a program, as in `git add`. For them, use the first positional argument.

## Work on the package

`./ci.sh` checks the format, the types, the tests, the example and the memory. `LIYANA=<path> ./ci.sh` uses another compiler.

- The package is written in Liyana. It has no intrinsic function and no C code.
- When it needs something that only the compiler or `std` can give, the general feature gets an issue in the compiler repository.

## License

Apache License 2.0 ([LICENSE-APACHE](LICENSE-APACHE)) or MIT license ([LICENSE-MIT](LICENSE-MIT)), as you choose.
