# Getting started

This is the beta of a 16-bit FORTH for the enhanced Apple IIe. It is a
complete system on one 800K disk: the interpreter, 158 words, graphics
and sound, and seven sample programs. Nothing else is needed.

The point of the beta is to find out what breaks when somebody who did
not write it sits down in front of it. There is a list at the end of
what is already known to be missing, so you need not report those.

## What you need

**In an emulator.** [AppleWin](https://github.com/AppleWin/AppleWin) on
Windows, or any emulator that does an enhanced IIe with a SmartPort hard
disk. The settings that matter:

| | |
|---|---|
| Machine | Apple //e **enhanced** — the kernel uses 65C02 opcodes and will not run on an unenhanced IIe or a II+ |
| Memory | 128K |
| Slot 7 | Hard disk controller, with `FORTH-BETA-*.po` as drive 1 |

**On real hardware.** An enhanced IIe, IIc or IIGS with 128K and a
SmartPort device — a FloppyEmu, CFFA, or a 3.5" drive. The image is an
800K ProDOS volume named `FORTH`, so write it to a 3.5" disk or drop it
on a mass-storage device as it is. There is no 5.25" version: the disk
is 800K and the system expects SmartPort.

## Booting

Boot the disk. You should see this:

```
FORTH V0.1

Beta disk.  Please type in CAPITALS.
The prompt is the ~

WORDS         the whole vocabulary
CAT           the files on this disk
.S            what is on the stack

LOAD CHOOSER  pick a sample by number
LOAD MATH     or MONEY SCREEN BITS SEQ
              MUSIC PADDLE

2 3 + .       to start with

~
```

If it says **`NO FORTH.WORDS`**, the disk is damaged — two-thirds of the
vocabulary lives in a text file on the disk, not in the kernel, and the
system says so plainly rather than letting you wonder why half the words
are missing.

## The first five minutes

FORTH is reverse-polish: the numbers go first, then what to do with them.

```
2 3 + .
```

prints `5`. Read it as "push 2, push 3, add, print". Each of those is a
word, and words are separated by spaces — `2 3+ .` is an error, because
`3+` is not a word.

Define a word of your own with `:` and `;`:

```
: SQUARE DUP * ;
7 SQUARE .
```

prints `49`. `DUP` copies the top of the stack, `*` multiplies, and the
definition becomes part of the language — `SQUARE` is now exactly as real
as `+`.

Two words tell you where you are:

```
WORDS      every word that exists, newest first
.S         everything on the stack, without disturbing it
```

`.S` is the one to reach for when something behaves oddly. Most FORTH
mistakes are stack mistakes, and `.S` shows them.

## How the system answers

| It prints | Meaning |
|---|---|
| `~` | Ready. This is the prompt. |
| `OK` | A `SAVE` or `DELETE` worked. |
| `?` | **The last thing you typed is neither a word nor a number.** Usually a typo, lower case, or a missing space. |
| `ERR 46` | A disk error, with ProDOS's own code **in hex**. `46` is file-not-found, `45` volume-not-found, `4E` access denied. |

A `?` abandons the whole line. If you were part way through a definition
when it happened, **the half-built definition is thrown away** and you are
back to interpreting — so one typo cannot leave you stuck in compile mode
wondering why nothing works. Retype the definition from the beginning.

## Typing

**Type words in CAPITALS.** The dictionary is upper case and nothing folds
the case of a word, so `dup` gives you `?` and `DUP` works. On real
hardware, press CAPS LOCK and leave it down.

*Filenames are the exception* — those are folded to upper case for you, so
`LOAD math` and `LOAD MATH` both work.

**The only editing key is left-arrow**, which rubs out the last character.
There is no cursor movement, no Escape, no Ctrl-X. Control characters are
ignored. If a line goes wrong, rub it back or press Return and start again.

**There is no break key.** A loop with no way out can only be stopped with
Ctrl-Reset, which restarts the machine and loses everything you have typed.
This is the main reason to `SAVE` early.

## The samples

Seven programs are on the disk. Each is a text file of definitions, and
loading one simply types it in very quickly:

```
LOAD MATH
```

| | |
|---|---|
| `MATH` | Conversions and formulae — `F>C`, `CIRCUM`, `MILES>KM`, `HYPOT2` |
| `MONEY` | Fixed-point money, two decimal places, in 16 bits |
| `SCREEN` | Text-screen handling |
| `BITS` | Bit manipulation |
| `SEQ` | Sequences and series — Fibonacci and friends |
| `MUSIC` | A scale, an arpeggio, a bugle call, a siren. Loads the sound module itself. |
| `PADDLE` | Paddle tracking, dice, a random walk, snow. Loads the graphics module itself. |

`LOAD CHOOSER` instead, and you get a numbered menu of all of them —
which is itself a 20-line FORTH program on the disk, worth reading.

After loading a sample, `WORDS` shows what it brought with it. Then just
call them: `212 F>C .` prints 100.

## Saving your work

```
SAVE MYWORK        write this session to a file
LOAD MYWORK        read it back
CAT                what is on the disk
DELETE MYWORK      remove it
```

`SAVE` writes **the source log** — the actual text of every line you typed
that defined something. It is not a memory dump; it is a text file you can
read, and a file you `SAVE` can be loaded on any disk, edited on a PC, or
printed.

Lines that only *did* something — `7 SQUARE .` — are not logged, because
they did not add to the dictionary. Lines that defined something are.

```
CLEAR
```

forgets everything you have defined and empties the log, back to how the
disk booted. It does not forget the built-in vocabulary.

## Graphics and sound

These are separate modules and are not loaded until asked:

```
1 GREN      load the graphics module
1 SREN      load the sound module
```

**A `GREN` or `SREN` must be the first line of a definition file**, before
any definition — the module loads where the dictionary would otherwise
grow, so anything you have already defined would be in its way. The system
refuses rather than corrupting itself. `MUSIC` and `PADDLE` both begin
with their own, which is why they can be loaded straight from the prompt.

Once the graphics module is in:

```
1 HGR                    hi-res page 1, mixed: the prompt stays visible
0 HCOLOR  0 0 HPLOT  279 159 HLINE
TEXT                     back to text
```

**`1 HGR` is mixed and `2 HGR` is full screen.** Page 2 cannot be mixed —
the Apple has one page select for the whole display, so a mixed page 2
would read its four text lines from `$0800`, which is where this kernel
lives, and put the kernel on the screen as characters.

For lo-res, `GR` then `COLOR` and `PLOT`; `TEXT HOME` to come back.

Sound is `NOTE`, `REST`, `TIMBRE` and `PLAY`. Pitch runs 0 to 51, 32 is
middle C, each step a semitone:

```
1 SREN
32 26 NOTE
```

## Known gaps — please do not report these

All of these are known and none is a bug:

- **`>R` `R>` `R@`** — no return-stack access. This is the biggest real
  gap and a lot of textbook FORTH assumes it.
- **`+LOOP`, `LEAVE`, `J`** — loops count up by one, cannot be cut short,
  and cannot read an outer loop's index. `DO` nests 16 deep.
- **`EXIT`** — no early return from a definition.
- **`'` and `EXECUTE`** — no vectored execution.
- **`FORGET`** — only `CLEAR`, which forgets everything.
- **`KEY?`** — `KEY` waits and there is no way to ask whether a key is
  ready, so games have to block.
- **Lower-case word names** give `?`.
- **No double-number input** — you cannot type `123456.`
- **Stack underflow is not reported.** Taking from an empty stack gives
  you rubbish rather than an error.
- **Errors do not say which word failed**, or where in a loaded file.

`HERE .` printing a negative number is also not a bug: `.` is signed and
the dictionary lives above `$7FFF`. Use `HERE U.`

## What to report

Anything else. The ones worth the most:

1. **A crash, a hang, or a reboot.** What you typed, in order, from boot.
   These are the serious ones.
2. **A word that gives the wrong answer.** The exact line and what it
   printed, and `.S` afterwards.
3. **Anything that read wrong in this document** or that you expected to
   work from reading it and did not.
4. **Anything you reached for that is not there** and is not on the list
   above — that is a vocabulary question, and worth knowing.

What helps most, with any of them: the exact text you typed, what appeared,
whether `1 GREN` or `1 SREN` had been done, and whether a sample had been
loaded. If the system is still alive, `.S` and `WORDS`.

It is a beta. If it falls over, that is the useful outcome.

## Next

[`LANGUAGE-REFERENCE.md`](LANGUAGE-REFERENCE.md) lists all 158 words with
their stack effects.
