# Language reference

Every word in the system: **158** of them. New to it? Read
[`GETTING-STARTED.md`](GETTING-STARTED.md) first — this is the reference,
not the introduction.

## Reading this

A stack comment says what a word takes and what it leaves, with the top of
the stack on the **right**:

```
*  ( n1 n2 -- n )        takes two numbers, leaves one
DUP  ( n -- n n )        takes one, leaves two
.    ( n -- )            takes one, leaves none
```

| Letter | Means |
|---|---|
| `n` | signed 16-bit number, −32768 to 32767 |
| `u` | unsigned 16-bit number, 0 to 65535 |
| `d` | signed 32-bit number — **two cells**, high on top |
| `b` | byte |
| `c` | character |
| `f` | flag: 0 is false, 1 is true |
| `addr` | an address |

Words marked **I** are *immediate*: they run while the compiler is
compiling, instead of being compiled into the definition.

**Where each word lives**, shown in the `In` column, and it matters:

| | |
|---|---|
| **K** | The kernel. Always there. |
| **W** | `FORTH.WORDS`, a text file read at boot. There after booting the disk, and written in FORTH — you can read it, and change it. |
| **G** | The graphics module. **Needs `1 GREN` first.** |
| **S** | The sound module. **Needs `1 SREN` first.** |

Numbers are 16-bit. Arithmetic wraps rather than reporting overflow, and
the stack holds 256 cells.

---

## 1. The stack

| Word | In | Stack | |
|---|---|---|---|
| `DUP` | K | `( n -- n n )` | Copy the top. |
| `DROP` | K | `( n -- )` | Throw the top away. |
| `SWAP` | K | `( a b -- b a )` | Exchange the top two. |
| `OVER` | K | `( a b -- a b a )` | Copy the second item over the top. |
| `ROT` | K | `( a b c -- b c a )` | Bring the third item to the top. |
| `-ROT` | W | `( a b c -- c a b )` | The other way. `ROT ROT`. |
| `NIP` | W | `( a b -- b )` | Drop the second item. `SWAP DROP`. |
| `TUCK` | W | `( a b -- b a b )` | Copy the top under the second. |
| `?DUP` | W | `( n -- n n )` or `( 0 -- 0 )` | Copy the top **only if it is not zero**. The guard in front of every `DO` loop that might run zero times. |
| `2DUP` | W | `( a b -- a b a b )` | |
| `2DROP` | W | `( a b -- )` | |
| `DEPTH` | W | `( -- n )` | How many items are on the stack. |
| `.S` | W | `( -- )` | Print the whole stack without disturbing it. **The first thing to try when something is wrong.** |

There is no return stack access — see [section 14](#14-what-is-not-here).

## 2. Arithmetic

| Word | In | Stack | |
|---|---|---|---|
| `+` | K | `( n1 n2 -- n )` | |
| `-` | K | `( n1 n2 -- n )` | `n1 - n2`. |
| `*` | K | `( n1 n2 -- n )` | Low 16 bits of the product. |
| `/MOD` | K | `( n1 n2 -- rem quot )` | Signed divide, both results. The only division primitive. |
| `/` | W | `( n1 n2 -- quot )` | `/MOD NIP` |
| `MOD` | W | `( n1 n2 -- rem )` | `/MOD DROP` |
| `*/MOD` | K | `( n1 n2 n3 -- rem quot )` | `n1*n2/n3` **through a 32-bit intermediate**, so the multiply cannot overflow. |
| `*/` | W | `( n1 n2 n3 -- n )` | The same, quotient only. **This is how you scale accurately in 16 bits** — `355 113 */` multiplies by π to five figures. |
| `1+` `1-` `2+` `2-` | W | `( n -- n )` | Add or subtract 1 or 2. |
| `2*` | W | `( n -- n )` | Double. `DUP +`. |
| `2/` | W | `( n -- n )` | Halve. |
| `NEGATE` | W | `( n -- -n )` | |
| `ABS` | W | `( n -- u )` | |
| `MIN` `MAX` | W | `( n1 n2 -- n )` | |
| `SQUARE` | W | `( n -- n )` | `DUP *` |
| `CUBE` | W | `( n -- n )` | |

**32-bit.** A double occupies two cells, high cell on top.

| Word | In | Stack | |
|---|---|---|---|
| `M*` | K | `( n1 n2 -- d )` | Signed 16 × 16 → 32. |
| `U*` | K | `( u1 u2 -- ud )` | Unsigned 16 × 16 → 32. |
| `D+` | K | `( d1 d2 -- d )` | |
| `DNEGATE` | K | `( d -- -d )` | |
| `D=` | W | `( d1 d2 -- f )` | |
| `D<` | W | `( d1 d2 -- f )` | Signed. |

You cannot *type* a 32-bit number — there is no `123456.` input. Build one
with `M*` or `U*`.

## 3. Comparison and logic

| Word | In | Stack | |
|---|---|---|---|
| `=` | K | `( n1 n2 -- f )` | |
| `<` | K | `( n1 n2 -- f )` | **Signed.** |
| `>` | W | `( n1 n2 -- f )` | `SWAP <` |
| `U<` | W | `( u1 u2 -- f )` | **Unsigned** less-than. Use this for addresses — the dictionary lives above `$7FFF`, where signed comparison gets it backwards. |
| `0=` | K | `( n -- f )` | True if zero. Also serves as logical NOT. |
| `0<` `0>` | W | `( n -- f )` | Negative / positive. |
| `<>` | W | `( n1 n2 -- f )` | `= 0=` |
| `AND` `OR` `XOR` | K | `( n1 n2 -- n )` | **Bitwise**, not logical. With flags of 0 and 1 they behave logically too. |
| `TRUE` `FALSE` | W | `( -- f )` | 1 and 0. |

## 4. Numbers in and out

| Word | In | Stack | |
|---|---|---|---|
| `.` | K | `( n -- )` | Print signed, in the current base, one trailing space. |
| `U.` | K | `( u -- )` | Print unsigned. **Needed for any address above `$7FFF`** — `HERE .` prints a negative number, and that is not a fault. |
| `H.` | K | `( n -- )` | Print as four hex digits, whatever the base. |
| `D.` | K | `( d -- )` | Print a signed 32-bit number. |
| `UD.` | K | `( ud -- )` | Print an unsigned 32-bit number. |
| `.R` | W | `( n width -- )` | Print right-aligned in a field, for columns. |
| `DECIMAL` | K | `( -- )` | Base 10. |
| `HEX` | K | `( -- )` | Base 16. |
| `BASE` | W | `( -- addr )` | The base itself, one byte. `8 BASE C!` gives octal, `2 BASE C!` binary. `BASE C@` reads it. |

The base governs **input as well as output**. In hex, `255` is a hex
number — and `65535` typed in hex overflows a cell.

## 5. Memory

| Word | In | Stack | |
|---|---|---|---|
| `@` | K | `( addr -- n )` | Fetch a cell (two bytes). |
| `!` | K | `( n addr -- )` | Store a cell. |
| `C@` | K | `( addr -- b )` | Fetch a byte. |
| `C!` | K | `( b addr -- )` | Store a byte. |
| `+!` | W | `( n addr -- )` | Add to the cell at `addr`. |
| `ON` `OFF` | W | `( addr -- )` | Store 1 or 0. |
| `FILL` | W | `( addr n b -- )` | Set `n` bytes to `b`. |
| `ERASE` | W | `( addr n -- )` | `0 FILL` |
| `CMOVE` | W | `( from to n -- )` | Copy `n` bytes, **forwards** — an overlapping move upwards will smear, as in every FORTH. |
| `PAD` | W | `( -- addr )` | Scratch space, 68 bytes above `HERE`. |
| `CELLS` | W | `( n -- n )` | `2 *`. Cells are two bytes. |

## 6. The dictionary

| Word | In | Stack | |
|---|---|---|---|
| `HERE` | W | `( -- addr )` | The top of the dictionary — where the next thing goes. |
| `ALLOT` | W | `( n -- )` | Claim `n` bytes. |
| `,` | W | `( n -- )` | Lay a cell down at `HERE` and claim it. |
| `C,` | W | `( b -- )` | Lay one byte down. |
| `WORDS` | W | `( -- )` | List the whole dictionary, newest first. |
| `CLEAR` | K | `( -- )` | **Forget everything you have defined** and empty the source log — back to how the disk booted, not back to the bare kernel, so `FORTH.WORDS` survives. |

There is no `FORGET`: `CLEAR` is all or nothing.

## 7. Defining words

| Word | In | Stack | |
|---|---|---|---|
| `:` | K | `( -- )` | Begin a definition, taking the next word as its name. The name is **not published until `;`**, which is why a word cannot call itself without `RECURSE`. |
| `;` **I** | K | `( -- )` | End the definition and publish it. |
| `VARIABLE` | W | `( -- )` | `VARIABLE X` makes `X` push the address of a cell. `5 X !` stores, `X @` fetches. |
| `CONSTANT` | W | `( n -- )` | `12 CONSTANT DOZEN` — `DOZEN` pushes 12. |
| `ARRAY` | W | `( n -- )` | `10 ARRAY SCORES` — then `3 SCORES` is the address of element 3. **No bounds checking.** |
| `CREATE` | K | `( -- )` | Make a word that pushes the address of its own body. Published at once. |
| `DOES>` **I** | K | `( -- )` | Everything after it is the behaviour of the words *this* word defines. |
| `IMMEDIATE` | W | `( -- )` | Mark the word just defined as immediate. |
| `RECURSE` **I** | W | `( -- )` | Compile a call to the word being defined, so it can call itself. |

`CREATE` and `DOES>` together are how you add a *kind* of word to the
language. The whole of `ARRAY` is one line:

```
: ARRAY CREATE 2 * ALLOT DOES> SWAP 2 * + ;
```

`CREATE` makes the name and claims the space; everything after `DOES>` is
what each array *does* when you call it.

## 8. Control flow

Only inside a definition.

| Word | In | Stack | |
|---|---|---|---|
| `IF` **I** | K | `( f -- )` | |
| `ELSE` **I** | K | | |
| `THEN` **I** | K | | Ends the `IF`. |
| `BEGIN` **I** | K | | Top of a loop. |
| `UNTIL` **I** | K | `( f -- )` | Back to `BEGIN` while the flag is false. |
| `WHILE` **I** | K | `( f -- )` | Leave the loop when the flag is false. |
| `REPEAT` **I** | K | | Back to `BEGIN`. |
| `DO` **I** | K | `( limit start -- )` | Counted loop. **Nests 16 deep.** |
| `LOOP` **I** | K | | Add one and go round unless the index has reached the limit. |
| `I` | K | `( -- n )` | The current loop index. |

```
: COUNTDOWN 10 0 DO 10 I - . LOOP CR ;
: SHOUT BEGIN 1 KEY 27 = UNTIL ;
```

`DO` runs at least once even when `limit` equals `start`, so guard it:

```
: SPACES ?DUP IF 0 DO SPACE LOOP THEN ;
```

**There is no `+LOOP`, `LEAVE`, `J` or `EXIT`.** Loops count up by one,
cannot be cut short, and cannot read an outer loop's index.

**Compiling things in advance:**

| Word | In | Stack | |
|---|---|---|---|
| `[` **I** | W | `( -- )` | Stop compiling. |
| `]` | W | `( -- )` | Resume compiling. |
| `LITERAL` **I** | W | `( n -- )` | Compile the number on the stack into the definition. |

```
: TWENTY [ 4 5 * ] LITERAL ;
```

works the multiplication out **once**, when the word is defined.

## 9. Text and the screen

| Word | In | Stack | |
|---|---|---|---|
| `EMIT` | K | `( c -- )` | Print one character. |
| `KEY` | K | `( -- c )` | Wait for a keypress. Also stirs the random generator — which is why a program that asks for a random number after any typing starts somewhere unpredictable. |
| `CR` | W | `( -- )` | New line. |
| `SPACE` | W | `( -- )` | |
| `SPACES` | W | `( n -- )` | |
| `BL` | W | `( -- 32 )` | The space character. |
| `HOME` | K | `( -- )` | Clear the screen. |
| `."` **I** | K | `( -- )` | Print the text up to the closing `"`. Works typed or compiled. |
| `(` **I** | K | `( -- )` | Comment, to the next `)`. **It is a word, so it needs a space after it.** |
| `COUNT` | W | `( addr -- addr+1 n )` | Split a counted string into its text and its length. |
| `TYPE` | W | `( addr n -- )` | Print `n` characters. |
| `TEXT40` | W | `( -- )` | 40-column text. |
| `TEXT80` | W | `( -- )` | 80-column text. |

```
: HELLO ." Hello, world" CR ;
```

## 10. Disk and files

A filename is the next word on the line. `LOAD MATH` and `LOAD " MATH "`
both work — the quoted form needs spaces around the quotes, because `"` is
a word too. **Filenames are folded to upper case for you**, unlike word
names.

| Word | In | Stack | |
|---|---|---|---|
| `LOAD` | K | `( -- )` | Interpret a text file, exactly as if it were typed. A `.SHP` or `.SND` file is brought in as data instead, decided by the extension. |
| `SAVE` | K | `( -- )` | Write **the source log** — the text of every line you typed that added to the dictionary — to a text file. Prints `OK`. |
| `DELETE` | K | `( -- )` | Remove a file. Prints `OK`. |
| `CAT` | K | `( -- )` | List the files in the current prefix. |
| `PREFIX` | K | `( -- )` | Set the prefix; with no name, print it. |
| `DIR` | K | `( -- n )` | Collect the names of the disk's text files at `HERE`, 16 bytes apart, and push how many. |
| `NAME$` | W | `( n -- addr )` | The address of the nth name `DIR` collected. |
| `RUN` | K | `( addr -- )` | Load and interpret the file whose counted name is at `addr`. |
| `BLOAD` | K | `( -- addr )` | Read any binary file in at `HERE` and push where it landed. `CLEAR` forgets it. |

`DIR`, `NAME$` and `RUN` are what make a menu possible — `CHOOSER` on the
disk is twenty lines of FORTH that does exactly that.

## 11. System

| Word | In | Stack | |
|---|---|---|---|
| `GREN` | K | `( f -- )` | `1 GREN` loads the graphics module. **Must be the first word of a definition file** — the module lands where the dictionary would grow. |
| `SREN` | K | `( f -- )` | `1 SREN` loads the sound module. Same rule. |
| `RND` | K | `( lo hi -- n )` | A random number in the range, **inclusive at both ends** — `1 6 RND` rolls a die. `hi` must not be less than `lo`: reversed, the range is read as a huge unsigned number and the answer is meaningless. |
| `SEED` | K | `( n -- )` | Restart the random sequence, so a run can be repeated exactly. |
| `CALL` | K | `( addr -- )` | `JSR` to machine code. How FORTH reaches the ROM. |
| `BYE` | K | `( -- )` | Quit to ProDOS. |

## 12. Graphics — `1 GREN`

2,077 bytes. A program that never draws never pays for it.

**Hi-res**

| Word | In | Stack | |
|---|---|---|---|
| `HGR` | G | `( n -- )` | Hi-res page `n`, cleared. **`1 HGR` is mixed**, so the prompt stays visible. **`2 HGR` is full screen and cannot be mixed** — there is one page select for the whole display, and a mixed page 2 would read its text from `$0800`, where the kernel lives. |
| `HCLEAR` | G | `( -- )` | Clear the current page. |
| `HCOLOR` | G | `( n -- )` | Colour 0–7. |
| `HPLOT` | G | `( x y -- )` | Plot a point and remember it. |
| `HLINE` | G | `( x2 y2 -- )` | Line from the last point plotted. |
| `HSCRN` | G | `( x y -- f )` | Is that pixel lit? |
| `HPAGE` | G | `( n -- )` | Draw on page 1 or 2. |
| `SHOW` | G | `( n -- )` | *Display* a page without drawing on it — the other half of double buffering. |
| `DRAWMODE` | G | `( n -- )` | 0 draw, 1 exclusive-or. Drawing a shape twice in XOR mode erases it. |
| `MIXED` | G | `( n -- )` | Graphics-and-text on or off. |
| `TEXT` | G | `( -- )` | Back to text. After `GR`, follow it with `HOME`. |

Hi-res is 280 × 192, or 280 × 160 with four text lines under it.

**Shapes**

| Word | In | Stack | |
|---|---|---|---|
| `SHAPE` | G | `( n -- )` | Choose the nth shape from the loaded `.SHP` file. Out of range falls back safely. |
| `DRAW` | G | `( x y -- )` | Stamp the chosen shape. |

**Lo-res** — 40 × 48, sixteen colours

| Word | In | Stack | |
|---|---|---|---|
| `GR` | G | `( -- )` | Lo-res, cleared. |
| `COLOR` | G | `( n -- )` | Colour 0–15. |
| `PLOT` | G | `( x y -- )` | One block. |
| `HLIN` | G | `( x1 x2 y -- )` | Horizontal run. |
| `VLIN` | G | `( y1 y2 x -- )` | Vertical run. |
| `SCRN` | G | `( x y -- c )` | Read a block's colour. |

**Paddles**

| Word | In | Stack | |
|---|---|---|---|
| `PDL` | G | `( n -- 0..255 )` | Read paddle `n`. |
| `BTN` | G | `( n -- f )` | Read button `n`. |

## 13. Sound — `1 SREN`

581 bytes, built on Gary Shannon's routine from *Programmer's Aid #1*.

| Word | In | Stack | |
|---|---|---|---|
| `NOTE` | S | `( pitch time -- )` | Pitch 0–51: **0 is silence, 32 is middle C**, every step a semitone. |
| `REST` | S | `( time -- )` | Silence. |
| `TIMBRE` | S | `( n -- )` | Tone colour. |
| `PLAY` | S | `( n -- )` | Play tune `n` from a loaded `.SND` file. |

Pitch is a cycle count, so the timing is the sound — this is why the
routine's apparently redundant instructions are load-bearing.

## 14. What is not here

Not bugs. Known, and deliberate for now:

| Missing | What you would use it for |
|---|---|
| `>R` `R>` `R@` | Putting a value out of the way while you work on what is under it. **The biggest real gap** — a lot of textbook FORTH assumes it. |
| `+LOOP` | Counting down, or by twos. |
| `LEAVE` | Leaving a `DO` loop early. |
| `J` | An outer loop's index. |
| `EXIT` | Returning from a definition early. |
| `'` `EXECUTE` | Vectored execution, dispatch tables, plug-in behaviour. |
| `FORGET` | Forgetting back to a named word. `CLEAR` forgets everything. |
| `KEY?` | Asking whether a key is ready without waiting. Games need it. |

Each of these has to reach something the language itself has no word for —
the 6502's own stack, the innards of a `DO` loop, the dictionary search —
so each must be written in assembly and built in, rather than defined in
FORTH. They are intended for a loadable module.

Also absent: double-number input (`123456.`), case-insensitive word
lookup, stack underflow reporting, and errors that say *which* word failed.

## 15. Every word, A–Z

**K** kernel · **W** FORTH.WORDS · **G** needs `1 GREN` · **S** needs `1 SREN`

| | | | | | |
|---|---|---|---|---|---|
| `!` K | `#DIGITS` W | `(` K | `(LIT)` W | `*` K | `*/` W |
| `*/MOD` K | `+` K | `+!` W | `,` W | `-` K | `-ROT` W |
| `.` K | `."` K | `.R` W | `.RN` W | `.S` W | `/` W |
| `/MOD` K | `0<` W | `0=` K | `0>` W | `1+` W | `1-` W |
| `2*` W | `2+` W | `2-` W | `2/` W | `2DROP` W | `2DUP` W |
| `:` K | `;` K | `<` K | `<>` W | `=` K | `>` W |
| `?DUP` W | `@` K | `[` W | `]` W | `ABS` W | `ALLOT` W |
| `AND` K | `ARRAY` W | `BASE` W | `BEGIN` K | `BL` W | `BLOAD` K |
| `BTN` G | `BYE` K | `C!` K | `C,` W | `C@` K | `CALL` K |
| `CAT` K | `CELLS` W | `CLEAR` K | `CMOVE` W | `COLOR` G | `CONSTANT` W |
| `COUNT` W | `CR` W | `CREATE` K | `CUBE` W | `D+` K | `D.` K |
| `D<` W | `D=` W | `DECIMAL` K | `DELETE` K | `DEPTH` W | `DIR` K |
| `DNEGATE` K | `DO` K | `DOES>` K | `DRAW` G | `DRAWMODE` G | `DROP` K |
| `DUP` K | `ELSE` K | `EMIT` K | `ERASE` W | `FALSE` W | `FILL` W |
| `GR` G | `GREN` K | `H.` K | `HCLEAR` G | `HCOLOR` G | `HERE` W |
| `HEX` K | `HGR` G | `HLIN` G | `HLINE` G | `HOME` K | `HPAGE` G |
| `HPLOT` G | `HSCRN` G | `I` K | `IF` K | `IMMEDIATE` W | `KEY` K |
| `LITCF` W | `LITERAL` W | `LOAD` K | `LOOP` K | `M*` K | `MAX` W |
| `MIN` W | `MIXED` G | `MOD` W | `NAME$` W | `NEGATE` W | `NIP` W |
| `NOTE` S | `OFF` W | `ON` W | `OR` K | `OVER` K | `PAD` W |
| `PDL` G | `PLAY` S | `PLOT` G | `PREFIX` K | `RECURSE` W | `REPEAT` K |
| `REST` S | `RND` K | `ROT` K | `RUN` K | `SAVE` K | `SCRN` G |
| `SEED` K | `SHAPE` G | `SHOW` G | `SPACE` W | `SPACES` W | `SQUARE` W |
| `SREN` K | `SWAP` K | `TEXT` G | `TEXT40` W | `TEXT80` W | `THEN` K |
| `TIMBRE` S | `TRUE` W | `TUCK` W | `TYPE` W | `U*` K | `U.` K |
| `U<` W | `UD.` K | `UNTIL` K | `VARIABLE` W | `VLIN` G | `WHILE` K |
| `WORDS` W | `XOR` K | | | | |

Four of those are plumbing rather than words to call: `LITCF` and `(LIT)`
exist so `LITERAL` can find the kernel's literal handler, and `#DIGITS`
and `.RN` are working storage for `.R`. They appear in `WORDS` because
everything does.
